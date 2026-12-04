/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-03
 * Description  : Bus-side unpacker of the output FIFO (spec 9.2, 10.4 item 1, DEC-018). It reads
 *                entries of up to PARA_LANE_NUM blocks from the show-ahead FIFO head, takes i_bpb
 *                bytes of every valid block (byte 0 at bits [127:120]) and forms beats of
 *                i_beat_bytes bytes with the first stream byte in bits [7:0]; the last beat of
 *                the payload is padded with zero bytes. It also evaluates the DMA output
 *                condition of spec 6.3.4: enough bytes for one burst, or all remaining bytes.
 *                With one lane every entry holds one block, so the FIFO occupancy gives the bytes
 *                behind the head. With more lanes an entry can hold fewer blocks than a full entry
 *                (early entry of the idle flush, DEC-026); the block-count FIFO (DEC-047) then
 *                gives the block count of every entry, and the unpacker keeps the exact number of
 *                blocks the FIFO holds in reg_known.
 *                The bytes per beat and per block are powers of two and the payload starts at a
 *                beat start and a block start, so every step moves min(beat bytes, block bytes)
 *                bytes except the last step of the payload (DEC-052).
 * Decisions    : DEC-018, DEC-020, DEC-021, DEC-024, DEC-033, DEC-047 (spec section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_unpack #(
  // Parameter Description: number of 128-bit blocks of one FIFO entry (PARA_AES_LANE_NUM).
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: block
  parameter logic [31:0] PARA_LANE_NUM = 1,
  // Parameter Description: width of the FIFO occupancy threshold of the library FIFO.
  // Parameter values: log2(PARA_FIFO_DEPTH) + 1; default is 5.
  // Parameter unit: bit
  parameter logic [31:0] PARA_THR_W = 5,
  localparam logic [31:0] LPARA_BLK_W = 128,
  localparam logic [31:0] LPARA_BYTE_W = 8,
  localparam logic [31:0] LPARA_BLK_BYTES = LPARA_BLK_W / LPARA_BYTE_W,
  localparam logic [31:0] LPARA_ENT_W = PARA_LANE_NUM * LPARA_BLK_W + PARA_LANE_NUM + 1,
  // Width of the signed count of the blocks the FIFO holds (depth up to 2^(PARA_THR_W - 1), at
  // most four blocks per entry, plus the sign).
  localparam logic [31:0] LPARA_KNOWN_W = PARA_THR_W + 3,
  // Clocks that the bytes needed must stay unchanged before the DMA condition rises: the stages
  // after stage 4 (four) plus the lag of the library threshold flag (two).
  localparam logic [31:0] LPARA_STILL = 7
) (
  // Clock and reset (BUS domain)
  input  wire                    i_clk_bus,
  input  wire                    i_rst_n_bus,

  // Message control
  input  wire                    i_flush,
  input  wire                    i_load,
  input  wire  [31:0]            i_data_len,
  input  wire  [4:0]             i_bpb,
  input  wire  [2:0]             i_bpe,
  input  wire  [4:0]             i_beat_bytes,
  input  wire  [8:0]             i_burst_bytes,

  // FIFO read side (show-ahead)
  input  wire                    i_empty,
  input  wire  [LPARA_ENT_W-1:0] i_rd_data,
  output logic                   o_rd_en,
  output logic [PARA_THR_W-1:0]  o_empty_thr,
  input  wire                    i_empty_thr_flag,

  // Block-count FIFO read side (show-ahead; used only with more than one lane)
  input  wire                    i_cnt_valid,
  input  wire  [2:0]             i_cnt_data,
  output logic                   o_cnt_rd_en,

  // Beat stream, first stream byte in bits [7:0]
  output logic                   o_beat_valid,
  input  wire                    i_beat_ready,
  output logic [LPARA_BLK_W-1:0] o_beat_data,

  // DMA output condition and unread byte count
  output logic                   o_dma_cond,
  output logic                   o_unread_nz
);

  // Internal signal declarations
  logic [7:0]                           w_rem_lo;
  logic                                 w_rem_bit8;
  logic                                 w_rem_big;
  logic                                 w_rem_ge512;
  logic                                 w_rem_zero;
  logic                                 w_rem_eq;
  logic [4:0]                           reg_step;
  logic [4:0]                           reg_step_mask;
  logic [5:0]                           reg_step_x2;
  logic [4:0]                           reg_blk_last;
  logic [4:0]                           reg_off_last;
  logic                                 reg_last;
  logic                                 reg_ld_d1;
  logic                                 w_le_g;
  logic                                 w_le_2g;
  logic                                 w_beat_full;
  logic [4:0]                           w_step_new;
  logic [4:0]                           reg_bpb;
  logic [2:0]                           reg_bpe;
  logic [4:0]                           reg_beat_bytes;
  logic [8:0]                           reg_burst_bytes;
  logic [1:0]                           reg_blk_idx;
  logic [4:0]                           reg_blk_off;
  logic [LPARA_BLK_W-1:0]               reg_beat;
  logic [4:0]                           reg_beat_fill;
  logic                                 reg_beat_vld;
  logic [4:0]                           reg_beat_pay;
  logic [PARA_THR_W-1:0]                reg_thr;
  logic                                 reg_dma_cond;
  logic [PARA_LANE_NUM-1:0]             w_mask;
  logic [PARA_LANE_NUM*LPARA_BLK_W-1:0] w_ent;
  logic [2:0]                           w_blk_cnt;
  logic [LPARA_BLK_W-1:0]               w_blk;
  logic                                 w_build;
  logic [4:0]                           w_fill_base;
  logic [4:0]                           w_take;
  logic                                 w_blk_end;
  logic                                 w_ent_end;
  logic [LPARA_BLK_W-1:0]               w_beat_new;
  logic [LPARA_BLK_BYTES-1:0][4:0]      w_src_pos;
  // DMA condition pipeline (one snapshot of the state moves through the stages, DEC-052)
  logic [8:0]                           reg_p0_rem;
  logic                                 reg_p0_big;
  logic [5:0]                           reg_p0_hbeat;
  logic                                 reg_p0_empty;
  logic                                 reg_p0_unr;
  logic [9:0]                           reg_p1_ul;
  logic                                 reg_p1_big;
  logic [5:0]                           reg_p1_hbeat;
  logic                                 reg_p1_empty;
  logic                                 reg_p1_unr;
  logic [8:0]                           reg_p2_want;
  logic [8:0]                           reg_p2_hf;
  logic [5:0]                           reg_p2_hbeat;
  logic                                 reg_p2_empty;
  logic                                 reg_p2_unr;
  logic [8:0]                           reg_p3_want;
  logic [8:0]                           reg_p3_held;
  logic                                 reg_p3_empty;
  logic                                 reg_p3_unr;
  logic [8:0]                           reg_need_bytes;
  logic                                 reg_need_empty;
  logic                                 reg_need_unread;
  logic [8:0]                           reg_p4_need_d;
  logic                                 reg_p4_empty_d;
  logic                                 reg_p4_unr_d;
  logic [3:0]                           reg_still;
  logic [9:0]                           reg_p5_blk;
  logic                                 reg_p5_empty;
  logic                                 reg_p5_unr;
  logic                                 reg_p5_zero;
  logic [9:0]                           reg_p6_t;
  logic                                 reg_p6_empty;
  logic                                 reg_p6_unr;
  logic                                 reg_p6_zero;
  logic [9:0]                           reg_p7_ent;
  logic                                 reg_p7_empty;
  logic                                 reg_p7_unr;
  logic                                 reg_p7_zero;
  logic                                 reg_p8_unr;
  logic                                 reg_p8_zero;
  logic [8:0]                           w_hf_p2;
  logic [8:0]                           w_want;
  logic [9:0]                           w_unread_lo;
  logic [8:0]                           w_need_bytes;
  logic [2:0]                           w_bpb_log2;
  logic [2:0]                           reg_bpb_log2;
  logic [4:0]                           reg_bpb_mask;
  logic [9:0]                           w_need_blk;
  logic [9:0]                           w_need_ent;
  logic [9:0]                           w_ent_t;
  logic [PARA_THR_W-1:0]                w_thr;
  logic                                 w_cond_fifo;

  // Head entry fields.
  assign w_ent  = i_rd_data[PARA_LANE_NUM*LPARA_BLK_W-1:0];
  assign w_mask = i_rd_data[PARA_LANE_NUM*LPARA_BLK_W +: PARA_LANE_NUM];

  // Number of valid blocks of the head entry (prefix mask) and the block being unpacked.
  always_comb begin : p_com_blk
    w_blk_cnt = '0;
    w_blk     = w_ent[LPARA_BLK_W-1:0];
    for (int idx = 0; idx < PARA_LANE_NUM; idx++) begin
      if (w_mask[idx])
        w_blk_cnt = 3'(idx + 1);
      if (reg_blk_idx == 2'(idx))
        w_blk = w_ent[idx*LPARA_BLK_W +: LPARA_BLK_W];
    end
  end

  // A beat is built when the beat register is empty or is popped in this clock.
  assign w_build     = (~reg_beat_vld | i_beat_ready) & ~w_rem_zero & ~i_empty & ~reg_ld_d1;
  assign w_fill_base = reg_beat_vld ? 5'd0 : reg_beat_fill;

  // Every step moves min(beat bytes, block bytes) bytes (reg_step); the last step of the payload
  // moves the bytes that are left. reg_last says that the payload bytes left are at most reg_step
  // (and below 256); it is kept in a register so that no flag below needs a magnitude comparison.
  // The step ends the block when the block offset is bpb - reg_step, and fills the beat when the
  // fill is bb - reg_step (constants of the message: reg_blk_last, reg_off_last).
  assign w_le_g      = ~w_rem_big & (w_rem_lo <= 8'(reg_step));
  assign w_le_2g     = ~w_rem_big & (w_rem_lo <= 8'(reg_step_x2));
  assign w_take      = reg_last ? w_rem_lo[4:0] : reg_step;
  assign w_rem_eq    = reg_last;
  assign w_beat_full = (reg_beat_vld ? (reg_off_last == 5'd0) : (reg_beat_fill == reg_off_last)) |
                       w_rem_eq;

  // Block and entry completion; the head entry is popped with its last block.
  assign w_blk_end = (reg_blk_off == reg_blk_last) | w_rem_eq;
  assign w_ent_end = w_blk_end & (((3'(reg_blk_idx) + 3'd1) >= w_blk_cnt) |
                                   w_rem_eq);
  assign o_rd_en   = w_build & w_ent_end;

  // Beat insertion: beat byte fill + k (bits [8(fill+k) +: 8]) takes block byte off + k. The bytes
  // moved are the beat bytes of the step group that starts at the fill (a multiple of reg_step),
  // and are fewer than reg_step only at the end of the payload.
  always_comb begin : p_com_beat_new
    w_beat_new = reg_beat_vld ? '0 : reg_beat;
    w_src_pos  = '0;
    for (int idx = 0; idx < LPARA_BLK_BYTES; idx++)
      w_src_pos[idx] = reg_blk_off + 5'(idx) - w_fill_base;
    for (int idx = 0; idx < LPARA_BLK_BYTES; idx++) begin
      if (((5'(idx) & reg_step_mask) == w_fill_base) &
          (w_rem_big | (w_rem_lo[7:4] != 4'd0) |
           ((5'(idx) & ~reg_step_mask) < 5'(w_rem_lo[3:0]))))
        w_beat_new[LPARA_BYTE_W*idx +: LPARA_BYTE_W] =
          w_blk[{~w_src_pos[idx][3:0], 3'b111} -: LPARA_BYTE_W];
    end
  end

  // Beat outputs and the payload bytes not yet read by the bus (the beat held for the bus counts
  // with its payload bytes, DEC-033).
  assign o_beat_valid = reg_beat_vld;
  assign o_beat_data  = reg_beat;
  assign o_unread_nz  = ~w_rem_zero | (reg_beat_fill != '0) | (reg_beat_vld & (reg_beat_pay != '0));

  // Payload bytes still to unpack, in four 8-bit parts with exact flags (DEC-052, item C2). A flush
  // clears the count, a new message loads its length, and the last step of the payload clears it.
  m_aesgcm_cnt_dn u_cnt_rem (
    .i_clk_cnt   (i_clk_bus),
    .i_rst_n_cnt (i_rst_n_bus),
    .i_load      (i_flush | i_load | (w_build & w_rem_eq)),
    .i_load_val  ((i_load & ~i_flush) ? i_data_len : 32'd0),
    .i_dec_en    (w_build),
    .i_dec_val   (8'(reg_step)),
    .i_dec_alt_val(8'd0),
    .i_dec_alt_sel(1'b0),
    .o_lo        (w_rem_lo),
    .o_bit8      (w_rem_bit8),
    .o_big       (w_rem_big),
    .o_ge512     (w_rem_ge512),
    .o_zero      (w_rem_zero),
    .o_settled   (),
    .o_val       ()
  );

  // Bytes per step of the message being loaded: the smaller of the beat and the block bytes.
  assign w_step_new = (i_beat_bytes <= i_bpb) ? i_beat_bytes : i_bpb;

  // Last-step flag: a step that is not the last leaves at most reg_step bytes when the payload
  // bytes left were at most twice reg_step; in every clock without a step the flag is formed
  // from the count itself, which also sets it after a load. reg_ld_d1 blocks the clock after a
  // load or a flush so that the flag is valid before the first step.
  always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_last
    if (!i_rst_n_bus) begin
      reg_last  <= 1'b0;
      reg_ld_d1 <= 1'b0;
    end else begin
      reg_ld_d1 <= i_load | i_flush;
      if (w_build)
        reg_last <= ~reg_last & w_le_2g;
      else
        reg_last <= w_le_g;
    end
  end

  // Message state and unpacking position.
  always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_unpack
    if (!i_rst_n_bus) begin
      reg_bpb         <= 5'(LPARA_BLK_BYTES);
      reg_bpe         <= 3'd1;
      reg_beat_bytes  <= 5'(LPARA_BLK_BYTES);
      reg_burst_bytes <= '0;
      reg_blk_idx     <= '0;
      reg_blk_off     <= '0;
      reg_beat        <= '0;
      reg_beat_fill   <= '0;
      reg_beat_vld    <= 1'b0;
      reg_beat_pay    <= '0;
      reg_step        <= 5'(LPARA_BLK_BYTES);
      reg_step_mask   <= 5'b10000;
      reg_step_x2     <= 6'(2 * LPARA_BLK_BYTES);
      reg_blk_last    <= 5'd0;
      reg_off_last    <= 5'd0;
      reg_bpb_log2    <= 3'd4;
      reg_bpb_mask    <= 5'd15;
    end else if (i_flush) begin
      reg_blk_idx   <= '0;
      reg_blk_off   <= '0;
      reg_beat      <= '0;
      reg_beat_fill <= '0;
      reg_beat_vld  <= 1'b0;
      reg_beat_pay  <= '0;
    end else if (i_load) begin
      reg_bpb         <= i_bpb;
      reg_bpe         <= i_bpe;
      reg_beat_bytes  <= i_beat_bytes;
      reg_burst_bytes <= i_burst_bytes;
      reg_step        <= w_step_new;
      reg_step_mask   <= ~(w_step_new - 5'd1);
      reg_step_x2     <= {w_step_new, 1'b0};
      reg_blk_last    <= i_bpb - w_step_new;
      reg_bpb_log2    <= w_bpb_log2;
      reg_bpb_mask    <= i_bpb - 5'd1;
      reg_off_last    <= i_beat_bytes - w_step_new;
      reg_blk_idx     <= '0;
      reg_blk_off     <= '0;
      reg_beat        <= '0;
      reg_beat_fill   <= '0;
      reg_beat_vld    <= 1'b0;
      reg_beat_pay    <= '0;
    end else begin
      if (reg_beat_vld && i_beat_ready) begin
        reg_beat_vld  <= 1'b0;
        reg_beat      <= '0;
        reg_beat_fill <= '0;
        reg_beat_pay  <= '0;
      end
      if (w_build) begin
        reg_beat <= w_beat_new;
        if (w_beat_full) begin
          reg_beat_vld  <= 1'b1;
          reg_beat_fill <= '0;
          reg_beat_pay  <= w_fill_base + 5'(w_take);
        end else begin
          reg_beat_fill <= w_fill_base + w_take;
        end
        if (w_ent_end) begin
          reg_blk_idx <= '0;
          reg_blk_off <= '0;
        end else if (w_blk_end) begin
          reg_blk_idx <= reg_blk_idx + 2'd1;
          reg_blk_off <= '0;
        end else begin
          reg_blk_off <= reg_blk_off + reg_step;
        end
      end
    end
  end

  // DMA output condition: the bytes already held (beat and head entry) plus the full entries
  // behind the head must cover min(burst, unread). Entries before the last one of a message are
  // full, so occupancy >= head + needed entries proves the bytes are present.
  // Timing (DEC-052): the condition is computed in a pipeline of short register stages, so that no
  // path has more than one adder or compare. A snapshot of the state (stage 0) moves through all
  // stages together, so every stage holds values of one clock: stage 1 the unread bytes and the
  // head-entry geometry, stage 2 the wanted bytes and the bytes of the head entry, stage 3 the held
  // bytes, stage 4 the bytes still needed (9 bits: a burst is at most 256 bytes, so the 32-bit
  // unread count only matters through "unread >= burst"), stages 5 to 7 the entries, stage 8 the
  // FIFO threshold. Bytes consumed by the unpacker leave the bytes needed unchanged, so a running
  // stream keeps them stable. The condition rises only when stage 4 has been unchanged for the
  // whole pipeline and the library flag has had time to follow the threshold, which makes it a
  // subset of the unpipelined condition, a few clocks later.
  assign w_unread_lo = 10'({w_rem_bit8, w_rem_lo}) + 10'(reg_beat_fill) +
                       (reg_beat_vld ? 10'(reg_beat_pay) : 10'd0);

  // Stage 0 and stage 1 of the bytes held by the FIFO entries and not yet moved into the beat
  // buffer; the result w_hf_p1 is valid with stage 1.
  if (PARA_LANE_NUM > 1) begin : gen_held_cnt
    logic [LPARA_KNOWN_W-1:0]        reg_known;
    logic [LPARA_KNOWN_W-1:0]        w_known_nxt;
    logic                            reg_cnt_v1;
    logic [2:0]                      reg_cnt_d1;
    logic                            reg_cnt_v2;
    logic [2:0]                      reg_cnt_d2;
    logic                            w_resync;
    logic [LPARA_KNOWN_W-1:0]        reg_p0_known;
    logic [1:0]                      reg_p0_idx;
    logic [4:0]                      reg_p0_off;
    logic [LPARA_KNOWN_W+4:0]        reg_p1_kb;
    logic [5:0]                      reg_p1_hu;
    logic                            reg_p1_kvalid;
    logic [LPARA_KNOWN_W+4:0]        w_known_bytes;
    logic [5:0]                      w_head_used;
    logic [9:0]                      w_diff;

    // The count FIFO is read as soon as it is not empty; the count then waits two clocks before
    // it is added. The data FIFO and the count FIFO see their write pointers through separate
    // synchronizers, so a count can be visible one clock before its entry; two clocks of delay
    // make the count visible after the entry, never before.
    assign o_cnt_rd_en = i_cnt_valid;

    // Blocks the FIFO holds: counts added when they arrive, the blocks of an entry removed when
    // the entry is popped. A pop can come before its count; the value is then negative (two's
    // complement, most significant bit set), which only makes the condition later. The count is
    // cleared by flush, and is set to zero whenever both FIFOs are empty and no count is on its
    // way (w_resync): then no block is held, so any drift, for example counts of entries that a
    // software reset of the FIFO removed, disappears.
    always_comb begin : p_com_known
      w_known_nxt = reg_known;
      if (reg_cnt_v2)
        w_known_nxt = w_known_nxt + LPARA_KNOWN_W'(reg_cnt_d2);
      if (o_rd_en)
        w_known_nxt = w_known_nxt - LPARA_KNOWN_W'(w_blk_cnt);
    end

    assign w_resync = i_empty & ~i_cnt_valid & ~reg_cnt_v1 & ~reg_cnt_v2;

    always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_known
      if (!i_rst_n_bus) begin
        reg_known  <= '0;
        reg_cnt_v1 <= 1'b0;
        reg_cnt_d1 <= '0;
        reg_cnt_v2 <= 1'b0;
        reg_cnt_d2 <= '0;
      end else begin
        reg_cnt_v1 <= i_cnt_valid & ~i_flush;
        reg_cnt_d1 <= i_cnt_data;
        reg_cnt_v2 <= reg_cnt_v1 & ~i_flush;
        reg_cnt_d2 <= reg_cnt_d1;
        if (i_flush || w_resync)
          reg_known <= '0;
        else
          reg_known <= w_known_nxt;
      end
    end

    // Stage 0: snapshot of the block count and the head-entry position. Stage 1: bytes of the
    // blocks counted, and the bytes of the head entry already moved (at most 63).
    assign w_known_bytes = (LPARA_KNOWN_W+5)'(reg_p0_known) << reg_bpb_log2;
    assign w_head_used   = (6'(reg_p0_idx) << reg_bpb_log2) + 6'(reg_p0_off);

    // Stage 2: bytes of the blocks counted minus the bytes moved, limited to 511 and to zero.
    assign w_diff = reg_p1_kb[9:0] - 10'(reg_p1_hu);
    always_comb begin : p_com_held_fifo
      w_hf_p2 = '0;
      casez ({reg_p1_kvalid, (reg_p1_kb[LPARA_KNOWN_W+4:10] != '0),
              (reg_p1_kb[9:0] < 10'(reg_p1_hu)), w_diff[9]})
        4'b11??: w_hf_p2 = 9'd511;
        4'b101?: w_hf_p2 = 9'd0;
        4'b1001: w_hf_p2 = 9'd511;
        4'b1000: w_hf_p2 = w_diff[8:0];
        default: w_hf_p2 = 9'd0;
      endcase
    end

    always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_held_cnt
      if (!i_rst_n_bus) begin
        reg_p0_known  <= '0;
        reg_p0_idx    <= '0;
        reg_p0_off    <= '0;
        reg_p1_kb     <= '0;
        reg_p1_hu     <= '0;
        reg_p1_kvalid <= 1'b0;
      end else begin
        reg_p0_known  <= reg_known;
        reg_p0_idx    <= reg_blk_idx;
        reg_p0_off    <= reg_blk_off;
        reg_p1_kb     <= w_known_bytes;
        reg_p1_hu     <= w_head_used;
        reg_p1_kvalid <= ~reg_p0_empty & ~reg_p0_known[LPARA_KNOWN_W-1];
      end
    end
  end else begin : gen_held_occ
    logic [2:0]                      reg_p0_cd;
    logic [4:0]                      reg_p0_off;
    logic [8:0]                      reg_p1_hf;

    assign o_cnt_rd_en = 1'b0;

    // Stage 0: snapshot of the blocks left in the head entry and the block offset. Stage 1: the
    // bytes of the head entry that are not yet moved (zero when the FIFO is empty). Stage 2 repeats
    // it so that both lane counts have the same pipeline length.
    always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_held_occ
      if (!i_rst_n_bus) begin
        reg_p0_cd  <= '0;
        reg_p0_off <= '0;
        reg_p1_hf  <= '0;
      end else begin
        reg_p0_cd  <= w_blk_cnt - 3'(reg_blk_idx);
        reg_p0_off <= reg_blk_off;
        reg_p1_hf  <= reg_p0_empty ? 9'd0 : ((9'(reg_p0_cd) << reg_bpb_log2) - 9'(reg_p0_off));
      end
    end
    assign w_hf_p2 = reg_p1_hf;
  end

  // Stage 2 inputs: wanted bytes from the unread bytes of stage 1.
  assign w_want = (reg_p1_big || (reg_p1_ul >= 10'(reg_burst_bytes))) ? reg_burst_bytes :
                  reg_p1_ul[8:0];
  // Stage 4: the bytes still needed.
  assign w_need_bytes = (reg_p3_want > reg_p3_held) ? (reg_p3_want - reg_p3_held) : 9'd0;

  // Log2 of the bytes per block (a power of two: 16, or the CFB segment bytes 1 to 8), decoded from
  // the loaded value and kept in a register together with the mask of the byte offset in a block.
  always_comb begin : p_com_bpb_log2
    w_bpb_log2 = 3'd0;
    casez (i_bpb[4:1])
      4'b1???: w_bpb_log2 = 3'd4;
      4'b01??: w_bpb_log2 = 3'd3;
      4'b001?: w_bpb_log2 = 3'd2;
      4'b0001: w_bpb_log2 = 3'd1;
      default: w_bpb_log2 = 3'd0;
    endcase
  end

  // Quotient of a 10-bit value divided by 3, one base-4 digit per step (remainder 0 to 2): five
  // short steps instead of a divider (DEC-052, item C4).
  function automatic logic [9:0] f_div3(input logic [9:0] i_value);
    logic [1:0] w_rm3;
    logic [3:0] w_val;
    logic [9:0] w_quo;
    w_rm3 = 2'd0;
    w_quo = '0;
    for (int dig = 4; dig >= 0; dig--) begin
      w_val = {w_rm3, i_value[2*dig +: 2]};
      case (w_val)
        4'd0, 4'd1, 4'd2:   begin w_quo[2*dig +: 2] = 2'd0; w_rm3 = w_val[1:0];          end
        4'd3, 4'd4, 4'd5:   begin w_quo[2*dig +: 2] = 2'd1; w_rm3 = 2'(w_val - 4'd3);    end
        4'd6, 4'd7, 4'd8:   begin w_quo[2*dig +: 2] = 2'd2; w_rm3 = 2'(w_val - 4'd6);    end
        default:            begin w_quo[2*dig +: 2] = 2'd3; w_rm3 = 2'(w_val - 4'd9);    end
      endcase
    end
    return w_quo;
  endfunction

  // Stages 5 to 8: entries needed behind the head, as the FIFO empty threshold (occupancy <=
  // threshold). Stage 5 converts bytes into blocks, stage 6 adds the rounding term of the entry
  // size, stage 7 divides by the blocks per entry, stage 8 adds the head entry and subtracts one.
  always_comb begin : p_com_need
    w_need_blk = (10'(reg_need_bytes) >> reg_bpb_log2) +
                 10'(|(reg_need_bytes[4:0] & reg_bpb_mask));
    w_ent_t    = reg_p5_blk;
    case (reg_bpe)
      3'd2:    w_ent_t = reg_p5_blk + 10'd1;
      3'd3:    w_ent_t = reg_p5_blk + 10'd2;
      3'd4:    w_ent_t = reg_p5_blk + 10'd3;
      default: w_ent_t = reg_p5_blk;
    endcase
    w_need_ent = '0;
    case (reg_bpe)
      3'd1:    w_need_ent = reg_p6_t;
      3'd2:    w_need_ent = reg_p6_t >> 1;
      3'd3:    w_need_ent = f_div3(reg_p6_t);
      3'd4:    w_need_ent = reg_p6_t >> 2;
      default: w_need_ent = '0;
    endcase
    w_thr = PARA_THR_W'(reg_p7_ent + (reg_p7_empty ? 10'd0 : 10'd1));
    if (w_thr != '0)
      w_thr = w_thr - PARA_THR_W'(1);
  end

  // Registered threshold to the library FIFO (one lane only; the count path does not use it).
  assign o_empty_thr = (PARA_LANE_NUM > 1) ? '0 : reg_thr;

  // The pipeline. reg_still counts the clocks in which stage 4 (bytes needed, FIFO empty, unread
  // bytes) did not change and the bus took no beat; the condition needs LPARA_STILL clocks, which
  // covers the stages after stage 4 and the lag of the library threshold flag. A beat taken by the
  // bus lowers the bytes held, so it restarts the count; a flush or a load restarts it too.
  always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_dma
    if (!i_rst_n_bus) begin
      reg_p0_rem      <= '0;
      reg_p0_big      <= 1'b0;
      reg_p0_hbeat    <= '0;
      reg_p0_empty    <= 1'b1;
      reg_p0_unr      <= 1'b0;
      reg_p1_ul       <= '0;
      reg_p1_big      <= 1'b0;
      reg_p1_hbeat    <= '0;
      reg_p1_empty    <= 1'b1;
      reg_p1_unr      <= 1'b0;
      reg_p2_want     <= '0;
      reg_p2_hf       <= '0;
      reg_p2_hbeat    <= '0;
      reg_p2_empty    <= 1'b1;
      reg_p2_unr      <= 1'b0;
      reg_p3_want     <= '0;
      reg_p3_held     <= '0;
      reg_p3_empty    <= 1'b1;
      reg_p3_unr      <= 1'b0;
      reg_need_bytes  <= '0;
      reg_need_empty  <= 1'b1;
      reg_need_unread <= 1'b0;
      reg_p4_need_d   <= '0;
      reg_p4_empty_d  <= 1'b1;
      reg_p4_unr_d    <= 1'b0;
      reg_still       <= '0;
      reg_p5_blk      <= '0;
      reg_p5_empty    <= 1'b1;
      reg_p5_unr      <= 1'b0;
      reg_p5_zero     <= 1'b1;
      reg_p6_t        <= '0;
      reg_p6_empty    <= 1'b1;
      reg_p6_unr      <= 1'b0;
      reg_p6_zero     <= 1'b1;
      reg_p7_ent      <= '0;
      reg_p7_empty    <= 1'b1;
      reg_p7_unr      <= 1'b0;
      reg_p7_zero     <= 1'b1;
      reg_thr         <= '0;
      reg_p8_unr      <= 1'b0;
      reg_p8_zero     <= 1'b1;
      reg_dma_cond    <= 1'b0;
    end else begin
      // Stage 0: snapshot
      reg_p0_rem      <= {w_rem_bit8, w_rem_lo};
      reg_p0_big      <= w_rem_ge512;
      reg_p0_hbeat    <= 6'(reg_beat_fill) + (reg_beat_vld ? 6'(reg_beat_pay) : 6'd0);
      reg_p0_empty    <= i_empty;
      reg_p0_unr      <= o_unread_nz;
      // Stage 1: unread bytes
      reg_p1_ul       <= 10'(reg_p0_rem) + 10'(reg_p0_hbeat);
      reg_p1_big      <= reg_p0_big;
      reg_p1_hbeat    <= reg_p0_hbeat;
      reg_p1_empty    <= reg_p0_empty;
      reg_p1_unr      <= reg_p0_unr;
      // Stage 2: wanted bytes, bytes of the head entry
      reg_p2_want     <= w_want;
      reg_p2_hf       <= w_hf_p2;
      reg_p2_hbeat    <= reg_p1_hbeat;
      reg_p2_empty    <= reg_p1_empty;
      reg_p2_unr      <= reg_p1_unr;
      // Stage 3: held bytes
      reg_p3_want     <= reg_p2_want;
      reg_p3_held     <= 9'(reg_p2_hbeat) + reg_p2_hf;
      reg_p3_empty    <= reg_p2_empty;
      reg_p3_unr      <= reg_p2_unr;
      // Stage 4: bytes still needed
      reg_need_bytes  <= w_need_bytes;
      reg_need_empty  <= reg_p3_empty;
      reg_need_unread <= reg_p3_unr;
      reg_p4_need_d   <= reg_need_bytes;
      reg_p4_empty_d  <= reg_need_empty;
      reg_p4_unr_d    <= reg_need_unread;
      if ((reg_need_bytes != reg_p4_need_d) || (reg_need_empty != reg_p4_empty_d) ||
          (reg_need_unread != reg_p4_unr_d) || (reg_beat_vld & i_beat_ready) ||
          i_flush || i_load)
        reg_still <= '0;
      else if (reg_still != 4'(LPARA_STILL))
        reg_still <= reg_still + 4'd1;
      // Stage 5: blocks
      reg_p5_blk      <= w_need_blk;
      reg_p5_empty    <= reg_need_empty;
      reg_p5_unr      <= reg_need_unread;
      reg_p5_zero     <= (reg_need_bytes == '0);
      // Stage 6: blocks plus the rounding term
      reg_p6_t        <= w_ent_t;
      reg_p6_empty    <= reg_p5_empty;
      reg_p6_unr      <= reg_p5_unr;
      reg_p6_zero     <= reg_p5_zero;
      // Stage 7: entries
      reg_p7_ent      <= w_need_ent;
      reg_p7_empty    <= reg_p6_empty;
      reg_p7_unr      <= reg_p6_unr;
      reg_p7_zero     <= reg_p6_zero;
      // Stage 8: threshold
      reg_thr         <= w_thr;
      reg_p8_unr      <= reg_p7_unr;
      reg_p8_zero     <= reg_p7_zero;
      reg_dma_cond    <= o_unread_nz & reg_p8_unr & (reg_still == 4'(LPARA_STILL)) & w_cond_fifo;
    end
  end

  // FIFO part of the DMA condition. One lane: all bytes are held, or the FIFO occupancy is above
  // the threshold that covers the missing entries. More lanes: the exact block count is in the
  // bytes of stage 2, so the bytes are present when nothing is missing.
  if (PARA_LANE_NUM > 1) begin : gen_cond_cnt
    assign w_cond_fifo = reg_p8_zero;
  end else begin : gen_cond_occ
    assign w_cond_fifo = reg_p8_zero | ~i_empty_thr_flag;
  end

  // Registered DMA output condition.
  assign o_dma_cond = reg_dma_cond;

endmodule
