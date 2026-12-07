/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : Top of the DES engine in the CORE domain (spec 5.1, 6.2.3, 14.2): structural
 *                module
 *                that connects the control FSM m_aesgcm_des_eng (u_des_eng), the mode datapath
 *                m_aesgcm_des_mode (u_des_mode), the round datapath m_aesgcm_des_rnd (u_des_rnd),
 *                the
 *                key unit m_aesgcm_des_ks (u_des_ks) and, when PARA_DES_KCHK_EN = 1, the key checks
 *                m_aesgcm_des_kchk (u_des_kchk). It has the batch interface of the AES core
 *                m_aes128_256_batch_top (REF-008) with the added input i_batch_half_last, the
 *                key-check
 *                flags and the early pulse, so the sequencer drives either engine with the same
 *                handshake.
 * Deviation    : HIE-02 (SHOULD) - the tie-off of the key-check outputs of a build without
 *                PARA_DES_KCHK_EN is assigned in a generate branch of this structural module.
 * Decisions    : DEC-054, DEC-056, DEC-071 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_core #(
  // Parameter Description: number of 128-bit lanes of an entry (two 64-bit blocks per lane).
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: lane
  parameter logic [31:0] PARA_AES_LANE_NUM = 1,
  // Parameter Description: 1 builds Triple DES (three stages, 192-bit key copy).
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
  // Parameter Description: 1 builds the key checks (weak, degenerate, usage limit).
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_KCHK_EN = 1,
  localparam logic [31:0] LPARA_BLK_W = 64,
  localparam logic [31:0] LPARA_DES_BATCH_W = 128 * PARA_AES_LANE_NUM,
  localparam logic [31:0] LPARA_KEY_W = 256,
  localparam logic [31:0] LPARA_KEY_BLK_W = 64,
  localparam logic [31:0] LPARA_BND_W = LPARA_KEY_BLK_W * ((PARA_TDES_EN == 1) ? 3 : 1),
  localparam logic [31:0] LPARA_RK_W = 48
) (
  // Clock and reset (CORE domain)
  input  wire                          i_clk_core,
  input  wire                          i_rst_n_core,

  // Configuration of a message
  input  wire                          i_cfg_valid,
  output logic                         o_cfg_ready,
  input  wire                          i_cfg_cipher,
  input  wire                          i_cfg_tdes_ko,
  input  wire  [LPARA_KEY_W-1:0]       i_cfg_key,
  input  wire  [2:0]                   i_cfg_mode,
  input  wire                          i_cfg_decipher,
  input  wire  [127:0]                 i_cfg_iv,
  input  wire                          i_cfg_key_new,

  // Entry in
  input  wire                          i_batch_valid,
  output logic                         o_batch_ready,
  input  wire  [LPARA_DES_BATCH_W-1:0] i_batch_data,
  input  wire  [PARA_AES_LANE_NUM-1:0] i_batch_lane_valid,
  input  wire                          i_batch_half_last,
  input  wire                          i_batch_last,

  // Entry out
  output logic                         o_batch_valid,
  input  wire                          i_batch_ready,
  output logic [LPARA_DES_BATCH_W-1:0] o_batch_data,
  output logic [PARA_AES_LANE_NUM-1:0] o_batch_lane_valid,
  output logic                         o_batch_last,

  // Error, key-check flags and zeroize
  output logic                         o_err_valid,
  input  wire                          i_err_ready,
  output logic [3:0]                   o_err_code,
  output logic [4:0]                   o_sts_flags,
  output logic                         o_sts_early_vld,
  input  wire                          i_zeroize_req,
  output logic                         o_zeroize_done
);

  // Internal signal declarations
  logic                    w_cfg_ld;
  logic                    w_dec_eff;
  logic                    w_zero;
  logic                    w_clr;
  logic                    w_out_clr;
  logic                    w_ent_ld;
  logic [2:0]              w_blk_idx;
  logic                    w_ld_blk;
  logic                    w_fin_blk;
  logic                    w_step;
  logic                    w_swap;
  logic                    w_stg_last;
  logic [1:0]              w_stage;
  logic [3:0]              w_rnd;
  logic [1:0]              w_nxt_stage;
  logic [3:0]              w_nxt_rnd;
  logic                    w_ks_run;
  logic [5:0]              w_ks_cnt;
  logic                    w_ks_fin;
  logic                    w_chk_en;
  logic                    w_first_blk;
  logic                    w_cfg_hit;
  logic                    w_cfg_chg;
  logic                    w_ctr_wrap;
  logic [2:0]              w_in_last_idx;
  logic [2:0]              w_cur_last_idx;
  logic [LPARA_BLK_W-1:0]  w_cin;
  logic [LPARA_BLK_W-1:0]  w_res;
  logic [LPARA_RK_W-1:0]   w_rk0;
  logic [LPARA_RK_W-1:0]   w_rk1;
  logic [LPARA_KEY_BLK_W-1:0] w_key_sel;
  logic [1:0]              w_key_idx;
  logic [LPARA_BND_W-1:0]  w_bundle;

  // Control FSM and handshake.
  m_aesgcm_des_eng #(
    .PARA_TDES_EN     (PARA_TDES_EN),
    .PARA_DES_RND_CLK (PARA_DES_RND_CLK),
    .PARA_DES_KS_MODE (PARA_DES_KS_MODE)
  ) u_des_eng (
    .i_clk_core     (i_clk_core),
    .i_rst_n_core   (i_rst_n_core),
    .i_cfg_valid    (i_cfg_valid),
    .o_cfg_ready    (o_cfg_ready),
    .i_cfg_cipher   (i_cfg_cipher),
    .i_cfg_tdes_ko  (i_cfg_tdes_ko),
    .i_cfg_mode     (i_cfg_mode),
    .i_cfg_decipher (i_cfg_decipher),
    .i_batch_valid  (i_batch_valid),
    .o_batch_ready  (o_batch_ready),
    .o_batch_valid  (o_batch_valid),
    .i_batch_ready  (i_batch_ready),
    .o_err_valid    (o_err_valid),
    .i_err_ready    (i_err_ready),
    .o_err_code     (o_err_code),
    .i_zeroize_req  (i_zeroize_req),
    .o_zeroize_done (o_zeroize_done),
    .i_cfg_hit      (w_cfg_hit),
    .i_ctr_wrap     (w_ctr_wrap),
    .i_in_last_idx  (w_in_last_idx),
    .i_cur_last_idx (w_cur_last_idx),
    .i_out_last     (o_batch_last),
    .o_cfg_ld       (w_cfg_ld),
    .o_dec_eff      (w_dec_eff),
    .o_zero         (w_zero),
    .o_clr          (w_clr),
    .o_out_clr      (w_out_clr),
    .o_ent_ld       (w_ent_ld),
    .o_blk_idx      (w_blk_idx),
    .o_ld_blk       (w_ld_blk),
    .o_fin_blk      (w_fin_blk),
    .o_step         (w_step),
    .o_swap         (w_swap),
    .o_stg_last     (w_stg_last),
    .o_stage        (w_stage),
    .o_rnd          (w_rnd),
    .o_nxt_stage    (w_nxt_stage),
    .o_nxt_rnd      (w_nxt_rnd),
    .o_ks_run       (w_ks_run),
    .o_ks_cnt       (w_ks_cnt),
    .o_ks_fin       (w_ks_fin),
    .o_chk_en       (w_chk_en),
    .o_first_blk    (w_first_blk)
  );

  // Mode datapath: entry buffers, chain, counter.
  m_aesgcm_des_mode #(
    .PARA_AES_LANE_NUM (PARA_AES_LANE_NUM)
  ) u_des_mode (
    .i_clk_core     (i_clk_core),
    .i_rst_n_core   (i_rst_n_core),
    .i_zero         (w_zero),
    .i_clr          (w_clr),
    .i_out_clr      (w_out_clr),
    .i_cfg_ld       (w_cfg_ld),
    .i_cfg_mode     (i_cfg_mode),
    .i_cfg_dec      (i_cfg_decipher),
    .i_cfg_iv       (i_cfg_iv[127:64]),
    .i_ent_ld       (w_ent_ld),
    .i_ent_data     (i_batch_data),
    .i_ent_lane     (i_batch_lane_valid),
    .i_ent_last     (i_batch_last),
    .i_ent_half     (i_batch_half_last),
    .o_in_last_idx  (w_in_last_idx),
    .o_cur_last_idx (w_cur_last_idx),
    .i_blk_idx      (w_blk_idx),
    .i_ld_blk       (w_ld_blk),
    .i_fin_blk      (w_fin_blk),
    .i_res          (w_res),
    .o_cin          (w_cin),
    .o_ctr_wrap     (w_ctr_wrap),
    .o_out_data     (o_batch_data),
    .o_out_lane     (o_batch_lane_valid),
    .o_out_last     (o_batch_last)
  );

  // Round datapath.
  m_aesgcm_des_rnd #(
    .PARA_DES_RND_CLK (PARA_DES_RND_CLK)
  ) u_des_rnd (
    .i_clk_core   (i_clk_core),
    .i_rst_n_core (i_rst_n_core),
    .i_zero       (w_zero),
    .i_ld         (w_ld_blk),
    .i_step       (w_step),
    .i_swap       (w_swap),
    .i_blk        (w_cin),
    .i_rk0        (w_rk0),
    .i_rk1        (w_rk1),
    .o_blk        (w_res)
  );

  // Key copy and round keys.
  m_aesgcm_des_ks #(
    .PARA_TDES_EN     (PARA_TDES_EN),
    .PARA_DES_RND_CLK (PARA_DES_RND_CLK),
    .PARA_DES_KS_MODE (PARA_DES_KS_MODE)
  ) u_des_ks (
    .i_clk_core   (i_clk_core),
    .i_rst_n_core (i_rst_n_core),
    .i_zero       (w_zero),
    .i_cfg_ld     (w_cfg_ld),
    .i_cfg_key    (i_cfg_key),
    .i_cfg_tdes   (i_cfg_cipher),
    .i_cfg_ko     (i_cfg_tdes_ko),
    .i_cfg_dec    (w_dec_eff),
    .o_cfg_chg    (w_cfg_chg),
    .o_cfg_hit    (w_cfg_hit),
    .i_stage      (w_stage),
    .i_rnd        (w_rnd),
    .i_ld_blk     (w_ld_blk),
    .i_step       (w_step),
    .i_stg_last   (w_stg_last),
    .i_nxt_stage  (w_nxt_stage),
    .i_nxt_rnd    (w_nxt_rnd),
    .i_ks_run     (w_ks_run),
    .i_ks_cnt     (w_ks_cnt),
    .i_ks_fin     (w_ks_fin),
    .o_rk0        (w_rk0),
    .o_rk1        (w_rk1),
    .o_key_sel    (w_key_sel),
    .o_key_idx    (w_key_idx),
    .o_bundle     (w_bundle)
  );

  if (PARA_DES_KCHK_EN == 1) begin : gen_kchk
    // Key checks: weak keys, degenerate bundle, usage limit; flags and the early pulse.
    m_aesgcm_des_kchk #(
      .PARA_TDES_EN (PARA_TDES_EN)
    ) u_des_kchk (
      .i_clk_core    (i_clk_core),
      .i_rst_n_core  (i_rst_n_core),
      .i_zero        (w_zero),
      .i_cfg_ld      (w_cfg_ld),
      .i_cfg_tdes    (i_cfg_cipher),
      .i_cfg_ko      (i_cfg_tdes_ko),
      .i_cfg_dec     (i_cfg_decipher),
      .i_cfg_key_new (i_cfg_key_new),
      .i_cfg_chg     (w_cfg_chg),
      .i_chk_en      (w_chk_en),
      .i_key_sel     (w_key_sel),
      .i_key_idx     (w_key_idx),
      .i_bundle      (w_bundle),
      .i_blk_fin     (w_fin_blk),
      .i_first_blk   (w_first_blk),
      .o_flags       (o_sts_flags),
      .o_early_vld   (o_sts_early_vld)
    );
  end else begin : gen_no_kchk
    // Key checks are not built: flags read 0 and no early pulse.
    assign o_sts_flags     = '0;
    assign o_sts_early_vld = 1'b0;
  end

endmodule
