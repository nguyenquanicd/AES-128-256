/*
 * Project      : AES-128/AES-256 ECB/CBC/CFB/OFB/CTR
 * Author       : Nguyen Hung Quan (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-03
 * Description  : One combinational AES round, forward or inverse cipher, in two parts so that a
 *                round can be cut into two pipeline stages.
 *                Part A (substitution): forward SubBytes then ShiftRows, inverse InvShiftRows
 *                then InvSubBytes (all byte permutations are wiring).
 *                Part B (mixing and key): forward MixColumns then AddRoundKey, inverse AddRoundKey
 *                then InvMixColumns; the final round has no MixColumns.
 *                InvMixColumns is built from the forward MixColumns datapath with a small
 *                pre-step (Daemen and Rijmen, "The Design of Rijndael", 4.1.3):
 *                u = 4 (a0 + a2), v = 4 (a1 + a3), (a0 + u, a1 + v, a2 + u, a3 + v), so one mixer
 *                serves both directions.
 *                PARA_AES_ROUND_PART: 0 = part A then part B in one clock, 1 = part A only,
 *                2 = part B only.
 *                A round that is cut into two parts with the composite-field S-box and both cipher
 *                directions is cut after the GF inversion (DEC-052, item X1): part A returns the
 *                inversion result of every byte (128 bits), part B starts with the output map and
 *                the row permutation. The register between the parts then holds that result.
 */
