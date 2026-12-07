/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : Key copy and round keys of the DES engine (spec 5.1, 5.3, 9.1, 10.3, 10.5, DP-102,
 *                DP-103, MEM-007 to MEM-009). It keeps the copy of the key bundle (64 bit for
 *                single
 *                DES, 192 bit when PARA_TDES_EN = 1; the two-key option stores Key3 = Key1) and
 *                gives the round keys of the current round step. PARA_DES_KS_MODE = 0 generates
 *                them
 *                from the 28-bit registers C and D while the rounds run (one rotation select and
 *                PC-2
 *                in front of the round); PARA_DES_KS_MODE = 1 computes the 16 forward round keys of
 *                every distinct key once (state KS, one key per clock), stores them and reads them
 *                one round ahead into registers, in the order of the stage (forward for K1 to K16,
 *                inverse for K16 to K1). The stage table is REF-002 section 3.1: encryption Key1
 *                forward, Key2 inverse, Key3 forward; decryption Key3 inverse, Key2 forward, Key1
 *                inverse. The parity bits are not used. Zeroize clears the copy, the stored keys
 *                and
 *                C and D; the copy stays between messages.
 * Decisions    : DEC-057, DEC-059, DEC-060 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_ks #(
  // Parameter Description: 1 builds the Triple DES key bundle (192 bit) and three stages.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_TDES_EN = 1,
  // Parameter Description: Feistel rounds executed per CORE clock.
  // Parameter values: 1 or 2; default is 1.
  // Parameter unit: round
  parameter logic [31:0] PARA_DES_RND_CLK = 1,
  // Parameter Description: key schedule structure; 0 generate while the rounds run, 1 compute once
  // per key and store.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_KS_MODE = 0,
  localparam logic [31:0] LPARA_KEY_W = 64,
  localparam logic [31:0] LPARA_KEY_NUM = (PARA_TDES_EN == 1) ? 3 : 1,
  localparam logic [31:0] LPARA_BND_W = LPARA_KEY_W * LPARA_KEY_NUM,
  localparam logic [31:0] LPARA_PAD_W = 192,
  localparam logic [31:0] LPARA_CFG_KEY_W = 256,
  localparam logic [31:0] LPARA_RK_W = 48,
  localparam logic [31:0] LPARA_CD_W = 56,
  localparam logic [31:0] LPARA_HALF_W = 28,
  localparam logic [31:0] LPARA_RK_NUM = 16 * LPARA_KEY_NUM,
  localparam logic [31:0] LPARA_RND_W = 4,
  localparam logic [31:0] LPARA_IDX_1 = 1,
  localparam logic [31:0] LPARA_IDX_2 = 2
) (
  // Clock and reset (CORE domain)
  input  wire                        i_clk_core,
  input  wire                        i_rst_n_core,

  // Clear request and configuration capture
  input  wire                        i_zero,
  input  wire                        i_cfg_ld,
  input  wire  [LPARA_CFG_KEY_W-1:0] i_cfg_key,
  input  wire                        i_cfg_tdes,
  input  wire                        i_cfg_ko,
  input  wire                        i_cfg_dec,
  output logic                       o_cfg_chg,
  output logic                       o_cfg_hit,

  // Round control of the engine
  input  wire  [1:0]                 i_stage,
  input  wire  [LPARA_RND_W-1:0]     i_rnd,
  input  wire                        i_ld_blk,
  input  wire                        i_step,
  input  wire                        i_stg_last,
  input  wire  [1:0]                 i_nxt_stage,
  input  wire  [LPARA_RND_W-1:0]     i_nxt_rnd,

  // Precomputation (PARA_DES_KS_MODE = 1)
  input  wire                        i_ks_run,
  input  wire  [5:0]                 i_ks_cnt,
  input  wire                        i_ks_fin,

  // Outputs
  output logic [LPARA_RK_W-1:0]      o_rk0,
  output logic [LPARA_RK_W-1:0]      o_rk1,
  output logic [LPARA_KEY_W-1:0]     o_key_sel,
  output logic [1:0]                 o_key_idx,
  output logic [LPARA_BND_W-1:0]     o_bundle
);

  // Internal signal declarations
  logic [LPARA_BND_W-1:0]  reg_key;
  logic                    reg_tdes;
  logic                    reg_ko;
  logic                    reg_dec;
  logic [LPARA_CD_W-1:0]   reg_cd;
  logic [LPARA_BND_W-1:0]  w_used;
  logic [LPARA_PAD_W-1:0]  w_bnd_pad;
  logic [LPARA_KEY_W-1:0]  w_key1;
  logic [LPARA_KEY_W-1:0]  w_key2;
  logic [LPARA_KEY_W-1:0]  w_key3;
  logic                    w_tdes_eff;
  logic                    w_ko_eff;
  logic [2:0]              w_stg_cur;
  logic [LPARA_CD_W-1:0]   w_cd_ld;
  logic [LPARA_KEY_W-1:0]  w_key_ld;

  // ------------------------------------------------------------------- functions

  // Stage table: {inverse, key index} of a stage (REF-002 3.1); single DES has one stage.
  function automatic logic [2:0] f_stage(input logic i_tdes, input logic i_dec, input logic [1:0] i_stg);
    logic [1:0] w_kidx;
    logic       w_inv;
    begin
      w_kidx = 2'd0;
      w_inv  = i_dec;
      if (i_tdes) begin
        case (i_stg)
          2'd0: begin
            w_kidx = i_dec ? LPARA_IDX_2[1:0] : 2'd0;
            w_inv  = i_dec;
          end
          2'd1: begin
            w_kidx = LPARA_IDX_1[1:0];
            w_inv  = ~i_dec;
          end
          default: begin
            w_kidx = i_dec ? 2'd0 : LPARA_IDX_2[1:0];
            w_inv  = i_dec;
          end
        endcase
      end
      f_stage = {w_inv, w_kidx};
    end
  endfunction

  // Rotation amount of round j of the key schedule: forward rotates left by 1 at j = 0, 1, 8, 15
  // and
  // by 2 elsewhere; the inverse order rotates right by 0 at j = 0, by 1 at j = 1, 8, 15, else by 2.
  function automatic logic [1:0] f_amt(input logic i_inv, input logic [LPARA_RND_W-1:0] i_j);
    begin
      case (i_j)
        4'h0:               f_amt = i_inv ? 2'd0 : LPARA_IDX_1[1:0];
        4'h1, 4'h8, 4'hF:   f_amt = LPARA_IDX_1[1:0];
        default:            f_amt = LPARA_IDX_2[1:0];
      endcase
    end
  endfunction

  // Rotation of both 28-bit halves, left (forward order) or right (inverse order).
  function automatic logic [LPARA_CD_W-1:0] f_rot(input logic [LPARA_CD_W-1:0] i_cd, input logic i_inv,
                                                  input logic [1:0] i_amt);
    logic [LPARA_HALF_W-1:0] w_c;
    logic [LPARA_HALF_W-1:0] w_d;
    begin
      w_c = i_cd[LPARA_CD_W-1 -: LPARA_HALF_W];
      w_d = i_cd[LPARA_HALF_W-1:0];
      case ({i_inv, i_amt})
        3'b001:  f_rot = {w_c[26:0], w_c[27], w_d[26:0], w_d[27]};
        3'b010:  f_rot = {w_c[25:0], w_c[27:26], w_d[25:0], w_d[27:26]};
        3'b101:  f_rot = {w_c[0], w_c[27:1], w_d[0], w_d[27:1]};
        3'b110:  f_rot = {w_c[1:0], w_c[27:2], w_d[1:0], w_d[27:2]};
        default: f_rot = i_cd;
      endcase
    end
  endfunction

  // PC-1 (64 bit key to C and D) and PC-2 (C and D to a 48-bit round key), FIPS 46-3.
  function automatic logic [LPARA_CD_W-1:0] f_pc1(input logic [LPARA_KEY_W-1:0] i_k);
    begin
      f_pc1 = {i_k[7], i_k[15], i_k[23], i_k[31], i_k[39], i_k[47], i_k[55], i_k[63], i_k[6],
               i_k[14], i_k[22], i_k[30], i_k[38], i_k[46], i_k[54], i_k[62], i_k[5], i_k[13],
               i_k[21], i_k[29], i_k[37], i_k[45], i_k[53], i_k[61], i_k[4], i_k[12], i_k[20],
               i_k[28], i_k[1], i_k[9], i_k[17], i_k[25], i_k[33], i_k[41], i_k[49], i_k[57],
               i_k[2], i_k[10], i_k[18], i_k[26], i_k[34], i_k[42], i_k[50], i_k[58], i_k[3],
               i_k[11], i_k[19], i_k[27], i_k[35], i_k[43], i_k[51], i_k[59], i_k[36],
               i_k[44], i_k[52], i_k[60]};
    end
  endfunction

  function automatic logic [LPARA_RK_W-1:0] f_pc2(input logic [LPARA_CD_W-1:0] i_cd);
    begin
      f_pc2 = {i_cd[42], i_cd[39], i_cd[45], i_cd[32], i_cd[55], i_cd[51], i_cd[53], i_cd[28],
               i_cd[41], i_cd[50], i_cd[35], i_cd[46], i_cd[33], i_cd[37], i_cd[44], i_cd[52],
               i_cd[30], i_cd[48], i_cd[40], i_cd[49], i_cd[29], i_cd[36], i_cd[43], i_cd[54],
               i_cd[15], i_cd[4], i_cd[25], i_cd[19], i_cd[9], i_cd[1], i_cd[26], i_cd[16],
               i_cd[5], i_cd[11], i_cd[23], i_cd[8], i_cd[12], i_cd[7], i_cd[17], i_cd[0],
               i_cd[22], i_cd[3], i_cd[10], i_cd[14], i_cd[6], i_cd[20], i_cd[27], i_cd[24]};
    end
  endfunction

  // Key of slot idx of the bundle (slot 0 is Key1 at the top).
  function automatic logic [LPARA_KEY_W-1:0] f_slot(input logic [LPARA_PAD_W-1:0] i_bnd,
                                                    input logic [1:0] i_idx);
    begin
      case (i_idx)
        2'd1:    f_slot = i_bnd[LPARA_KEY_W +: LPARA_KEY_W];
        2'd2:    f_slot = i_bnd[LPARA_KEY_W-1:0];
        default: f_slot = i_bnd[LPARA_PAD_W-1 -: LPARA_KEY_W];
      endcase
    end
  endfunction

  // ------------------------------------------------------------------- key copy

  assign w_tdes_eff = i_cfg_tdes & (PARA_TDES_EN == 1);
  assign w_ko_eff   = i_cfg_ko & w_tdes_eff;
  assign w_key1     = i_cfg_key[LPARA_CFG_KEY_W-1 -: LPARA_KEY_W];
  assign w_key2     = i_cfg_key[LPARA_CFG_KEY_W-LPARA_KEY_W-1 -: LPARA_KEY_W];
  assign w_key3     = w_ko_eff ? w_key1 : i_cfg_key[LPARA_CFG_KEY_W-2*LPARA_KEY_W-1 -: LPARA_KEY_W];

  if (PARA_TDES_EN == 1) begin : gen_bnd_tdes
    assign w_used = w_tdes_eff ? {w_key1, w_key2, w_key3} : {w_key1, 128'd0};
  end else begin : gen_bnd_des
    assign w_used = w_key1;
  end

  assign w_bnd_pad = (LPARA_KEY_NUM == 3) ? LPARA_PAD_W'(reg_key) : (LPARA_PAD_W'(reg_key) << (LPARA_PAD_W - LPARA_KEY_W));
  assign o_cfg_chg = (w_used != reg_key);
  assign o_bundle  = reg_key;
  assign w_stg_cur = f_stage(reg_tdes, reg_dec, i_stage);
  assign o_key_idx = w_stg_cur[1:0];
  assign o_key_sel = f_slot(w_bnd_pad, w_stg_cur[1:0]);

  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_key
    if (!i_rst_n_core) begin
      reg_key  <= '0;
      reg_tdes <= 1'b0;
      reg_ko   <= 1'b0;
      reg_dec  <= 1'b0;
    end else begin
      casez ({i_zero, i_cfg_ld})
        2'b1?: begin
          reg_key  <= '0;
          reg_tdes <= 1'b0;
          reg_ko   <= 1'b0;
          reg_dec  <= 1'b0;
        end
        2'b01: begin
          reg_key  <= w_used;
          reg_tdes <= w_tdes_eff;
          reg_ko   <= w_ko_eff;
          reg_dec  <= i_cfg_dec;
        end
        default: begin
          reg_key  <= reg_key;
          reg_tdes <= reg_tdes;
          reg_ko   <= reg_ko;
          reg_dec  <= reg_dec;
        end
      endcase
    end
  end

  // ------------------------------------------------------------------- round keys

  if (PARA_DES_KS_MODE == 0) begin : gen_ks_gen
    // Generated while the rounds run: C and D rotate in step with the rounds; the round key of this
    // step is PC-2 of the rotated registers (one clock, no storage).
    logic [2:0]            w_stg_nxt;
    logic                  w_inv;
    logic [LPARA_CD_W-1:0] w_cd1;
    logic [LPARA_CD_W-1:0] w_cd2;
    logic [LPARA_CD_W-1:0] w_cd_step;

    assign w_stg_nxt = f_stage(reg_tdes, reg_dec, i_nxt_stage);
    assign w_key_ld  = f_slot(w_bnd_pad, w_stg_nxt[1:0]);
    assign w_cd_ld   = f_pc1(w_key_ld);
    assign w_inv     = w_stg_cur[2];
    assign w_cd1     = f_rot(reg_cd, w_inv, f_amt(w_inv, i_rnd));
    assign w_cd2     = (PARA_DES_RND_CLK == 2) ? f_rot(w_cd1, w_inv, f_amt(w_inv, i_rnd + 4'd1)) : w_cd1;
    assign w_cd_step = (PARA_DES_RND_CLK == 2) ? w_cd2 : w_cd1;
    assign o_rk0     = f_pc2(w_cd1);
    assign o_rk1     = (PARA_DES_RND_CLK == 2) ? f_pc2(w_cd2) : '0;
    assign o_cfg_hit = 1'b1;

    always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cd
      if (!i_rst_n_core) begin
        reg_cd <= '0;
      end else begin
        casez ({i_zero, i_ld_blk, i_step, i_stg_last})
          4'b1???: reg_cd <= '0;
          4'b01??: reg_cd <= w_cd_ld;
          4'b0011: reg_cd <= w_cd_ld;
          4'b0010: reg_cd <= w_cd_step;
          default: reg_cd <= reg_cd;
        endcase
      end
    end
  end else begin : gen_ks_store
    // Computed once per key bundle: one forward round key per clock into the store, read one round
    // ahead into the registers that feed the rounds.
    logic [LPARA_RK_W-1:0] reg_rk [LPARA_RK_NUM];
    logic                  reg_rk_vld;
    logic [LPARA_RK_W-1:0] reg_pf0;
    logic [LPARA_RK_W-1:0] reg_pf1;
    logic [1:0]            w_ks_kk;
    logic [LPARA_RND_W-1:0] w_ks_r;
    logic [LPARA_CD_W-1:0] w_ks_src;
    logic [LPARA_CD_W-1:0] w_ks_rot;
    logic [2:0]            w_stg_nxt;
    logic [1:0]            w_slot;
    logic [LPARA_RND_W-1:0] w_r0;
    logic [LPARA_RND_W-1:0] w_r1;
    logic [5:0]            w_adr0;
    logic [5:0]            w_adr1;

    assign w_ks_kk  = i_ks_cnt[5:4];
    assign w_ks_r   = i_ks_cnt[3:0];
    assign w_key_ld = f_slot(w_bnd_pad, w_ks_kk);
    assign w_ks_src = (w_ks_r == 4'h0) ? f_pc1(w_key_ld) : reg_cd;
    assign w_ks_rot = f_rot(w_ks_src, 1'b0, f_amt(1'b0, w_ks_r));
    assign w_cd_ld  = w_ks_rot;

    // Read addresses of the next step; two-key slot 2 is stored in slot 0.
    assign w_stg_nxt = f_stage(reg_tdes, reg_dec, i_nxt_stage);
    assign w_slot    = (reg_ko && (w_stg_nxt[1:0] == LPARA_IDX_2[1:0])) ? 2'd0 : w_stg_nxt[1:0];
    assign w_r0      = w_stg_nxt[2] ? ~i_nxt_rnd : i_nxt_rnd;
    assign w_r1      = w_stg_nxt[2] ? ~(i_nxt_rnd + 4'd1) : (i_nxt_rnd + 4'd1);
    assign w_adr0    = {w_slot, w_r0};
    assign w_adr1    = {w_slot, w_r1};

    assign o_rk0     = reg_pf0;
    assign o_rk1     = (PARA_DES_RND_CLK == 2) ? reg_pf1 : '0;
    assign o_cfg_hit = reg_rk_vld & ~o_cfg_chg & (w_tdes_eff == reg_tdes) & (w_ko_eff == reg_ko);

    always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cd
      if (!i_rst_n_core) begin
        reg_cd <= '0;
      end else begin
        casez ({i_zero, i_ks_run})
          2'b1?:   reg_cd <= '0;
          2'b01:   reg_cd <= w_ks_rot;
          default: reg_cd <= reg_cd;
        endcase
      end
    end

    always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_store
      if (!i_rst_n_core) begin
        for (int idx = 0; idx < LPARA_RK_NUM; idx++)
          reg_rk[idx] <= '0;
      end else begin
        for (int idx = 0; idx < LPARA_RK_NUM; idx++) begin
          if (i_zero)
            reg_rk[idx] <= '0;
          else if (i_ks_run && (LPARA_RK_NUM > 16 ? (i_ks_cnt == 6'(idx)) : (i_ks_cnt[3:0] == 4'(idx))))
            reg_rk[idx] <= f_pc2(w_ks_rot);
        end
      end
    end

    always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_vld
      if (!i_rst_n_core) begin
        reg_rk_vld <= 1'b0;
      end else begin
        casez ({i_zero, i_cfg_ld, i_ks_fin})
          3'b1??:  reg_rk_vld <= 1'b0;
          3'b01?:  reg_rk_vld <= o_cfg_hit;
          3'b001:  reg_rk_vld <= 1'b1;
          default: reg_rk_vld <= reg_rk_vld;
        endcase
      end
    end

    always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_pf
      if (!i_rst_n_core) begin
        reg_pf0 <= '0;
        reg_pf1 <= '0;
      end else if (i_zero) begin
        reg_pf0 <= '0;
        reg_pf1 <= '0;
      end else if (i_ld_blk || i_step) begin
        reg_pf0 <= reg_rk[(LPARA_RK_NUM > 16) ? w_adr0 : {2'b00, w_adr0[3:0]}];
        reg_pf1 <= reg_rk[(LPARA_RK_NUM > 16) ? w_adr1 : {2'b00, w_adr1[3:0]}];
      end
    end
  end

endmodule
