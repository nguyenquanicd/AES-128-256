/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-11-25
 * Description  : Core-side decoder of an input FIFO entry (spec 9.2, 10.4 item 1). It splits the
 *                entry into blocks and the prefix lane mask, counts the valid blocks and the
 *                stream bytes that the entry carries for the current segment (min of the
 *                segment remainder and blocks x bytes per block), and reports a segment error when
 *                the entry tag or its end-of-segment flag disagrees with the sequencer count
 *                (LEN_ERR, ERR-002). Combinational.
 * Decisions    : DEC-018, DEC-021 (spec section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_fmt_in #(
  // Parameter Description: number of 128-bit blocks of one entry (PARA_AES_LANE_NUM).
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: block
  parameter logic [31:0] PARA_LANE_NUM = 1,
  localparam logic [31:0] LPARA_BLK_W = 128,
  // Width of the capacity (blocks x bytes per block): at most 4 x 31 = 124.
  localparam logic [31:0] LPARA_CAP_W = 7,
  localparam logic [31:0] LPARA_DATA_W = PARA_LANE_NUM * LPARA_BLK_W,
  localparam logic [31:0] LPARA_ENT_W = LPARA_DATA_W + PARA_LANE_NUM + 2
) (
  // Entry and segment state
  input  wire  [LPARA_ENT_W-1:0]   i_ent,
  input  wire                      i_seg_exp,
  input  wire  [7:0]               i_rem_lo,
  input  wire                      i_rem_big,
  input  wire  [4:0]               i_bpb,

  // Decoded entry
  output logic [LPARA_DATA_W-1:0]  o_data,
  output logic [PARA_LANE_NUM-1:0] o_mask,
  output logic [2:0]               o_blk_cnt,
  output logic [7:0]               o_bytes,
  output logic                     o_seg_end,
  output logic                     o_seg_err
);

  // Internal signal declarations
  logic        w_seg;
  logic        w_last;
  logic [LPARA_CAP_W-1:0] w_cap;
  logic        w_fits;

  // Entry fields: {segment, end of segment, lane mask, blocks}.
  assign o_data = i_ent[LPARA_DATA_W-1:0];
  assign o_mask = i_ent[LPARA_DATA_W +: PARA_LANE_NUM];
  assign w_last = i_ent[LPARA_DATA_W + PARA_LANE_NUM];
  assign w_seg  = i_ent[LPARA_DATA_W + PARA_LANE_NUM + 1];

  // Number of valid blocks of the prefix mask, and the capacity blocks x bytes per block. The
  // product of each constant block count with i_bpb is a short shift-and-add, so no multiplier is
  // built (DEC-052, item C3).
  always_comb begin : p_com_cnt
    o_blk_cnt = '0;
    w_cap     = '0;
    for (int idx = 0; idx < PARA_LANE_NUM; idx++) begin
      if (o_mask[idx]) begin
        o_blk_cnt = 3'(idx + 1);
        w_cap     = LPARA_CAP_W'(idx + 1) * LPARA_CAP_W'(i_bpb);
      end
    end
  end

  // Bytes carried for the segment, and the consistency check of the entry with the count.
  // The remainder fits in one entry when it is not above the capacity: then the entry carries the
  // whole remainder and ends the segment; otherwise it carries a full capacity.
  assign w_fits    = ~i_rem_big & (i_rem_lo <= 8'(w_cap));
  assign o_bytes   = w_fits ? i_rem_lo : 8'(w_cap);
  assign o_seg_end = w_fits;
  assign o_seg_err = (w_seg != i_seg_exp) | (w_last != o_seg_end) | (o_blk_cnt == 3'd0);

endmodule
