/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : Round datapath of the DES engine (spec 5.1, 5.3, 14.2, DP-101, DP-104): the 64-bit
 *                state (L and R halves), the initial permutation at load, one or two Feistel rounds
 *                per CORE clock (expansion, exclusive-or with the round key, eight S-boxes,
 *                permutation, exclusive-or with the left half), the exchange of the halves that is
 *                folded into the last round step of a stage, and the final permutation on the
 *                output. After a stage the state holds the pair (R16, L16), so the next stage of
 *                Triple DES starts with no permutation (FP of one stage and IP of the next cancel).
 *                The tables are generated from FIPS 46-3 (REF-002) by a checked script.
 * Decisions    : DEC-054, DEC-060 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_rnd #(
  // Parameter Description: Feistel rounds executed per CORE clock.
  // Parameter values: 1 or 2; default is 1.
  // Parameter unit: round
  parameter logic [31:0] PARA_DES_RND_CLK = 1,
  localparam logic [31:0] LPARA_BLK_W = 64,
  localparam logic [31:0] LPARA_HALF_W = 32,
  localparam logic [31:0] LPARA_RK_W = 48,
  localparam logic [31:0] LPARA_SBOX_NUM = 8,
  localparam logic [31:0] LPARA_SBOX_IN_W = 6,
  localparam logic [31:0] LPARA_SBOX_OUT_W = 4
) (
  // Clock and reset (CORE domain)
  input  wire                    i_clk_core,
  input  wire                    i_rst_n_core,

  // Control from the engine FSM
  input  wire                    i_zero,
  input  wire                    i_ld,
  input  wire                    i_step,
  input  wire                    i_swap,

  // Data and round keys
  input  wire  [LPARA_BLK_W-1:0] i_blk,
  input  wire  [LPARA_RK_W-1:0]  i_rk0,
  input  wire  [LPARA_RK_W-1:0]  i_rk1,
  output logic [LPARA_BLK_W-1:0] o_blk
);

  // Internal signal declarations
  logic [LPARA_HALF_W-1:0] reg_l;
  logic [LPARA_HALF_W-1:0] reg_r;
  logic [LPARA_HALF_W-1:0] w_l_nxt;
  logic [LPARA_HALF_W-1:0] w_r_nxt;
  logic [LPARA_BLK_W-1:0]  w_ip;
  logic [LPARA_BLK_W-1:0]  w_state;
  logic [LPARA_RK_W-1:0]   w_xa;
  logic [LPARA_HALF_W-1:0] w_sa;
  logic [LPARA_HALF_W-1:0] w_pa;
  logic [LPARA_HALF_W-1:0] w_ra;
  logic [LPARA_HALF_W-1:0] w_la_out;
  logic [LPARA_HALF_W-1:0] w_ra_out;

  // Initial permutation of the loaded block and final permutation of the state.
  assign w_ip    = {i_blk[6], i_blk[14], i_blk[22], i_blk[30], i_blk[38], i_blk[46], i_blk[54],
                    i_blk[62], i_blk[4], i_blk[12], i_blk[20], i_blk[28], i_blk[36], i_blk[44],
                    i_blk[52], i_blk[60], i_blk[2], i_blk[10], i_blk[18], i_blk[26], i_blk[34],
                    i_blk[42], i_blk[50], i_blk[58], i_blk[0], i_blk[8], i_blk[16], i_blk[24],
                    i_blk[32], i_blk[40], i_blk[48], i_blk[56], i_blk[7], i_blk[15], i_blk[23],
                    i_blk[31], i_blk[39], i_blk[47], i_blk[55], i_blk[63], i_blk[5], i_blk[13],
                    i_blk[21], i_blk[29], i_blk[37], i_blk[45], i_blk[53], i_blk[61], i_blk[3],
                    i_blk[11], i_blk[19], i_blk[27], i_blk[35], i_blk[43], i_blk[51], i_blk[59],
                    i_blk[1], i_blk[9], i_blk[17], i_blk[25], i_blk[33], i_blk[41], i_blk[49],
                    i_blk[57]};
  assign w_state = {reg_l, reg_r};
  assign o_blk   = {w_state[24], w_state[56], w_state[16], w_state[48], w_state[8], w_state[40],
                    w_state[0], w_state[32], w_state[25], w_state[57], w_state[17], w_state[49],
                    w_state[9], w_state[41], w_state[1], w_state[33], w_state[26], w_state[58],
                    w_state[18], w_state[50], w_state[10], w_state[42], w_state[2], w_state[34],
                    w_state[27], w_state[59], w_state[19], w_state[51], w_state[11], w_state[43],
                    w_state[3], w_state[35], w_state[28], w_state[60], w_state[20], w_state[52],
                    w_state[12], w_state[44], w_state[4], w_state[36], w_state[29], w_state[61],
                    w_state[21], w_state[53], w_state[13], w_state[45], w_state[5], w_state[37],
                    w_state[30], w_state[62], w_state[22], w_state[54], w_state[14], w_state[46],
                    w_state[6], w_state[38], w_state[31], w_state[63], w_state[23], w_state[55],
                    w_state[15], w_state[47], w_state[7], w_state[39]};

  // First round of the clock: f(R, K) = P(S(E(R) xor K)), new right half = L xor f, new left = R.
  assign w_xa = {reg_r[0], reg_r[31], reg_r[30], reg_r[29], reg_r[28], reg_r[27], reg_r[28],
                 reg_r[27], reg_r[26], reg_r[25], reg_r[24], reg_r[23], reg_r[24], reg_r[23],
                 reg_r[22], reg_r[21], reg_r[20], reg_r[19], reg_r[20], reg_r[19], reg_r[18],
                 reg_r[17], reg_r[16], reg_r[15], reg_r[16], reg_r[15], reg_r[14], reg_r[13],
                 reg_r[12], reg_r[11], reg_r[12], reg_r[11], reg_r[10], reg_r[9], reg_r[8],
                 reg_r[7], reg_r[8], reg_r[7], reg_r[6], reg_r[5], reg_r[4], reg_r[3], reg_r[4],
                 reg_r[3], reg_r[2], reg_r[1], reg_r[0], reg_r[31]} ^ i_rk0;

  for (genvar sb = 0; sb < LPARA_SBOX_NUM; sb++) begin : gen_sbox_a
    m_aesgcm_des_sbox #(
      .PARA_SBOX_IDX (32'(sb) + 32'd1)
    ) u_sbox (
      .i_in  (w_xa[LPARA_RK_W-1-LPARA_SBOX_IN_W*sb -: LPARA_SBOX_IN_W]),
      .o_out (w_sa[LPARA_HALF_W-1-LPARA_SBOX_OUT_W*sb -: LPARA_SBOX_OUT_W])
    );
  end

  assign w_pa = {w_sa[16], w_sa[25], w_sa[12], w_sa[11], w_sa[3], w_sa[20], w_sa[4], w_sa[15],
                 w_sa[31], w_sa[17], w_sa[9], w_sa[6], w_sa[27], w_sa[14], w_sa[1], w_sa[22],
                 w_sa[30], w_sa[24], w_sa[8], w_sa[18], w_sa[0], w_sa[5], w_sa[29], w_sa[23],
                 w_sa[13], w_sa[19], w_sa[2], w_sa[26], w_sa[10], w_sa[21], w_sa[28], w_sa[7]};
  assign w_ra = reg_l ^ w_pa;

  if (PARA_DES_RND_CLK == 2) begin : gen_two_rnd
    // Second round of the clock, chained on the first one (DP-104).
    logic [LPARA_RK_W-1:0]   w_xb;
    logic [LPARA_HALF_W-1:0] w_sb;
    logic [LPARA_HALF_W-1:0] w_pb;

    assign w_xb = {w_ra[0], w_ra[31], w_ra[30], w_ra[29], w_ra[28], w_ra[27], w_ra[28], w_ra[27],
                   w_ra[26], w_ra[25], w_ra[24], w_ra[23], w_ra[24], w_ra[23], w_ra[22], w_ra[21],
                   w_ra[20], w_ra[19], w_ra[20], w_ra[19], w_ra[18], w_ra[17], w_ra[16], w_ra[15],
                   w_ra[16], w_ra[15], w_ra[14], w_ra[13], w_ra[12], w_ra[11], w_ra[12], w_ra[11],
                   w_ra[10], w_ra[9], w_ra[8], w_ra[7], w_ra[8], w_ra[7], w_ra[6], w_ra[5],
                   w_ra[4], w_ra[3], w_ra[4], w_ra[3], w_ra[2], w_ra[1], w_ra[0], w_ra[31]} ^ i_rk1;

    for (genvar sb = 0; sb < LPARA_SBOX_NUM; sb++) begin : gen_sbox_b
      m_aesgcm_des_sbox #(
        .PARA_SBOX_IDX (32'(sb) + 32'd1)
      ) u_sbox (
        .i_in  (w_xb[LPARA_RK_W-1-LPARA_SBOX_IN_W*sb -: LPARA_SBOX_IN_W]),
        .o_out (w_sb[LPARA_HALF_W-1-LPARA_SBOX_OUT_W*sb -: LPARA_SBOX_OUT_W])
      );
    end

    assign w_pb     = {w_sb[16], w_sb[25], w_sb[12], w_sb[11], w_sb[3], w_sb[20], w_sb[4], w_sb[15],
                       w_sb[31], w_sb[17], w_sb[9], w_sb[6], w_sb[27], w_sb[14], w_sb[1], w_sb[22],
                       w_sb[30], w_sb[24], w_sb[8], w_sb[18], w_sb[0], w_sb[5], w_sb[29], w_sb[23],
                       w_sb[13], w_sb[19], w_sb[2], w_sb[26], w_sb[10], w_sb[21], w_sb[28], w_sb[7]};
    assign w_la_out = w_ra;
    assign w_ra_out = reg_r ^ w_pb;
  end else begin : gen_one_rnd
    // One round per clock; the second round key is not used.
    assign w_la_out = reg_r;
    assign w_ra_out = w_ra;
  end

  // The halves leave the last step of a stage exchanged: (R16, L16).
  assign w_l_nxt = i_swap ? w_ra_out : w_la_out;
  assign w_r_nxt = i_swap ? w_la_out : w_ra_out;

  // State register: clear, load through IP, step; otherwise hold.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_state
    if (!i_rst_n_core) begin
      reg_l <= '0;
      reg_r <= '0;
    end else begin
      casez ({i_zero, i_ld, i_step})
        3'b1??: begin
          reg_l <= '0;
          reg_r <= '0;
        end
        3'b01?: begin
          reg_l <= w_ip[LPARA_BLK_W-1 -: LPARA_HALF_W];
          reg_r <= w_ip[LPARA_HALF_W-1:0];
        end
        3'b001: begin
          reg_l <= w_l_nxt;
          reg_r <= w_r_nxt;
        end
        default: begin
          reg_l <= reg_l;
          reg_r <= reg_r;
        end
      endcase
    end
  end

endmodule
