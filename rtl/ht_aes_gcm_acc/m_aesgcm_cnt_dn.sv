/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-04
 * Description  : 32-bit down counter of remaining bytes, built from four 8-bit parts so that no
 *                path has a borrow chain longer than 8 bits (DEC-052, item C2). The low part is
 *                updated every clock by the bytes taken (below 256); its borrow is registered and
 *                applied to the next part one clock later, and so on up the chain. The exact
 *                value is the stored value minus the pending borrows, so the flags that control
 *                logic needs are exact in every clock: value is zero, value is at least 256, at
 *                least 512, and bit 8 of the value. The full 32-bit value is exact only when no
 *                borrow is pending (o_settled). The caller never takes more than the value holds.
 *                The bytes taken may be given as two candidates with a late select (i_dec_alt_*).
 * Decisions    : DEC-052 (spec section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_cnt_dn (
  // Clock and reset
  input  wire         i_clk_cnt,
  input  wire         i_rst_n_cnt,

  // Load and decrement; load has priority
  input  wire         i_load,
  input  wire  [31:0] i_load_val,
  input  wire         i_dec_en,
  input  wire  [7:0]  i_dec_val,
  input  wire  [7:0]  i_dec_alt_val,
  input  wire         i_dec_alt_sel,

  // Exact flags and values
  output logic [7:0]  o_lo,
  output logic        o_bit8,
  output logic        o_big,
  output logic        o_ge512,
  output logic        o_zero,
  output logic        o_settled,
  output logic [31:0] o_val
);

  // Internal signal declarations
  logic [7:0] reg_p0;
  logic [7:0] reg_p1;
  logic [7:0] reg_p2;
  logic [7:0] reg_p3;
  logic       reg_pb1;
  logic       reg_pb2;
  logic       reg_pb3;
  logic [7:0] w_sub_a;
  logic [7:0] w_sub_b;
  logic [7:0] w_lo_nxt;
  logic       w_borrow;
  logic       reg_zr0;
  logic       reg_zr1;
  logic       reg_or0;
  logic       reg_or1;
  logic [7:0] w_p1_nxt;
  logic [7:0] w_p2_nxt;
  logic [7:0] w_p3_nxt;
  logic       w_pb2_nxt;
  logic       w_pb3_nxt;
  logic       w_zero_b0;
  logic       w_zero_b1;
  logic       w_one_b0;
  logic       w_one_b1;
  logic       w_hi_zero;
  logic       w_hi_one;

  // The bytes taken in this clock are i_dec_val, or i_dec_alt_val when i_dec_alt_sel is 1. Both
  // differences and both borrows are formed from registered values, and the late select and the
  // enable only pick the result, so the select does not wait for an adder.
  assign w_sub_a   = reg_p0 - i_dec_val;
  assign w_sub_b   = reg_p0 - i_dec_alt_val;
  assign w_lo_nxt  = i_dec_en ? (i_dec_alt_sel ? w_sub_b : w_sub_a) : reg_p0;
  assign w_borrow  = i_dec_en & (i_dec_alt_sel ? (reg_p0 < i_dec_alt_val) : (reg_p0 < i_dec_val));

  // The exact upper value is {p3, p2, p1} minus pb1, pb2 * 2^8 and pb3 * 2^16. Every part is
  // 8 bits and a pending borrow is 1 bit, so the upper value is zero exactly when each part
  // equals its pending borrow, and one exactly when the lowest part is 1 + pb1 and the others
  // equal their borrows. The result for the next state is registered twice, once for a next
  // lowest borrow of 0 and once for 1 (DEC-052, item R1); the borrow that is not known yet is
  // registered in the same clock, so the flag is one multiplexer after flops and the late
  // borrow does not enter the cone of the flag registers.

  // Parts and higher borrows of the next state (the new lowest borrow is not needed here).
  assign w_p1_nxt  = reg_pb1 ? (reg_p1 - 8'd1) : reg_p1;
  assign w_p2_nxt  = reg_pb2 ? (reg_p2 - 8'd1) : reg_p2;
  assign w_p3_nxt  = reg_pb3 ? (reg_p3 - 8'd1) : reg_p3;
  assign w_pb2_nxt = reg_pb1 & (reg_p1 == 8'd0);
  assign w_pb3_nxt = reg_pb2 & (reg_p2 == 8'd0);

  // Upper value zero or one for the next state, for a next lowest borrow of 0 and of 1.
  assign w_zero_b0 = (w_p1_nxt == 8'd0) & (w_p2_nxt == {7'd0, w_pb2_nxt}) &
                     (w_p3_nxt == {7'd0, w_pb3_nxt});
  assign w_zero_b1 = (w_p1_nxt == 8'd1) & (w_p2_nxt == {7'd0, w_pb2_nxt}) &
                     (w_p3_nxt == {7'd0, w_pb3_nxt});
  assign w_one_b0  = w_zero_b1;
  assign w_one_b1  = (w_p1_nxt == 8'd2) & (w_p2_nxt == {7'd0, w_pb2_nxt}) &
                     (w_p3_nxt == {7'd0, w_pb3_nxt});

  // The borrow of the lowest part is a flop (reg_pb1) and selects the registered result.
  assign w_hi_zero = reg_pb1 ? reg_zr1 : reg_zr0;
  assign w_hi_one  = reg_pb1 ? reg_or1 : reg_or0;

  // Exact outputs.
  assign o_lo      = reg_p0;
  assign o_bit8    = reg_p1[0] ^ reg_pb1;
  assign o_big     = ~w_hi_zero;
  assign o_ge512   = ~w_hi_zero & ~w_hi_one;
  assign o_zero    = w_hi_zero & (reg_p0 == 8'd0);
  assign o_settled = ~reg_pb1 & ~reg_pb2 & ~reg_pb3;
  assign o_val     = {reg_p3, reg_p2, reg_p1, reg_p0};

  // The four parts and the three pending borrows.
  always_ff @(posedge i_clk_cnt, negedge i_rst_n_cnt) begin : p_ff_cnt
    if (!i_rst_n_cnt) begin
      reg_p0  <= 8'd0;
      reg_p1  <= 8'd0;
      reg_p2  <= 8'd0;
      reg_p3  <= 8'd0;
      reg_pb1 <= 1'b0;
      reg_pb2 <= 1'b0;
      reg_pb3 <= 1'b0;
      reg_zr0 <= 1'b1;
      reg_zr1 <= 1'b0;
      reg_or0 <= 1'b0;
      reg_or1 <= 1'b0;
    end else if (i_load) begin
      reg_p0  <= i_load_val[7:0];
      reg_p1  <= i_load_val[15:8];
      reg_p2  <= i_load_val[23:16];
      reg_p3  <= i_load_val[31:24];
      reg_pb1 <= 1'b0;
      reg_pb2 <= 1'b0;
      reg_pb3 <= 1'b0;
      reg_zr0 <= (i_load_val[31:8] == 24'd0);
      reg_zr1 <= (i_load_val[31:8] == 24'd0);
      reg_or0 <= (i_load_val[31:16] == 16'd0) & (i_load_val[15:8] == 8'd1);
      reg_or1 <= (i_load_val[31:16] == 16'd0) & (i_load_val[15:8] == 8'd1);
    end else begin
      reg_zr0 <= w_zero_b0;
      reg_zr1 <= w_zero_b1;
      reg_or0 <= w_one_b0;
      reg_or1 <= w_one_b1;
      reg_p0  <= w_lo_nxt;
      reg_pb1 <= w_borrow;
      if (reg_pb1)
        reg_p1 <= reg_p1 - 8'd1;
      reg_pb2 <= reg_pb1 & (reg_p1 == 8'd0);
      if (reg_pb2)
        reg_p2 <= reg_p2 - 8'd1;
      reg_pb3 <= reg_pb2 & (reg_p2 == 8'd0);
      if (reg_pb3)
        reg_p3 <= reg_p3 - 8'd1;
    end
  end

endmodule
