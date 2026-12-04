/*
 * Project      : AES-128/AES-256 ECB/CBC/CFB/OFB/CTR
 * Author       : Nguyen Hung Quan (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-03
 * Description  : Iterative (folded) block lane: one AES round hardware per lane, reused for every
 *                round. One block is in flight per lane; it takes 10 (AES-128) or 14 (AES-256)
 *                clocks, or twice as many with PARA_AES_RND_SPLIT = 1 (one half round per clock).
 *                The port list equals the one of m_aes128_256_pipe_lane, so the lane array and
 *                the core use either lane unchanged. The result is a register output.
 *                A new block is accepted when the lane is idle or when its result leaves in the
 *                same clock.
 */
`timescale 1ns/1ps

module m_aes128_256_iter_lane #(
  // Parameter Description: S-box implementation, 0 = table, 1 = composite field.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_SBOX_IMPL = 0,
  // Parameter Description: cipher direction built, 0 = both, 1 = encrypt only, 2 = decrypt only.
  // Parameter values: 0, 1 or 2; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_DIR_MODE = 0,
  // Parameter Description: clocks per round, 0 = one, 1 = two (substitution, then mixing and key).
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_RND_SPLIT = 0,
  localparam logic [31:0] LPARA_AES_BLOCK_W = 128,
  localparam logic [31:0] LPARA_AES128_LAST_ROUND_IDX = 9,
  localparam logic [31:0] LPARA_AES256_LAST_ROUND_IDX = 13,
  localparam logic [31:0] LPARA_AES128_KEY_NUM = 11,
  localparam logic [31:0] LPARA_AES256_KEY_NUM = 15
) (
  // Clock, reset, and clear
  input  wire           i_clk_core,
  input  wire           i_rst_n_core,
  input  wire           i_clear,

  // Message key context
  input  wire           i_key_size,
  input  wire           i_decipher,
  input  wire  [1919:0] i_round_keys,

  // Input block stream
  input  wire           i_valid,
  output logic          o_ready,
  input  wire  [127:0]  i_data,
  input  wire           i_lane_active,
  input  wire           i_last,
  input  wire  [127:0]  i_post_xor_data,

  // Result stream
  output logic          o_valid,
  input  wire           i_ready,
  output logic [127:0]  o_data,
  output logic          o_lane_active,
  output logic          o_last,
  output logic [127:0]  o_post_xor_data
);

  // Internal signal declarations
  logic          reg_busy;
  logic          reg_done;
  logic          reg_half;
  logic [3:0]    reg_kidx;
  logic          reg_final;
  logic [127:0]  reg_state;
  logic          reg_active;
  logic          reg_last;
  logic [127:0]  reg_post_xor;
  logic          w_dec;
  logic [3:0]    w_last_rnd;
  logic [3:0]    w_init_idx;
  logic [127:0]  w_init_key;
  logic [127:0]  w_round_key;
  logic [127:0]  w_round_out;
  logic [127:0]  w_part_a_out;
  logic [127:0]  w_part_b_out;
  logic          w_accept;
  logic          w_take;
  logic          w_step;
  logic          w_adv;

  // A direction that is built alone makes the selection a constant.
  assign w_dec = (PARA_AES_DIR_MODE == 32'd1) ? 1'b0 :
                 ((PARA_AES_DIR_MODE == 32'd2) ? 1'b1 : i_decipher);

  // Last round index and the round-key index of the initial AddRoundKey.
  assign w_last_rnd = i_key_size ? 4'(LPARA_AES256_LAST_ROUND_IDX) : 4'(LPARA_AES128_LAST_ROUND_IDX);
  assign w_init_idx = w_dec ? (i_key_size ? 4'(LPARA_AES256_KEY_NUM - 1) : 4'(LPARA_AES128_KEY_NUM - 1)) : 4'd0;
  assign w_init_key = i_round_keys[w_init_idx * LPARA_AES_BLOCK_W +: LPARA_AES_BLOCK_W];

  // The round key of the running round is selected by a register-held index.
  assign w_round_key = i_round_keys[reg_kidx * LPARA_AES_BLOCK_W +: LPARA_AES_BLOCK_W];

  // A new block is taken when the lane is idle, or when its result is taken in this clock.
  assign w_accept = i_valid & o_ready;
  assign w_take   = reg_done & i_ready;
  assign o_ready  = (~reg_busy & ~reg_done) | w_take;
  assign w_step   = reg_busy;
  assign o_valid  = reg_done;

  assign o_data          = reg_state;
  assign o_lane_active   = reg_active;
  assign o_last          = reg_last;
  assign o_post_xor_data = reg_post_xor;

  // The key index advances after a whole round: after a clock without split, after the second clock
  // of a round with split.
  assign w_adv = (PARA_AES_RND_SPLIT == 32'd0) ? w_step : (w_step & reg_half);

  if (PARA_AES_RND_SPLIT == 32'd0) begin : gen_whole
    m_aes128_256_aes_round #(
      .PARA_AES_ROUND_PART (32'd0),
      .PARA_AES_SBOX_IMPL  (PARA_AES_SBOX_IMPL),
      .PARA_AES_DIR_MODE   (PARA_AES_DIR_MODE)
    ) u_aes128_256_aes_round (
      .i_state      (reg_state),
      .i_round_key  (w_round_key),
      .o_state      (w_round_out),
      .i_final      (reg_final),
      .i_decipher   (i_decipher)
    );
    assign w_part_a_out = '0;
    assign w_part_b_out = '0;
  end else begin : gen_halves
    m_aes128_256_aes_round #(
      .PARA_AES_ROUND_PART (32'd1),
      .PARA_AES_SBOX_IMPL  (PARA_AES_SBOX_IMPL),
      .PARA_AES_DIR_MODE   (PARA_AES_DIR_MODE)
    ) u_aes128_256_part_a (
      .i_state      (reg_state),
      .i_round_key  (128'd0),
      .o_state      (w_part_a_out),
      .i_final      (1'b0),
      .i_decipher   (i_decipher)
    );
    m_aes128_256_aes_round #(
      .PARA_AES_ROUND_PART (32'd2),
      .PARA_AES_SBOX_IMPL  (PARA_AES_SBOX_IMPL),
      .PARA_AES_DIR_MODE   (PARA_AES_DIR_MODE)
    ) u_aes128_256_part_b (
      .i_state      (reg_state),
      .i_round_key  (w_round_key),
      .o_state      (w_part_b_out),
      .i_final      (reg_final),
      .i_decipher   (i_decipher)
    );
    assign w_round_out = reg_half ? w_part_b_out : w_part_a_out;
  end

  // Lane control and datapath registers.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_lane
    if (!i_rst_n_core) begin
      reg_busy     <= 1'b0;
      reg_done     <= 1'b0;
      reg_half     <= 1'b0;
      reg_kidx     <= '0;
      reg_final    <= 1'b0;
      reg_state    <= '0;
      reg_active   <= 1'b0;
      reg_last     <= 1'b0;
      reg_post_xor <= '0;
    end else if (i_clear) begin
      reg_busy     <= 1'b0;
      reg_done     <= 1'b0;
      reg_half     <= 1'b0;
      reg_kidx     <= '0;
      reg_final    <= 1'b0;
      reg_state    <= '0;
      reg_active   <= 1'b0;
      reg_last     <= 1'b0;
      reg_post_xor <= '0;
    end else begin
      casez ({w_accept, w_take, w_step})
        3'b1??: begin
          // Capture the block with the initial AddRoundKey; round 0 uses the next key in the
          // direction of the cipher (index 1 for encryption, last - 1 for decryption).
          reg_busy     <= 1'b1;
          reg_done     <= 1'b0;
          reg_half     <= 1'b0;
          reg_kidx     <= w_dec ? (w_init_idx - 4'd1) : 4'd1;
          reg_final    <= 1'b0;
          reg_state    <= i_data ^ w_init_key;
          reg_active   <= i_lane_active;
          reg_last     <= i_last;
          reg_post_xor <= i_post_xor_data;
        end
        3'b01?: begin
          // The result was taken and no block follows: clear the datapath.
          reg_done     <= 1'b0;
          reg_state    <= '0;
          reg_active   <= 1'b0;
          reg_last     <= 1'b0;
          reg_post_xor <= '0;
        end
        3'b001: begin
          reg_state <= w_round_out;
          if (PARA_AES_RND_SPLIT != 32'd0)
            reg_half <= ~reg_half;
          if (w_adv) begin
            // reg_kidx moves one key per round in the direction of the cipher; reg_final marks
            // the last round.
            if (reg_final) begin
              reg_busy <= 1'b0;
              reg_done <= 1'b1;
            end else begin
              reg_kidx  <= w_dec ? (reg_kidx - 4'd1) : (reg_kidx + 4'd1);
              reg_final <= w_dec ? (reg_kidx == 4'd1) : ((reg_kidx + 4'd1) == (w_last_rnd + 4'd1));
            end
          end
        end
        default: begin
        end
      endcase
    end
  end

endmodule