`timescale 1ns/1ps

module m_aes128_256_aes_round #(
  // Parameter Description: part of the round that this instance builds.
  // Parameter values: 0 = whole round, 1 = substitution part, 2 = mixing and key part; default 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_ROUND_PART = 0,
  // Parameter Description: S-box implementation, 0 = table, 1 = composite field.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_SBOX_IMPL = 0,
  // Parameter Description: cipher direction built, 0 = both selected by i_decipher,
  // 1 = encrypt only, 2 = decrypt only.
  // Parameter values: 0, 1 or 2; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_DIR_MODE = 0,
  // The cut moves into the S-box when the two parts are separate, the S-box is the composite
  // field one and both directions are built.
  localparam logic [31:0] LPARA_AES_CUT_INV =
    ((PARA_AES_ROUND_PART != 32'd0) && (PARA_AES_SBOX_IMPL == 32'd1) &&
     (PARA_AES_DIR_MODE == 32'd0)) ? 32'd1 : 32'd0,
  localparam logic [31:0] LPARA_AES_BYTE_W = 8,
  localparam logic [31:0] LPARA_AES_BYTE_COUNT = 16
) (
  // AES state and round key
  input  wire  [127:0] i_state,
  input  wire  [127:0] i_round_key,
  output logic [127:0] o_state,

  // Round operation selection
  input  wire          i_final,
  input  wire          i_decipher
);

  // Internal signal declarations
  logic         w_dec;
  logic [127:0] w_sub_in;
  logic [127:0] w_sub_out;
  logic [127:0] w_part_a;
  logic [127:0] w_part_b_in;
  logic [127:0] w_map_out;
  logic [127:0] w_key_state;
  logic [127:0] w_mix_in;
  logic [127:0] w_mix_out;
  logic [127:0] w_core;
  logic [127:0] w_part_b;

  // A direction that is built alone makes the selection a constant.
  assign w_dec = (PARA_AES_DIR_MODE == 32'd1) ? 1'b0 :
                 ((PARA_AES_DIR_MODE == 32'd2) ? 1'b1 : i_decipher);

  // Shift AES rows left by their row number in the forward cipher.
  function automatic logic [127:0] f_shift_rows(input logic [127:0] i_value);
    f_shift_rows = {
      i_value[127:120], i_value[87:80], i_value[47:40], i_value[7:0],
      i_value[95:88], i_value[55:48], i_value[15:8], i_value[103:96],
      i_value[63:56], i_value[23:16], i_value[111:104], i_value[71:64],
      i_value[31:24], i_value[119:112], i_value[79:72], i_value[39:32]
    };
  endfunction

  // Shift AES rows right by their row number in the inverse cipher.
  function automatic logic [127:0] f_inv_shift_rows(input logic [127:0] i_value);
    f_inv_shift_rows = {
      i_value[127:120], i_value[23:16], i_value[47:40], i_value[71:64],
      i_value[95:88], i_value[119:112], i_value[15:8], i_value[39:32],
      i_value[63:56], i_value[87:80], i_value[111:104], i_value[7:0],
      i_value[31:24], i_value[55:48], i_value[79:72], i_value[103:96]
    };
  endfunction

  // Multiply one byte by x in GF(2^8), reducing with the AES polynomial.
  function automatic logic [7:0] f_xtime(input logic [7:0] i_value);
    f_xtime = {i_value[6:0], 1'b0} ^ (i_value[7] ? 8'h1b : 8'h00);
  endfunction

  // Pre-step that turns the forward MixColumns datapath into InvMixColumns.
  function automatic logic [31:0] f_inv_pre_column(input logic [31:0] i_column);
    logic [7:0] w_u;
    logic [7:0] w_v;
    begin
      w_u = f_xtime(f_xtime(i_column[31:24] ^ i_column[15:8]));
      w_v = f_xtime(f_xtime(i_column[23:16] ^ i_column[7:0]));
      f_inv_pre_column = {i_column[31:24] ^ w_u, i_column[23:16] ^ w_v,
                          i_column[15:8] ^ w_u, i_column[7:0] ^ w_v};
    end
  endfunction

  // Forward MixColumns of one column (row 0 in the most significant byte).
  function automatic logic [31:0] f_mix_column(input logic [31:0] i_column);
    logic [7:0] w_a;
    logic [7:0] w_b;
    logic [7:0] w_c;
    logic [7:0] w_d;
    begin
      w_a = i_column[31:24];
      w_b = i_column[23:16];
      w_c = i_column[15:8];
      w_d = i_column[7:0];
      f_mix_column = {
        f_xtime(w_a ^ w_b) ^ w_b ^ w_c ^ w_d,
        f_xtime(w_b ^ w_c) ^ w_c ^ w_d ^ w_a,
        f_xtime(w_c ^ w_d) ^ w_d ^ w_a ^ w_b,
        f_xtime(w_d ^ w_a) ^ w_a ^ w_b ^ w_c
      };
    end
  endfunction

  // Part A: byte substitution and row permutation.
  if (PARA_AES_ROUND_PART != 32'd2) begin : gen_part_a
    // The row permutation precedes the S-box in the inverse cipher and follows it in the forward
    // one; the S-boxes see the permuted state in the inverse cipher.
    assign w_sub_in = w_dec ? f_inv_shift_rows(i_state) : i_state;

    for (genvar gen_idx = 0; gen_idx < LPARA_AES_BYTE_COUNT; gen_idx++) begin : gen_sbox
      m_aes128_256_sbox #(
        .PARA_AES_SBOX_IMPL  (PARA_AES_SBOX_IMPL),
        .PARA_AES_SBOX_DIR   (PARA_AES_DIR_MODE),
        .PARA_AES_SBOX_STAGE (LPARA_AES_CUT_INV)
      ) u_aes128_256_sbox (
        .i_x   (w_sub_in[gen_idx * LPARA_AES_BYTE_W +: LPARA_AES_BYTE_W]),
        .i_dec (w_dec),
        .o_y   (w_sub_out[gen_idx * LPARA_AES_BYTE_W +: LPARA_AES_BYTE_W])
      );
    end

    if (LPARA_AES_CUT_INV == 32'd1) begin : gen_cut_inv
      // Part A ends at the GF inversion; the output map and the row permutation are in part B.
      assign w_part_a = w_sub_out;
    end else begin : gen_cut_sub
      assign w_part_a = w_dec ? w_sub_out : f_shift_rows(w_sub_out);
    end
  end else begin : gen_no_part_a
    assign w_sub_in  = '0;
    assign w_sub_out = '0;
    assign w_part_a  = i_state;
  end

  // Output map of the S-box and row permutation at the start of part B (cut after the inversion).
  if ((LPARA_AES_CUT_INV == 32'd1) && (PARA_AES_ROUND_PART == 32'd2)) begin : gen_part_b_map
    for (genvar gen_idx = 0; gen_idx < LPARA_AES_BYTE_COUNT; gen_idx++) begin : gen_sbox_out
      m_aes128_256_sbox #(
        .PARA_AES_SBOX_IMPL  (PARA_AES_SBOX_IMPL),
        .PARA_AES_SBOX_DIR   (PARA_AES_DIR_MODE),
        .PARA_AES_SBOX_STAGE (32'd2)
      ) u_aes128_256_sbox (
        .i_x   (w_part_a[gen_idx * LPARA_AES_BYTE_W +: LPARA_AES_BYTE_W]),
        .i_dec (w_dec),
        .o_y   (w_map_out[gen_idx * LPARA_AES_BYTE_W +: LPARA_AES_BYTE_W])
      );
    end
    assign w_part_b_in = w_dec ? w_map_out : f_shift_rows(w_map_out);
  end else begin : gen_part_b_plain
    assign w_map_out   = '0;
    assign w_part_b_in = w_part_a;
  end

  // Part B: MixColumns and AddRoundKey, in the order of the selected direction.
  assign w_key_state = w_part_b_in ^ i_round_key;

  always_comb begin : p_com_part_b
    w_mix_in = '0;
    w_mix_out = '0;
    w_core = '0;
    // The inverse cipher adds the round key first, then mixes.
    w_mix_in = w_dec ? w_key_state : w_part_b_in;
    if (w_dec) begin
      for (int idx = 0; idx < 4; idx++)
        w_mix_in[idx * 32 +: 32] = f_inv_pre_column(w_key_state[idx * 32 +: 32]);
    end
    for (int idx = 0; idx < 4; idx++)
      w_mix_out[idx * 32 +: 32] = f_mix_column(w_mix_in[idx * 32 +: 32]);
    // The final round has no MixColumns.
    if (i_final)
      w_core = w_dec ? w_key_state : w_part_b_in;
    else
      w_core = w_mix_out;
    // The forward cipher adds the round key last.
    w_part_b = w_dec ? w_core : (w_core ^ i_round_key);
  end

  // Select the output of the requested part.
  always_comb begin : p_com_out
    o_state = '0;
    case (PARA_AES_ROUND_PART)
      32'd1:   o_state = w_part_a;
      default: o_state = w_part_b;
    endcase
  end

endmodule
