/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-11-25
 * Description  : Output data FIFO (spec 10.4, 10.5 MEM-002, CDC-004, DEC-016, DEC-018): one
 *                library FIFO of PARA_FIFO_DEPTH entries written by the CORE domain, and the
 *                bus-side unpacker m_aesgcm_unpack on its show-ahead read side. The FIFO software
 *                reset (flush) is in the CORE domain, the write domain of this FIFO.
 *                With more than one lane an entry can hold fewer blocks than a full entry (early
 *                entry of the idle flush, DEC-026), and the unpacker sees only the head entry. A
 *                second, narrow library FIFO of the same depth (the block-count FIFO, DEC-047)
 *                carries the number of blocks of every entry written, in the same clock as the
 *                entry, through the same kind of crossing and with the same software reset; the
 *                unpacker adds the counts it reads and so knows exactly how many blocks the FIFO
 *                holds. With PARA_FIFO_RDREG = 1 the data FIFO read side ends in the two-entry
 *                stage m_aesgcm_rdreg (one added BUS clock; capacity PARA_FIFO_DEPTH + 2 entries);
 *                the occupancy threshold given to the library is reduced by the stage count, so
 *                the occupancy flag of the unpacker still counts the entries of the stage.
 *                Structural module.
 * Decisions    : DEC-016, DEC-018, DEC-024, DEC-047, DEC-053 (spec section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_fifo_out #(
  // Parameter Description: number of 128-bit blocks of one entry (PARA_AES_LANE_NUM).
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: block
  parameter logic [31:0] PARA_LANE_NUM = 1,
  // Parameter Description: number of entries of the FIFO.
  // Parameter values: 8, 16, 32, 64, 128 or 256; default is 16.
  // Parameter unit: entry
  parameter logic [31:0] PARA_FIFO_DEPTH = 16,
  // Parameter Description: crossing structure; 1 = asynchronous clocks, 0 = related clocks.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_CLK_ASYNC = 1,
  // Parameter Description: read-side output stage; 1 = two-entry stage after the data FIFO
  // (logic-depth cut, one added BUS clock, capacity PARA_FIFO_DEPTH + 2 entries), 0 = none.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_FIFO_RDREG = 1,
  localparam logic [31:0] LPARA_BLK_W = 128,
  localparam logic [31:0] LPARA_ENT_W = PARA_LANE_NUM * LPARA_BLK_W + PARA_LANE_NUM + 1,
  localparam logic [31:0] LPARA_THR_W = $clog2(PARA_FIFO_DEPTH) + 1,
  // Width of the block count of one entry (1 to 4 blocks).
  localparam logic [31:0] LPARA_CNT_W = 3,
  // Synchronizer cell type of the asynchronous library FIFO (two flops).
  localparam logic [31:0] LPARA_CELL_TYPE = 2
) (
  // CORE clock and reset
  input  wire                    i_clk_core,
  input  wire                    i_rst_n_core,

  // CORE-side entry write
  input  wire                    i_flush_core,
  input  wire                    i_wr_en,
  input  wire  [LPARA_ENT_W-1:0] i_wr_data,
  output logic                   o_full,
  output logic                   o_flush_busy,

  // BUS clock and reset
  input  wire                    i_clk_bus,
  input  wire                    i_rst_n_bus,

  // BUS-side message control
  input  wire                    i_flush_bus,
  input  wire                    i_load,
  input  wire  [31:0]            i_data_len,
  input  wire  [4:0]             i_bpb,
  input  wire  [2:0]             i_bpe,
  input  wire  [4:0]             i_beat_bytes,
  input  wire  [8:0]             i_burst_bytes,
  output logic                   o_empty,
  output logic                   o_dma_cond,
  output logic                   o_unread_nz,

  // BUS-side beat stream
  output logic                   o_beat_valid,
  input  wire                    i_beat_ready,
  output logic [LPARA_BLK_W-1:0] o_beat_data
);

  // Internal signal declarations
  logic                   w_rd_en;
  logic [LPARA_ENT_W-1:0] w_rd_data;
  logic                   w_lib_rd_en;
  logic [LPARA_ENT_W-1:0] w_lib_data;
  logic                   w_lib_empty;
  logic                   w_lib_blk;
  logic [1:0]             w_stage_cnt;
  logic [1:0]             w_stage_adj;
  logic                   w_thr_below;
  logic [LPARA_THR_W-1:0] w_lib_thr;
  logic                   w_lib_thr_flag;
  logic [LPARA_THR_W-1:0] w_empty_thr;
  logic                   w_empty_thr_flag;
  logic                   w_full_thr_unused;
  logic                   w_overflow_unused;
  logic                   w_underflow_unused;
  logic                   w_data_full;
  logic                   w_data_busy;
  logic                   w_cnt_full_thr;
  logic                   w_cnt_busy;
  logic                   w_cnt_empty;
  logic                   w_cnt_rd_en;
  logic [LPARA_CNT_W-1:0] w_cnt_rd_data;
  logic [LPARA_CNT_W-1:0] w_cnt_wr_data;
  logic                   w_cnt_wr_en;

  if (PARA_CLK_ASYNC == 1) begin : gen_async
    // Asynchronous clocks: Gray-pointer FIFO of the library.
    m_vlsit_afifo_top #(
      .PARA_AFIFO_DEPTH         (PARA_FIFO_DEPTH),
      .PARA_AFIFO_DATA_W        (LPARA_ENT_W),
      .PARA_AFIFO_CELL_TYPE     (LPARA_CELL_TYPE),
      .PARA_AFIFO_MEM_USE_MACRO (32'd0)
    ) u_afifo (
      .i_clk_wr      (i_clk_core),
      .i_rst_n_wr    (i_rst_n_core),
      .i_wr_en       (i_wr_en),
      .i_wr_data     (i_wr_data),
      .i_full_thr    ({LPARA_THR_W{1'b0}}),
      .o_full        (w_data_full),
      .o_full_thr    (w_full_thr_unused),
      .o_overflow    (w_overflow_unused),
      .i_rst_n_sw    (~i_flush_core),
      .o_sw_rst_busy (w_data_busy),
      .i_clk_rd      (i_clk_bus),
      .i_rst_n_rd    (i_rst_n_bus),
      .i_rd_en       (w_lib_rd_en),
      .i_empty_thr   (w_lib_thr),
      .o_rd_data     (w_lib_data),
      .o_empty       (w_lib_empty),
      .o_empty_thr   (w_lib_thr_flag),
      .o_underflow   (w_underflow_unused),
      .o_rd_blk      (w_lib_blk)
    );
  end else begin : gen_sync
    // Related clocks: synchronous two-clock FIFO of the library.
    m_vlsit_sfifo_top #(
      .PARA_SFIFO_DEPTH         (PARA_FIFO_DEPTH),
      .PARA_SFIFO_DATA_W        (LPARA_ENT_W),
      .PARA_SFIFO_PTR_RETIME    (32'd0),
      .PARA_SFIFO_MEM_USE_MACRO (32'd0)
    ) u_sfifo (
      .i_clk_wr      (i_clk_core),
      .i_rst_n_wr    (i_rst_n_core),
      .i_wr_en       (i_wr_en),
      .i_wr_data     (i_wr_data),
      .i_full_thr    ({LPARA_THR_W{1'b0}}),
      .o_full        (w_data_full),
      .o_full_thr    (w_full_thr_unused),
      .o_overflow    (w_overflow_unused),
      .i_rst_n_sw    (~i_flush_core),
      .o_sw_rst_busy (w_data_busy),
      .i_clk_rd      (i_clk_bus),
      .i_rst_n_rd    (i_rst_n_bus),
      .i_rd_en       (w_lib_rd_en),
      .i_empty_thr   (w_lib_thr),
      .o_rd_data     (w_lib_data),
      .o_empty       (w_lib_empty),
      .o_empty_thr   (w_lib_thr_flag),
      .o_underflow   (w_underflow_unused),
      .o_rd_blk      (w_lib_blk)
    );
  end

  // Read-side output stage (two entries, or a wire-through when PARA_FIFO_RDREG = 0): the library
  // read enable does not depend on w_rd_en when the stage is present.
  m_aesgcm_rdreg #(
    .PARA_DATA_W (LPARA_ENT_W),
    .PARA_STAGE  (PARA_FIFO_RDREG)
  ) u_rdreg (
    .i_clk_rd    (i_clk_bus),
    .i_rst_n_rd  (i_rst_n_bus),
    .i_lib_empty (w_lib_empty),
    .i_lib_blk   (w_lib_blk),
    .i_lib_data  (w_lib_data),
    .o_lib_rd_en (w_lib_rd_en),
    .i_rd_en     (w_rd_en),
    .o_rd_data   (w_rd_data),
    .o_empty     (o_empty),
    .o_cnt       (w_stage_cnt)
  );

  // Occupancy flag of the unpacker with the stage: the stage entries are not in the library, so
  // the threshold given to the library is reduced by the stage count and, below the stage count,
  // the answer is fixed (the occupancy is above the threshold). The asynchronous library compares
  // the threshold with the occupancy in the same clock, so the stage count is exact. The
  // synchronous library loads its flag from the occupancy after the edge (look-ahead), when the
  // stage count may be one lower after a pop: the count minus one never makes the flag false too
  // early (conservative). Without the stage the count is 0 and the flag is the library flag.
  if (PARA_CLK_ASYNC == 1) begin : gen_adj_async
    // Exact stage count.
    assign w_stage_adj = w_stage_cnt;
  end else begin : gen_adj_sync
    // Stage count minus one, saturating at 0.
    assign w_stage_adj = (w_stage_cnt == 2'd0) ? 2'd0 : (w_stage_cnt - 2'd1);
  end
  // Reduced threshold given to the library, and the flag returned to the unpacker.
  assign w_thr_below      = (w_empty_thr < LPARA_THR_W'(w_stage_adj));
  assign w_lib_thr        = w_thr_below ? '0 : (w_empty_thr - LPARA_THR_W'(w_stage_adj));
  assign w_empty_thr_flag = w_lib_blk | (~w_thr_below & w_lib_thr_flag);

  // Block count of the entry written in this clock: the prefix mask holds the valid blocks in its
  // low bits, so the count is the index of the highest set bit plus one.
  always_comb begin : p_com_cnt_wr
    w_cnt_wr_data = '0;
    for (int idx = 0; idx < PARA_LANE_NUM; idx++) begin
      if (i_wr_data[PARA_LANE_NUM*LPARA_BLK_W + idx])
        w_cnt_wr_data = LPARA_CNT_W'(idx + 1);
    end
  end

  if (PARA_LANE_NUM > 1) begin : gen_cnt
    // Block-count FIFO (DEC-047): written together with the entry, read by the unpacker.
    // Write only when the data FIFO accepts the entry, so that both FIFOs hold the same entries.
    assign w_cnt_wr_en = i_wr_en & ~o_full;
    if (PARA_CLK_ASYNC == 1) begin : gen_async_cnt
      m_vlsit_afifo_top #(
        .PARA_AFIFO_DEPTH         (PARA_FIFO_DEPTH),
        .PARA_AFIFO_DATA_W        (LPARA_CNT_W),
        .PARA_AFIFO_CELL_TYPE     (LPARA_CELL_TYPE),
        .PARA_AFIFO_MEM_USE_MACRO (32'd0)
      ) u_afifo_cnt (
        .i_clk_wr      (i_clk_core),
        .i_rst_n_wr    (i_rst_n_core),
        .i_wr_en       (w_cnt_wr_en),
        .i_wr_data     (w_cnt_wr_data),
        .i_full_thr    (LPARA_THR_W'(PARA_FIFO_DEPTH - 32'd2)),
        .o_full        (),
        .o_full_thr    (w_cnt_full_thr),
        .o_overflow    (),
        .i_rst_n_sw    (~i_flush_core),
        .o_sw_rst_busy (w_cnt_busy),
        .i_clk_rd      (i_clk_bus),
        .i_rst_n_rd    (i_rst_n_bus),
        .i_rd_en       (w_cnt_rd_en),
        .i_empty_thr   ({LPARA_THR_W{1'b0}}),
        .o_rd_data     (w_cnt_rd_data),
        .o_empty       (w_cnt_empty),
        .o_empty_thr   (),
        .o_underflow   (),
        .o_rd_blk      ()
      );
    end else begin : gen_sync_cnt
      m_vlsit_sfifo_top #(
        .PARA_SFIFO_DEPTH         (PARA_FIFO_DEPTH),
        .PARA_SFIFO_DATA_W        (LPARA_CNT_W),
        .PARA_SFIFO_PTR_RETIME    (32'd0),
        .PARA_SFIFO_MEM_USE_MACRO (32'd0)
      ) u_sfifo_cnt (
        .i_clk_wr      (i_clk_core),
        .i_rst_n_wr    (i_rst_n_core),
        .i_wr_en       (w_cnt_wr_en),
        .i_wr_data     (w_cnt_wr_data),
        .i_full_thr    (LPARA_THR_W'(PARA_FIFO_DEPTH - 32'd2)),
        .o_full        (),
        .o_full_thr    (w_cnt_full_thr),
        .o_overflow    (),
        .i_rst_n_sw    (~i_flush_core),
        .o_sw_rst_busy (w_cnt_busy),
        .i_clk_rd      (i_clk_bus),
        .i_rst_n_rd    (i_rst_n_bus),
        .i_rd_en       (w_cnt_rd_en),
        .i_empty_thr   ({LPARA_THR_W{1'b0}}),
        .o_rd_data     (w_cnt_rd_data),
        .o_empty       (w_cnt_empty),
        .o_empty_thr   (),
        .o_underflow   (),
        .o_rd_blk      ()
      );
    end
    // The writer stops when either FIFO is full; the count FIFO stops it two entries early, so
    // the entries of the clocks in flight always fit.
    assign o_full       = w_data_full | w_cnt_full_thr;
    assign o_flush_busy = w_data_busy | w_cnt_busy;
  end else begin : gen_nocnt
    // One block per entry: every entry is full and the occupancy is the block count.
    assign w_cnt_wr_en    = 1'b0;
    assign w_cnt_full_thr = 1'b0;
    assign w_cnt_busy     = 1'b0;
    assign w_cnt_empty    = 1'b1;
    assign w_cnt_rd_data  = '0;
    assign o_full         = w_data_full;
    assign o_flush_busy   = w_data_busy;
  end

  // Bus-side unpacker: entries to beats.
  m_aesgcm_unpack #(
    .PARA_LANE_NUM (PARA_LANE_NUM),
    .PARA_THR_W    (LPARA_THR_W)
  ) u_unpack (
    .i_clk_bus        (i_clk_bus),
    .i_rst_n_bus      (i_rst_n_bus),
    .i_flush          (i_flush_bus),
    .i_load           (i_load),
    .i_data_len       (i_data_len),
    .i_bpb            (i_bpb),
    .i_bpe            (i_bpe),
    .i_beat_bytes     (i_beat_bytes),
    .i_burst_bytes    (i_burst_bytes),
    .i_empty          (o_empty),
    .i_rd_data        (w_rd_data),
    .o_rd_en          (w_rd_en),
    .o_empty_thr      (w_empty_thr),
    .i_empty_thr_flag (w_empty_thr_flag),
    .o_beat_valid     (o_beat_valid),
    .i_beat_ready     (i_beat_ready),
    .o_beat_data      (o_beat_data),
    .i_cnt_valid      (~w_cnt_empty),
    .i_cnt_data       (w_cnt_rd_data),
    .o_cnt_rd_en      (w_cnt_rd_en),
    .o_dma_cond       (o_dma_cond),
    .o_unread_nz      (o_unread_nz)
  );

endmodule
