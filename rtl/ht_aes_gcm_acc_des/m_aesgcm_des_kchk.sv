/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : Key checks of the DES engine (spec 5.3, 10.2 OP-103, 13.2 DP-105 to DP-109,
 *                REQ-SEC-101 to REQ-SEC-103, REQ-SEC-105). They only set flags and never block a
 *                message. Weak-key test: during the first block the key of the current stage is
 *                compared, on its 56 non-parity bits, with the 64 weak, semi-weak and possibly weak
 *                keys of REF-002 section 3.3.2 (one key per clock, so all keys of the bundle are
 *                tested during the first block); the flag of the key index is set on a hit.
 *                Degenerate
 *                test: two equal keys of a Triple DES bundle (Key1 = Key2, Key2 = Key3 or Key1 =
 *                      Key3
 *                for three keys; Key1 = Key2 for two keys). Usage limit: the 64-bit blocks of
 *                messages
 *                that apply protection with Triple DES (decipher = 0) are counted; klim is set when
 *                the count of a three-key bundle reaches 2^20, or at the first counted block of a
 *                two-key bundle; the count is cleared by key_new, a side-load capture, a change of
 *                the
 *                key bundle and zeroize. Flags 3:0 are final one clock after the first block, when
 *                o_early_vld pulses; flag 4 is the limit state of a counted message and is read at
 *                the end of the message. The weak-key constants are generated from REF-002 by a
 *                checked script.
 * Decisions    : DEC-057, DEC-071 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_kchk #(
  // Parameter Description: 1 builds the Triple DES key bundle (192 bit) and the degenerate test.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_TDES_EN = 1,
  localparam logic [31:0] LPARA_KEY_W = 64,
  localparam logic [31:0] LPARA_KEY56_W = 56,
  localparam logic [31:0] LPARA_KEY_NUM = (PARA_TDES_EN == 1) ? 3 : 1,
  localparam logic [31:0] LPARA_BND_W = LPARA_KEY_W * LPARA_KEY_NUM,
  localparam logic [31:0] LPARA_WEAK_NUM = 64,
  localparam logic [31:0] LPARA_CNT_W = 21,
  localparam logic [31:0] LPARA_LIM_BIT = 20
) (
  // Clock and reset (CORE domain)
  input  wire                    i_clk_core,
  input  wire                    i_rst_n_core,

  // Message start and clear
  input  wire                    i_zero,
  input  wire                    i_cfg_ld,
  input  wire                    i_cfg_tdes,
  input  wire                    i_cfg_ko,
  input  wire                    i_cfg_dec,
  input  wire                    i_cfg_key_new,
  input  wire                    i_cfg_chg,

  // Key under test and block events
  input  wire                    i_chk_en,
  input  wire  [LPARA_KEY_W-1:0] i_key_sel,
  input  wire  [1:0]             i_key_idx,
  input  wire  [LPARA_BND_W-1:0] i_bundle,
  input  wire                    i_blk_fin,
  input  wire                    i_first_blk,

  // Flags in the order of o_des_flags: klim, kdeg, wk_k3, wk_k2, wk_k1 (bit 4 down to bit 0)
  output logic [4:0]             o_flags,
  output logic                   o_early_vld
);

  // Internal signal declarations
  logic [LPARA_KEY56_W-1:0]  w_key56;
  logic [LPARA_WEAK_NUM-1:0] w_wk_hit;
  logic                      w_wk_any;
  logic [2:0]                reg_wk;
  logic                      reg_kdeg;
  logic                      reg_tdes;
  logic                      reg_ko;
  logic                      reg_cnt_en;
  logic [LPARA_CNT_W-1:0]    reg_cnt;
  logic                      reg_early;
  logic                      w_kdeg;
  logic                      w_lim;
  logic                      w_clr_cnt;

  // Key bits without the parity bit (the least significant bit of every byte).
  assign w_key56 = {i_key_sel[63:57], i_key_sel[55:49], i_key_sel[47:41], i_key_sel[39:33],
                    i_key_sel[31:25], i_key_sel[23:17], i_key_sel[15:9], i_key_sel[7:1]};

  // Weak, semi-weak and possibly weak keys (REF-002 3.3.2), parity bits removed.
  assign w_wk_hit[0] = (w_key56 == 56'h00000000000000);
  assign w_wk_hit[1] = (w_key56 == 56'h000078F0000387);
  assign w_wk_hit[2] = (w_key56 == 56'h00038700003C78);
  assign w_wk_hit[3] = (w_key56 == 56'h0003FFF0003FFF);
  assign w_wk_hit[4] = (w_key56 == 56'h003C00F001C007);
  assign w_wk_hit[5] = (w_key56 == 56'h003C780001C380);
  assign w_wk_hit[6] = (w_key56 == 56'h003F87F001FC7F);
  assign w_wk_hit[7] = (w_key56 == 56'h003FFF0001FFF8);
  assign w_wk_hit[8] = (w_key56 == 56'h01C007001E0078);
  assign w_wk_hit[9] = (w_key56 == 56'h01C07FF01E03FF);
  assign w_wk_hit[10] = (w_key56 == 56'h01C380001E3C00);
  assign w_wk_hit[11] = (w_key56 == 56'h01C3F8F01E3F87);
  assign w_wk_hit[12] = (w_key56 == 56'h01FC07F01FC07F);
  assign w_wk_hit[13] = (w_key56 == 56'h01FC7F001FC3F8);
  assign w_wk_hit[14] = (w_key56 == 56'h01FF80F01FFC07);
  assign w_wk_hit[15] = (w_key56 == 56'h01FFF8001FFF80);
  assign w_wk_hit[16] = (w_key56 == 56'h1E0000F0E00007);
  assign w_wk_hit[17] = (w_key56 == 56'h1E007800E00380);
  assign w_wk_hit[18] = (w_key56 == 56'h1E0387F0E03C7F);
  assign w_wk_hit[19] = (w_key56 == 56'h1E03FF00E03FF8);
  assign w_wk_hit[20] = (w_key56 == 56'h1E3C0000E1C000);
  assign w_wk_hit[21] = (w_key56 == 56'h1E3C78F0E1C387);
  assign w_wk_hit[22] = (w_key56 == 56'h1E3F8700E1FC78);
  assign w_wk_hit[23] = (w_key56 == 56'h1E3FFFF0E1FFFF);
  assign w_wk_hit[24] = (w_key56 == 56'h1FC007F0FE007F);
  assign w_wk_hit[25] = (w_key56 == 56'h1FC07F00FE03F8);
  assign w_wk_hit[26] = (w_key56 == 56'h1FC380F0FE3C07);
  assign w_wk_hit[27] = (w_key56 == 56'h1FC3F800FE3F80);
  assign w_wk_hit[28] = (w_key56 == 56'h1FFC0700FFC078);
  assign w_wk_hit[29] = (w_key56 == 56'h1FFC7FF0FFC3FF);
  assign w_wk_hit[30] = (w_key56 == 56'h1FFF8000FFFC00);
  assign w_wk_hit[31] = (w_key56 == 56'h1FFFF8F0FFFF87);
  assign w_wk_hit[32] = (w_key56 == 56'hE000070F000078);
  assign w_wk_hit[33] = (w_key56 == 56'hE0007FFF0003FF);
  assign w_wk_hit[34] = (w_key56 == 56'hE003800F003C00);
  assign w_wk_hit[35] = (w_key56 == 56'hE003F8FF003F87);
  assign w_wk_hit[36] = (w_key56 == 56'hE03C07FF01C07F);
  assign w_wk_hit[37] = (w_key56 == 56'hE03C7F0F01C3F8);
  assign w_wk_hit[38] = (w_key56 == 56'hE03F80FF01FC07);
  assign w_wk_hit[39] = (w_key56 == 56'hE03FF80F01FF80);
  assign w_wk_hit[40] = (w_key56 == 56'hE1C0000F1E0000);
  assign w_wk_hit[41] = (w_key56 == 56'hE1C078FF1E0387);
  assign w_wk_hit[42] = (w_key56 == 56'hE1C3870F1E3C78);
  assign w_wk_hit[43] = (w_key56 == 56'hE1C3FFFF1E3FFF);
  assign w_wk_hit[44] = (w_key56 == 56'hE1FC00FF1FC007);
  assign w_wk_hit[45] = (w_key56 == 56'hE1FC780F1FC380);
  assign w_wk_hit[46] = (w_key56 == 56'hE1FF87FF1FFC7F);
  assign w_wk_hit[47] = (w_key56 == 56'hE1FFFF0F1FFFF8);
  assign w_wk_hit[48] = (w_key56 == 56'hFE0007FFE0007F);
  assign w_wk_hit[49] = (w_key56 == 56'hFE007F0FE003F8);
  assign w_wk_hit[50] = (w_key56 == 56'hFE0380FFE03C07);
  assign w_wk_hit[51] = (w_key56 == 56'hFE03F80FE03F80);
  assign w_wk_hit[52] = (w_key56 == 56'hFE3C070FE1C078);
  assign w_wk_hit[53] = (w_key56 == 56'hFE3C7FFFE1C3FF);
  assign w_wk_hit[54] = (w_key56 == 56'hFE3F800FE1FC00);
  assign w_wk_hit[55] = (w_key56 == 56'hFE3FF8FFE1FF87);
  assign w_wk_hit[56] = (w_key56 == 56'hFFC000FFFE0007);
  assign w_wk_hit[57] = (w_key56 == 56'hFFC0780FFE0380);
  assign w_wk_hit[58] = (w_key56 == 56'hFFC387FFFE3C7F);
  assign w_wk_hit[59] = (w_key56 == 56'hFFC3FF0FFE3FF8);
  assign w_wk_hit[60] = (w_key56 == 56'hFFFC000FFFC000);
  assign w_wk_hit[61] = (w_key56 == 56'hFFFC78FFFFC387);
  assign w_wk_hit[62] = (w_key56 == 56'hFFFF870FFFFC78);
  assign w_wk_hit[63] = (w_key56 == 56'hFFFFFFFFFFFFFF);

  assign w_wk_any = |w_wk_hit;

  // Degenerate bundle: equal keys on the 56 non-parity bits.
  if (PARA_TDES_EN == 1) begin : gen_kdeg
    logic [LPARA_KEY56_W-1:0] w_k1;
    logic [LPARA_KEY56_W-1:0] w_k2;
    logic [LPARA_KEY56_W-1:0] w_k3;
    logic                     w_eq12;
    logic                     w_eq23;
    logic                     w_eq13;

    assign w_k1 = {i_bundle[191:185], i_bundle[183:177], i_bundle[175:169], i_bundle[167:161],
                   i_bundle[159:153], i_bundle[151:145], i_bundle[143:137], i_bundle[135:129]};
    assign w_k2 = {i_bundle[127:121], i_bundle[119:113], i_bundle[111:105], i_bundle[103:97],
                   i_bundle[95:89], i_bundle[87:81], i_bundle[79:73], i_bundle[71:65]};
    assign w_k3 = {i_bundle[63:57], i_bundle[55:49], i_bundle[47:41], i_bundle[39:33],
                   i_bundle[31:25], i_bundle[23:17], i_bundle[15:9], i_bundle[7:1]};
    assign w_eq12 = (w_k1 == w_k2);
    assign w_eq23 = (w_k2 == w_k3);
    assign w_eq13 = (w_k1 == w_k3);
    assign w_kdeg = reg_tdes & (reg_ko ? w_eq12 : (w_eq12 | w_eq23 | w_eq13));
  end else begin : gen_no_kdeg
    assign w_kdeg = 1'b0;
  end

  // Limit state of the current bundle: three keys at 2^20 blocks, two keys at the first block.
  assign w_lim     = reg_ko ? (|reg_cnt) : reg_cnt[LPARA_LIM_BIT];
  assign w_clr_cnt = i_cfg_ld & (i_cfg_key_new | i_cfg_chg);

  assign o_flags     = {(reg_cnt_en & w_lim), reg_kdeg, reg_wk};
  assign o_early_vld = reg_early;

  // Message configuration and the weak, degenerate flags: cleared at the start of a message and set
  // while the first block runs.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_flags
    if (!i_rst_n_core) begin
      reg_wk     <= '0;
      reg_kdeg   <= 1'b0;
      reg_tdes   <= 1'b0;
      reg_ko     <= 1'b0;
      reg_cnt_en <= 1'b0;
    end else begin
      casez ({i_zero, i_cfg_ld})
        2'b1?: begin
          reg_wk     <= '0;
          reg_kdeg   <= 1'b0;
          reg_tdes   <= 1'b0;
          reg_ko     <= 1'b0;
          reg_cnt_en <= 1'b0;
        end
        2'b01: begin
          reg_wk     <= '0;
          reg_kdeg   <= 1'b0;
          reg_tdes   <= i_cfg_tdes;
          reg_ko     <= i_cfg_ko & i_cfg_tdes;
          reg_cnt_en <= i_cfg_tdes & ~i_cfg_dec;
        end
        default: begin
          if (i_chk_en) begin
            if (w_wk_any)
              reg_wk <= reg_wk | (3'b001 << i_key_idx);
            if (w_kdeg)
              reg_kdeg <= 1'b1;
          end
        end
      endcase
    end
  end

  // Block count of the usage limit; it saturates at 2^20 and is kept across messages.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cnt
    if (!i_rst_n_core) begin
      reg_cnt <= '0;
    end else begin
      casez ({i_zero, w_clr_cnt, (i_blk_fin & reg_cnt_en & ~reg_cnt[LPARA_LIM_BIT])})
        3'b1??:  reg_cnt <= '0;
        3'b01?:  reg_cnt <= '0;
        3'b001:  reg_cnt <= reg_cnt + LPARA_CNT_W'(1);
        default: reg_cnt <= reg_cnt;
      endcase
    end
  end

  // Early pulse, one clock after the end of the first block of a message.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_early
    if (!i_rst_n_core)
      reg_early <= 1'b0;
    else
      reg_early <= i_blk_fin & i_first_blk;
  end

endmodule
