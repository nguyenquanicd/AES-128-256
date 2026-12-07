/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : Mode datapath of the DES engine (spec 5.1, 5.3, 9.1, 9.3, 10.4, DP-107, DP-108,
 *                MEM-010, MEM-011): the input entry buffer and the output entry buffer (N x 128
 *                bit,
 *                two 64-bit blocks per lane, the earlier block in bits [127:64]), the selection of
 *                the block under work, and the ECB, CBC and CTR processing around the round
 *                datapath.
 *                LOAD: ECB passes the block, CBC encryption adds the chain (C(j-1), the IV at the
 *                start), CBC decryption keeps the ciphertext block, CTR takes the counter block.
 *                FIN: ECB writes the result, CBC encryption writes it and makes it the chain, CBC
 *                decryption writes result xor chain and the ciphertext becomes the chain, CTR
 *                writes
 *                result xor data block and adds 1 to counter bits [31:0] (bounded 32-bit
 *                incrementer
 *                with a carry flag; a carry before a block that exists is the counter-exhaustion
 *                error o_ctr_wrap, REQ-FUNC-109). The last lane of the last entry may carry only
 *                its
 *                upper block (half flag, REQ-FUNC-111); the lower block is never loaded and stays
 *                0.
 *                A result entry leaves in the layout of the input; the buffers, the chain and the
 *                counter are cleared when the result is taken, at the end of a message and at
 *                zeroize.
 * Decisions    : DEC-055, DEC-058 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_mode #(
  // Parameter Description: number of 128-bit lanes of an entry (two 64-bit blocks per lane).
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: lane
  parameter logic [31:0] PARA_AES_LANE_NUM = 1,
  localparam logic [31:0] LPARA_BLK_W = 64,
  localparam logic [31:0] LPARA_LANE_W = 128,
  localparam logic [31:0] LPARA_DATA_W = LPARA_LANE_W * PARA_AES_LANE_NUM,
  localparam logic [31:0] LPARA_BLK_NUM = 2 * PARA_AES_LANE_NUM,
  localparam logic [31:0] LPARA_IDX_W = 3,
  localparam logic [31:0] LPARA_CTR_W = 32,
  localparam logic [31:0] LPARA_MODE_CBC = 1,
  localparam logic [31:0] LPARA_MODE_CTR = 4
) (
  // Clock and reset (CORE domain)
  input  wire                          i_clk_core,
  input  wire                          i_rst_n_core,

  // Clear requests: zeroize, end of message, result taken
  input  wire                          i_zero,
  input  wire                          i_clr,
  input  wire                          i_out_clr,

  // Message configuration
  input  wire                          i_cfg_ld,
  input  wire  [2:0]                   i_cfg_mode,
  input  wire                          i_cfg_dec,
  input  wire  [LPARA_BLK_W-1:0]       i_cfg_iv,

  // Input entry
  input  wire                          i_ent_ld,
  input  wire  [LPARA_DATA_W-1:0]      i_ent_data,
  input  wire  [PARA_AES_LANE_NUM-1:0] i_ent_lane,
  input  wire                          i_ent_last,
  input  wire                          i_ent_half,
  output logic [LPARA_IDX_W-1:0]       o_in_last_idx,
  output logic [LPARA_IDX_W-1:0]       o_cur_last_idx,

  // Block steps
  input  wire  [LPARA_IDX_W-1:0]       i_blk_idx,
  input  wire                          i_ld_blk,
  input  wire                          i_fin_blk,
  input  wire  [LPARA_BLK_W-1:0]       i_res,
  output logic [LPARA_BLK_W-1:0]       o_cin,
  output logic                         o_ctr_wrap,

  // Output entry
  output logic [LPARA_DATA_W-1:0]      o_out_data,
  output logic [PARA_AES_LANE_NUM-1:0] o_out_lane,
  output logic                         o_out_last
);

  // Internal signal declarations
  logic [LPARA_DATA_W-1:0]      reg_in_data;
  logic [PARA_AES_LANE_NUM-1:0] reg_in_lane;
  logic [LPARA_IDX_W-1:0]       reg_in_last_idx;
  logic                         reg_in_last;
  logic [LPARA_DATA_W-1:0]      reg_out_data;
  logic [PARA_AES_LANE_NUM-1:0] reg_out_lane;
  logic [LPARA_IDX_W-1:0]       reg_cur_last_idx;
  logic                         reg_out_last;
  logic                         reg_cbc;
  logic                         reg_ctr_m;
  logic                         reg_dec;
  logic [LPARA_BLK_W-1:0]       reg_chain;
  logic [LPARA_BLK_W-1:0]       reg_ctr;
  logic                         reg_carry;
  logic [LPARA_BLK_W-1:0]       reg_ct;
  logic [LPARA_BLK_W-1:0]       w_in_blk;
  logic [LPARA_BLK_W-1:0]       w_out_blk;
  logic [LPARA_IDX_W-1:0]       w_lmax;
  logic                         w_half;
  logic [LPARA_CTR_W:0]         w_ctr_inc;
  logic                         w_clr_all;

  assign w_clr_all = i_zero | i_clr;
  assign w_half    = i_ent_last & i_ent_half;

  // Highest valid lane of the prefix mask; the last block is the lower block of that lane, or the
  // upper one when the half flag is set (index 2 x lane + 1 - half).
  always_comb begin : p_com_lmax
    w_lmax = '0;
    for (int lane = 0; lane < PARA_AES_LANE_NUM; lane++) begin
      if (i_ent_lane[lane])
        w_lmax = LPARA_IDX_W'(lane);
    end
  end

  // Block under work: block b is the upper half of lane b/2 when b is even, the lower half
  // otherwise.
  always_comb begin : p_com_in_blk
    w_in_blk = '0;
    for (int blk = 0; blk < LPARA_BLK_NUM; blk++) begin
      if (i_blk_idx == LPARA_IDX_W'(blk))
        w_in_blk = reg_in_data[(LPARA_LANE_W * (blk >> 1)) + (((blk & 1) == 0) ? LPARA_BLK_W : 0) +: LPARA_BLK_W];
    end
  end

  // Cipher input of the block: counter block (CTR), data xor chain (CBC encryption) or the data.
  assign o_cin = reg_ctr_m ? reg_ctr :
                 ((reg_cbc & ~reg_dec) ? (w_in_blk ^ reg_chain) : w_in_blk);

  // A carry flag at the load of a block means the counter would wrap for a block that exists.
  assign o_ctr_wrap = reg_ctr_m & reg_carry;

  // Block written back after the rounds.
  assign w_out_blk = reg_ctr_m ? (i_res ^ reg_ct) :
                     ((reg_cbc & reg_dec) ? (i_res ^ reg_chain) : i_res);

  // 32-bit incrementer of counter bits [31:0] with the carry out.
  assign w_ctr_inc = {1'b0, reg_ctr[LPARA_CTR_W-1:0]} + (LPARA_CTR_W + 1)'(1);

  assign o_in_last_idx  = reg_in_last_idx;
  assign o_cur_last_idx = reg_cur_last_idx;
  assign o_out_data     = reg_out_data;
  assign o_out_lane     = reg_out_lane;
  assign o_out_last     = reg_out_last;

  // Input entry buffer.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_in_buf
    if (!i_rst_n_core) begin
      reg_in_data     <= '0;
      reg_in_lane     <= '0;
      reg_in_last_idx <= '0;
      reg_in_last     <= 1'b0;
    end else begin
      casez ({w_clr_all, i_ent_ld})
        2'b1?: begin
          reg_in_data     <= '0;
          reg_in_lane     <= '0;
          reg_in_last_idx <= '0;
          reg_in_last     <= 1'b0;
        end
        2'b01: begin
          reg_in_data     <= i_ent_data;
          reg_in_lane     <= i_ent_lane;
          reg_in_last_idx <= {w_lmax[1:0], ~w_half};
          reg_in_last     <= i_ent_last;
        end
        default: begin
          reg_in_data     <= reg_in_data;
          reg_in_lane     <= reg_in_lane;
          reg_in_last_idx <= reg_in_last_idx;
          reg_in_last     <= reg_in_last;
        end
      endcase
    end
  end

  // Context of the entry under work, copied at the load of its first block.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cur
    if (!i_rst_n_core) begin
      reg_out_lane     <= '0;
      reg_cur_last_idx <= '0;
      reg_out_last     <= 1'b0;
    end else begin
      casez ({w_clr_all, (i_ld_blk & (i_blk_idx == LPARA_IDX_W'(0)))})
        2'b1?: begin
          reg_out_lane     <= '0;
          reg_cur_last_idx <= '0;
          reg_out_last     <= 1'b0;
        end
        2'b01: begin
          reg_out_lane     <= reg_in_lane;
          reg_cur_last_idx <= reg_in_last_idx;
          reg_out_last     <= reg_in_last;
        end
        default: begin
          reg_out_lane     <= reg_out_lane;
          reg_cur_last_idx <= reg_cur_last_idx;
          reg_out_last     <= reg_out_last;
        end
      endcase
    end
  end

  // Mode, direction, chain, counter and the data block under work.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_mode
    if (!i_rst_n_core) begin
      reg_cbc   <= 1'b0;
      reg_ctr_m <= 1'b0;
      reg_dec   <= 1'b0;
      reg_chain <= '0;
      reg_ctr   <= '0;
      reg_carry <= 1'b0;
      reg_ct    <= '0;
    end else begin
      casez ({w_clr_all, i_cfg_ld, i_ld_blk, i_fin_blk})
        4'b1???: begin
          reg_cbc   <= 1'b0;
          reg_ctr_m <= 1'b0;
          reg_dec   <= 1'b0;
          reg_chain <= '0;
          reg_ctr   <= '0;
          reg_carry <= 1'b0;
          reg_ct    <= '0;
        end
        4'b01??: begin
          reg_cbc   <= (i_cfg_mode == LPARA_MODE_CBC[2:0]);
          reg_ctr_m <= (i_cfg_mode == LPARA_MODE_CTR[2:0]);
          reg_dec   <= i_cfg_dec;
          reg_chain <= i_cfg_iv;
          reg_ctr   <= i_cfg_iv;
          reg_carry <= 1'b0;
          reg_ct    <= '0;
        end
        4'b001?: begin
          reg_ct    <= w_in_blk;
        end
        4'b0001: begin
          if (reg_cbc)
            reg_chain <= reg_dec ? reg_ct : i_res;
          if (reg_ctr_m) begin
            reg_ctr[LPARA_CTR_W-1:0] <= w_ctr_inc[LPARA_CTR_W-1:0];
            reg_carry                <= w_ctr_inc[LPARA_CTR_W];
          end
        end
        default: begin
          reg_cbc   <= reg_cbc;
        end
      endcase
    end
  end

  // Output entry buffer: a block is written at FIN; the buffer is cleared when the result is taken.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_out_buf
    if (!i_rst_n_core) begin
      reg_out_data <= '0;
    end else if (w_clr_all | i_out_clr) begin
      reg_out_data <= '0;
    end else if (i_fin_blk) begin
      for (int blk = 0; blk < LPARA_BLK_NUM; blk++) begin
        if (i_blk_idx == LPARA_IDX_W'(blk))
          reg_out_data[(LPARA_LANE_W * (blk >> 1)) + (((blk & 1) == 0) ? LPARA_BLK_W : 0) +: LPARA_BLK_W] <= w_out_blk;
      end
    end
  end

endmodule
