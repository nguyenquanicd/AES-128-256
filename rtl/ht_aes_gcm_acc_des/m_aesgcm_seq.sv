/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-07
 * Description  : Message sequencer, FSM seq of spec 10.1 (states IDLE to ABRT, global overrides
 *                G1 and G2), dataflow of spec 5.3 and the operations OP-001 to OP-011. It drives
 *                the AES core (ECB setup message {0^128, J0}, then the CTR payload message from
 *                inc32(J0), or a legacy message), the GHASH unit, the tag compare, the context
 *                engine and the status report (CDC-002). Status reports are sent whenever a
 *                reported value changes and the crossing is idle; FIN waits until its own report
 *                has been accepted.
 *                Configuration bundle (CDC-001), MSB first: op 1, mode 3, decipher 1, key_size 1,
 *                key_src 1, key_new 1, gcm_pass 2, tag_len 3, cfb_seg 4, ctx_id 2, keywait 16,
 *                aad_len 32, data_len 32, iv 128, tag_exp 128, key 256 (611 bits); the DES option
 *                puts des_cipher 2 and des_tdes_ko 1 in front (614 bits, CDC-009).
 *                Command bundle (CDC-005): abort, zeroize, suspend, free, ctx_id (6 bits).
 *                Status bundle (CDC-002), MSB first: msg_end, suspended, resumed, cmd_ack,
 *                tag_ok, ver_ok, zeroized, key_ld, events 10, err_code 4, err_core 4, phase 4,
 *                ctx_vld 4, failcnt 32, cons_a 32, cons_d 32, rem_a 32, rem_d 32, tag 128 (322).
 *                The DES option puts the five key-check flags between failcnt and cons_a (327
 *                bits, CDC-010).
 *                DES option (spec 5.1, 10.1): with a DES or Triple DES message the legacy path
 *                drives the DES engine instead of the AES core (o_des_sel); the sequencer sets the
 *                half flag of the last entry, sends the early key-check flags of the first block
 *                through the crossing CDC-011 and holds the status report until it is idle.
 * Decisions    : DEC-015, DEC-022, DEC-023, DEC-024, DEC-030, DEC-034, DEC-036,
 *                DEC-038, DEC-039 (spec section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_seq #(
  // Parameter Description: number of 128-bit AES block lanes of the AES core.
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: lane
  parameter logic [31:0] PARA_LANE_NUM = 1,
  // Parameter Description: 1 enables the GCM mode code 5; 0 keeps only the legacy modes.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_GCM_EN = 1,
  // Parameter Description: 1 when suspend and resume are built (context slots or export).
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_CTX_EN = 1,
  // Parameter Description: context storage; 0 internal slots, 1 export through the CSR.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_CTX_MODE = 0,
  // Parameter Description: 1 builds the DES engine selection (DES option).
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_ENG_EN = 0,
  localparam logic [31:0] LPARA_BLK_W = 128,
  localparam logic [31:0] LPARA_KEY_W = 256,
  localparam logic [31:0] LPARA_DATA_W = PARA_LANE_NUM * LPARA_BLK_W,
  localparam logic [31:0] LPARA_CFG_W = 614,
  localparam logic [31:0] LPARA_CMD_W = 6,
  localparam logic [31:0] LPARA_STS_W = 327,
  localparam logic [31:0] LPARA_SLOT_W = 1056,
  localparam logic [31:0] LPARA_EVT_W = 10,
  localparam logic [31:0] LPARA_IV_W = 96,
  localparam logic [31:0] LPARA_CTR_W = 32,
  localparam logic [31:0] LPARA_ST_W = 14,
  // Groups of four bits of the upper counter field above bit 7 (flags of the carry chain).
  localparam logic [31:0] LPARA_CTR_HW_W = (LPARA_CTR_W - 8 + 3) / 4,
  localparam logic [31:0] LPARA_BLK_BYTES = 16,
  localparam logic [31:0] LPARA_CORE_ERR_CTR = 3,
  localparam logic [31:0] LPARA_OUTST_W = 6,
  // Event bit positions of the status report (spec 6.4, 9.3).
  localparam logic [31:0] LPARA_EVT_DONE = 0,
  localparam logic [31:0] LPARA_EVT_TAGF = 1,
  localparam logic [31:0] LPARA_EVT_LERR = 3,
  localparam logic [31:0] LPARA_EVT_CEXH = 4,
  localparam logic [31:0] LPARA_EVT_CSWD = 7,
  localparam logic [31:0] LPARA_EVT_KERR = 8,
  localparam logic [31:0] LPARA_EVT_PERR = 9
) (
  // Clock and reset (CORE domain)
  input  wire                      i_clk_core,
  input  wire                      i_rst_n_core,

  // Configuration bundle and commands from the BUS domain
  input  wire                      i_cfg_valid,
  input  wire  [LPARA_CFG_W-1:0]   i_cfg,
  output logic                     o_cfg_clr,
  input  wire                      i_cmd_valid,
  input  wire  [LPARA_CMD_W-1:0]   i_cmd,

  // Key store
  output logic                     o_key_zeroize,
  output logic                     o_key_load,
  output logic                     o_key_src,
  output logic                     o_key_restore,
  output logic [LPARA_KEY_W-1:0]   o_key_ctx,
  input  wire  [LPARA_KEY_W-1:0]   i_key,
  input  wire                      i_key_ready,
  input  wire                      i_key_err,
  input  wire                      i_key_ld,

  // AES core configuration
  output logic                     o_aes_cfg_valid,
  input  wire                      i_aes_cfg_ready,
  output logic                     o_aes_cfg_key_size,
  output logic [2:0]               o_aes_cfg_mode,
  output logic                     o_aes_cfg_decipher,
  output logic [LPARA_BLK_W-1:0]   o_aes_cfg_iv,
  output logic [3:0]               o_aes_cfg_cfb,

  // AES core input batch
  output logic                     o_aes_in_valid,
  input  wire                      i_aes_in_ready,
  output logic [LPARA_DATA_W-1:0]  o_aes_in_data,
  output logic [PARA_LANE_NUM-1:0] o_aes_in_lane,
  output logic                     o_aes_in_last,

  // AES core output batch, error and zeroize
  input  wire                      i_aes_out_valid,
  output logic                     o_aes_out_ready,
  input  wire  [LPARA_DATA_W-1:0]  i_aes_out_data,
  input  wire  [PARA_LANE_NUM-1:0] i_aes_out_lane,
  input  wire                      i_aes_err_valid,
  input  wire  [3:0]               i_aes_err_code,
  output logic                     o_aes_zeroize,
  input  wire                      i_aes_zeroize_done,
  output logic                     o_des_zeroize,

  // Input FIFO entry (decoded by m_aesgcm_fmt_in)
  input  wire                      i_in_empty,
  output logic                     o_in_rd_en,
  output logic                     o_fin_seg,
  output logic [7:0]               o_fin_rem_lo,
  output logic                     o_fin_rem_big,
  output logic [4:0]               o_bpb,
  input  wire  [LPARA_DATA_W-1:0]  i_fin_data,
  input  wire  [PARA_LANE_NUM-1:0] i_fin_mask,
  input  wire  [2:0]               i_fin_cnt,
  input  wire  [7:0]               i_fin_bytes,
  input  wire                      i_fin_seg_err,

  // Output formatter and output FIFO
  output logic [7:0]               o_fout_rem_lo,
  output logic                     o_fout_rem_big,
  input  wire  [LPARA_DATA_W-1:0]  i_fout_data,
  input  wire  [7:0]               i_fout_bytes,
  input  wire                      i_out_full,
  output logic                     o_out_wr_en,
  output logic                     o_out_flush,
  input  wire                      i_out_flush_busy,

  // GHASH unit
  output logic                     o_gh_zeroize,
  output logic                     o_gh_clr,
  output logic                     o_gh_load_y,
  output logic [LPARA_BLK_W-1:0]   o_gh_y,
  output logic [LPARA_BLK_W-1:0]   o_gh_h,
  output logic                     o_gh_pow_start,
  input  wire                      i_gh_pow_done,
  output logic                     o_gh_valid,
  input  wire                      i_gh_ready,
  output logic [LPARA_DATA_W-1:0]  o_gh_data,
  output logic [PARA_LANE_NUM-1:0] o_gh_mask,
  input  wire  [LPARA_BLK_W-1:0]   i_gh_y,
  input  wire                      i_gh_idle,

  // Tag unit
  output logic [LPARA_BLK_W-1:0]   o_tag_ej0,
  output logic [2:0]               o_tag_len,
  output logic [LPARA_BLK_W-1:0]   o_tag_exp,
  input  wire  [LPARA_BLK_W-1:0]   i_tag,
  input  wire                      i_tag_match,

  // Context engine
  output logic                     o_ctx_zeroize,
  output logic                     o_ctx_save,
  output logic                     o_ctx_load,
  output logic                     o_ctx_free,
  output logic [1:0]               o_ctx_slot,
  output logic [LPARA_SLOT_W-1:0]  o_ctx_img,
  input  wire  [LPARA_SLOT_W-1:0]  i_ctx_img,
  input  wire                      i_ctx_done,
  input  wire  [3:0]               i_ctx_vld,

  // DES engine selection and sideband (DES option)
  output logic                     o_des_sel,
  output logic                     o_des_tdes,
  output logic                     o_des_ko,
  output logic                     o_des_key_new,
  output logic                     o_des_half,
  input  wire                      i_des_early_vld,
  input  wire  [4:0]               i_des_flags,
  input  wire                      i_des_early_idle,
  output logic                     o_des_early_send,
  output logic [3:0]               o_des_early,

  // Status report to the BUS domain
  output logic                     o_sts_send,
  output logic [LPARA_STS_W-1:0]   o_sts,
  input  wire                      i_sts_idle
);

  // FSM seq states, one-hot: one flop per state, so every use of a state is one flop output and
  // the next state is an OR of arcs (DEC-052, item C9). The phase code of aesgcm_sts.phase is
  // formed from the flags below (0xE aborting).
  typedef enum logic [13:0] {
    ENUM_ST_SEQ_IDLE   = 14'h0001,
    ENUM_ST_SEQ_KEY    = 14'h0002,
    ENUM_ST_SEQ_SU_CFG = 14'h0004,
    ENUM_ST_SEQ_SU_RUN = 14'h0008,
    ENUM_ST_SEQ_POW    = 14'h0010,
    ENUM_ST_SEQ_AAD    = 14'h0020,
    ENUM_ST_SEQ_PY_CFG = 14'h0040,
    ENUM_ST_SEQ_PAY    = 14'h0080,
    ENUM_ST_SEQ_LEN    = 14'h0100,
    ENUM_ST_SEQ_TAG    = 14'h0200,
    ENUM_ST_SEQ_FIN    = 14'h0400,
    ENUM_ST_SEQ_SUSP   = 14'h0800,
    ENUM_ST_SEQ_REST   = 14'h1000,
    ENUM_ST_SEQ_ABRT   = 14'h2000
  } seq_state_type_def;

  // Phase code of each state in aesgcm_sts.phase.
  typedef enum logic [3:0] {
    ENUM_PHASE_IDLE   = 4'h0,
    ENUM_PHASE_KEY    = 4'h1,
    ENUM_PHASE_SU_CFG = 4'h2,
    ENUM_PHASE_SU_RUN = 4'h3,
    ENUM_PHASE_POW    = 4'h4,
    ENUM_PHASE_AAD    = 4'h5,
    ENUM_PHASE_PY_CFG = 4'h6,
    ENUM_PHASE_PAY    = 4'h7,
    ENUM_PHASE_LEN    = 4'h8,
    ENUM_PHASE_TAG    = 4'h9,
    ENUM_PHASE_FIN    = 4'hA,
    ENUM_PHASE_SUSP   = 4'hB,
    ENUM_PHASE_REST   = 4'hC,
    ENUM_PHASE_ABRT   = 4'hE
  } seq_phase_type_def;

  // AES-core and accelerator mode codes (REF-008, spec 9.3).
  typedef enum logic [2:0] {
    ENUM_MODE_ECB = 3'd0,
    ENUM_MODE_CBC = 3'd1,
    ENUM_MODE_CFB = 3'd2,
    ENUM_MODE_OFB = 3'd3,
    ENUM_MODE_CTR = 3'd4,
    ENUM_MODE_GCM = 3'd5
  } mode_type_def;

  // Error codes of aesgcm_err_code.code (spec 9.3).
  typedef enum logic [3:0] {
    ENUM_ERR_NONE  = 4'd0,
    ENUM_ERR_LEN   = 4'd2,
    ENUM_ERR_CTR   = 4'd3,
    ENUM_ERR_KEY   = 4'd4,
    ENUM_ERR_PROTO = 4'd5,
    ENUM_ERR_TAG   = 4'd6,
    ENUM_ERR_CORE  = 4'd7
  } err_type_def;


  // Internal signal declarations
  seq_state_type_def        reg_fsm_seq_current_state;
  seq_state_type_def        w_fsm_seq_nxt_state;
  logic                     w_st_chg;
  logic                     reg_st_bad;
  seq_phase_type_def        w_seq_phase;
  logic                     w_in_idle;
  logic                     w_in_key;
  logic                     w_in_su_cfg;
  logic                     w_in_su_run;
  logic                     w_in_pow;
  logic                     w_in_aad;
  logic                     w_in_py_cfg;
  logic                     w_in_pay;
  logic                     w_in_len;
  logic                     w_in_tag;
  logic                     w_in_fin;
  logic                     w_in_susp;
  logic                     w_in_rest;
  logic                     w_in_abrt;
  logic                     w_nx_su_cfg;
  logic                     w_nx_py_cfg;
  logic                     w_nx_pow;
  logic                     w_nx_pay;
  logic                     w_nx_fin;
  logic                     w_nx_abrt;
  logic                     w_su_valid;
  logic [LPARA_DATA_W-1:0]  w_su_data;
  logic [PARA_LANE_NUM-1:0] w_su_lane;
  logic                     w_su_last;
  // Message configuration latched from the bundle
  mode_type_def             reg_mode;
  logic                     reg_dec;
  logic                     reg_ksize;
  logic                     reg_ksrc;
  logic [1:0]               reg_pass;
  logic [2:0]               reg_tlen;
  logic [3:0]               reg_cfb;
  logic [1:0]               reg_slot;
  logic [LPARA_BLK_W-1:0]   reg_iv;
  logic [LPARA_BLK_W-1:0]   reg_tag_exp;
  logic                     reg_cfg_clr;
  logic [1:0]               reg_dc;
  logic                     reg_dko;
  logic                     reg_knew;
  logic                     reg_early_pend;
  logic [4:0]               reg_des_fl;
  logic                     w_des;
  logic                     w_half_cond;
  logic                     w_early_ok;
  // GCM state
  logic [LPARA_BLK_W-1:0]   reg_h;
  logic [LPARA_BLK_W-1:0]   reg_ej0;
  logic [LPARA_BLK_W-1:0]   reg_y_aad;
  logic                     reg_vc_valid;
  logic                     reg_ver_ok;
  logic                     reg_tag_ok;
  logic [LPARA_BLK_W-1:0]   reg_tag;
  // Counters
  logic [31:0]              w_aad_val;
  logic [31:0]              w_dat_val;
  logic [7:0]               w_aad_lo;
  logic [7:0]               w_dat_lo;
  logic [7:0]               w_out_lo;
  logic                     w_aad_big;
  logic                     w_dat_big;
  logic                     w_out_big;
  logic                     w_aad_zero;
  logic                     w_dat_zero;
  logic                     w_out_zero;
  logic                     w_aad_settled;
  logic                     w_dat_settled;
  logic                     w_start_ld;
  logic                     w_rest_ld;
  logic                     w_cnt_busy;
  logic                     reg_busy_d1;
  logic                     reg_busy_d2;
  logic                     w_sts_stable;
  logic [31:0]              reg_aad_tot;
  logic                     reg_busy_d3;
  logic                     reg_busy_d4;
  logic [8:0]               reg_aad_d0;
  logic [8:0]               reg_aad_d1;
  logic [8:0]               reg_aad_d2;
  logic [7:0]               reg_aad_d3;
  logic [8:0]               reg_dat_d0;
  logic [8:0]               reg_dat_d1;
  logic [8:0]               reg_dat_d2;
  logic [7:0]               reg_dat_d3;
  logic [LPARA_CTR_HW_W-1:0] reg_ctr_grp;
  logic [LPARA_CTR_HW_W-1:0] w_ctr_grp_nxt;
  logic [8:0]               w_ctr_lo;
  logic [LPARA_CTR_W-9:0]   w_ctr_hi_nxt;
  logic [31:0]              reg_dat_tot;
  logic [LPARA_CTR_W-1:0]   reg_ctr;
  logic [LPARA_OUTST_W-1:0] reg_outst;
  logic [1:0]               reg_su_sent;
  logic [1:0]               reg_su_rcv;
  logic                     reg_first;
  logic                     reg_len_sent;
  logic                     reg_zdone;
  // Commands, errors and report
  logic                     reg_abort_p;
  logic                     reg_zero_p;
  logic                     reg_susp_p;
  logic                     reg_zero_act;
  logic                     reg_fatal;
  logic [LPARA_EVT_W-1:0]   reg_evt;
  err_type_def              reg_err_code;
  logic [3:0]               reg_err_core;
  logic [31:0]              reg_failcnt;
  logic [23:0]              w_fail_nxt;
  logic                     w_fail_sat;
  logic [5:0]               reg_fail_grp;
  logic [7:0]               w_fail_lo;
  logic                     reg_zeroized;
  logic                     reg_msg_end;
  logic                     reg_suspended;
  logic                     reg_resumed;
  logic                     reg_cmd_ack;
  logic                     reg_cmd_seen;
  logic                     reg_dirty;
  logic                     reg_done_p;
  logic                     reg_cswd_p;
  logic                     w_cswd_set;
  logic                     w_cswd_clr;
  logic                     w_done_new;
  logic                     w_done_set;
  logic                     w_done_clr;
  // Combinational controls
  logic                     w_gcm;
  logic                     w_feed_pass1;
  logic                     w_aes_pay;
  logic                     w_enc_gh;
  logic                     w_dec_gh;
  logic                     w_stop;
  logic                     w_g1;
  logic                     w_g2;
  logic                     w_drained;
  logic                     w_in_fire;
  logic                     w_out_fire;
  logic                     w_gh_fire;
  logic                     w_su_in_fire;
  logic                     w_su_out_fire;
  logic                     w_aad_take;
  logic                     w_p1_take;
  logic                     w_pay_send;
  logic                     w_pay_done_raw;
  logic                     reg_pay_done;
  logic                     w_key_go;
  logic                     w_new_evt_any;
  logic [LPARA_EVT_W-1:0]   w_evt_new;
  err_type_def              w_err_new;
  logic [3:0]               w_err_core_new;
  logic                     w_fatal_new;
  logic                     w_c_ctr;
  logic                     w_c_core;
  logic                     w_c_key;
  logic                     w_c_len;
  logic                     w_c_proto;
  logic                     w_c_tag;
  logic                     w_cmd_abort;
  logic                     w_cmd_zero;
  logic                     w_cmd_susp;
  logic [LPARA_BLK_W-1:0]   w_j0;
  logic [LPARA_BLK_W-1:0]   w_len_blk;
  logic [LPARA_SLOT_W-1:0]  w_img;
  logic [31:0]              w_flags;
  logic [4:0]               w_bpb;
  logic [4:0]               reg_bpb;
  logic                     w_idle_zero;
  logic                     w_slot_vld;
  logic                     w_idle_cmd;
  // Fields of the configuration bundle
  logic                     w_b_op;
  logic [2:0]               w_b_mode;
  logic                     w_b_dec;
  logic                     w_b_ksize;
  logic                     w_b_ksrc;
  logic                     w_b_knew;
  logic [1:0]               w_b_pass;
  logic [2:0]               w_b_tlen;
  logic [3:0]               w_b_cfb;
  logic [1:0]               w_b_slot;
  logic [1:0]               w_b_dc;
  logic                     w_b_dko;
  logic [31:0]              w_b_aad;
  logic [31:0]              w_b_dat;
  logic [LPARA_BLK_W-1:0]   w_b_iv;
  logic [LPARA_BLK_W-1:0]   w_b_tag;

  // ------------------------------------------------------------------- bundle field decode

  // Fields of the configuration bundle (the key and the key wait go to the key store).
  assign {w_b_op, w_b_mode, w_b_dec, w_b_ksize, w_b_ksrc, w_b_knew, w_b_pass, w_b_tlen,
          w_b_cfb, w_b_slot} = i_cfg[LPARA_CFG_W-4 -: 19];
  assign {w_b_dc, w_b_dko} = i_cfg[LPARA_CFG_W-1 -: 3];
  assign w_b_aad = i_cfg[LPARA_KEY_W + 2*LPARA_BLK_W + 32 +: 32];
  assign w_b_dat = i_cfg[LPARA_KEY_W + 2*LPARA_BLK_W +: 32];
  assign w_b_iv  = i_cfg[LPARA_KEY_W + LPARA_BLK_W +: LPARA_BLK_W];
  assign w_b_tag = i_cfg[LPARA_KEY_W +: LPARA_BLK_W];

  // Command bundle: {abort, zeroize, suspend, free, ctx_id}.
  assign w_cmd_abort = i_cmd_valid & i_cmd[5];
  assign w_cmd_zero  = i_cmd_valid & i_cmd[4];
  assign w_cmd_susp  = i_cmd_valid & i_cmd[3];
  assign o_ctx_free  = i_cmd_valid & i_cmd[2] & (PARA_CTX_EN == 1);

  // ------------------------------------------------------------------- derived values

  // GCM message, bytes per block (CFB segment bytes, at least one byte), J0 and length block.
  assign w_gcm     = (reg_mode == ENUM_MODE_GCM) & (PARA_AES_GCM_EN == 1);
  assign w_j0      = {reg_iv[LPARA_BLK_W-1 -: LPARA_IV_W], LPARA_CTR_W'(1)};
  assign w_len_blk = {29'd0, reg_aad_tot, 3'd0, 29'd0, reg_dat_tot, 3'd0};

  always_comb begin : p_com_bpb
    w_bpb = 5'(LPARA_BLK_BYTES);
    if ((reg_mode == ENUM_MODE_CFB) && (reg_cfb < 4'd4))
      w_bpb = 5'd1;
    else if (reg_mode == ENUM_MODE_CFB)
      w_bpb = 5'd1 << (reg_cfb - 4'd3);
  end

  // The bytes per block follow the mode and the CFB segment code, which change only when a
  // message or a saved context is loaded; the first user (the formatters in AAD and PAY) is
  // several clocks later, so the value is registered (DEC-052, item C3).
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_bpb
    if (!i_rst_n_core)
      reg_bpb <= 5'(LPARA_BLK_BYTES);
    else
      reg_bpb <= w_bpb;
  end

  assign o_bpb = reg_bpb;

  // Data paths of the payload phase: pass 1 hashes the ciphertext only; the other passes and
  // the legacy modes use the AES core; GHASH takes the core output when encrypting and the core
  // input when decrypting.
  assign w_feed_pass1 = w_gcm & (reg_pass == 2'd1);
  assign w_aes_pay    = ~w_feed_pass1;
  assign w_enc_gh     = w_gcm & ~reg_dec;
  assign w_dec_gh     = w_gcm & reg_dec & ~w_feed_pass1;

  // Context image, word 0 first: Y, H, E(K,J0), IV (96), counter, AAD remainder, payload
  // remainder, AAD total, payload total, flags, key (8 words), expected tag (4 words).
  assign w_flags = {25'd0, reg_dec, reg_pass, reg_tlen, reg_ksize};
  assign w_img   = {reg_tag_exp, i_key, w_flags, reg_dat_tot, reg_aad_tot, w_dat_val,
                    w_aad_val, reg_ctr, reg_iv[LPARA_BLK_W-1 -: LPARA_IV_W], reg_ej0, reg_h,
                    i_gh_y};

  // ------------------------------------------------------------------- DES option

  // A DES or Triple DES message (the cipher code is captured with the configuration bundle).
  assign w_des         = (PARA_DES_ENG_EN == 1) & (|reg_dc);
  assign o_des_sel     = w_des;
  assign o_des_tdes    = (reg_dc == 2'd2);
  assign o_des_ko      = reg_dko;
  assign o_des_key_new = reg_knew | reg_ksrc;

  // The last lane of the last entry holds 8 payload bytes or fewer (1 to 8 bytes, upper block).
  assign w_half_cond = (|i_fin_bytes[3:0]) & ~(i_fin_bytes[3] & (|i_fin_bytes[2:0]));
  assign o_des_half  = w_des & w_in_pay & ~w_dat_big & (i_fin_bytes == w_dat_lo) & w_half_cond;

  // Early key-check flags (bits 3:0) of the first block: sent once through CDC-011 when the
  // crossing is idle; the status report waits until the early bundle has left (DEC-073).
  assign o_des_early_send = reg_early_pend & i_des_early_idle;
  assign o_des_early      = i_des_flags[3:0];
  assign w_early_ok       = (PARA_DES_ENG_EN == 0) | (~reg_early_pend & i_des_early_idle);

  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_des
    if (!i_rst_n_core) begin
      reg_early_pend <= 1'b0;
      reg_des_fl     <= '0;
    end else begin
      casez ({o_des_early_send, w_des & i_des_early_vld})
        2'b01:   reg_early_pend <= 1'b1;
        2'b1?:   reg_early_pend <= 1'b0;
        default: reg_early_pend <= reg_early_pend;
      endcase
      casez ({w_idle_zero | (w_in_abrt & reg_first & reg_zero_act) | (w_in_idle & i_cfg_valid),
              w_in_pay | (w_in_fin & reg_first)})
        2'b1?:   reg_des_fl <= '0;
        2'b01:   reg_des_fl <= w_des ? i_des_flags : '0;
        default: reg_des_fl <= reg_des_fl;
      endcase
    end
  end

  // ------------------------------------------------------------------- overrides

  // Pipeline drained: no batch in the AES core and GHASH holds its final value.
  assign w_drained = (reg_outst == '0) & i_gh_idle;
  // G1: abort, zeroize or a fatal error, from every state except IDLE and FIN.
  assign w_g1 = reg_abort_p | reg_zero_p | reg_fatal;
  // G2: suspend at a block boundary with the pipeline drained.
  assign w_g2 = reg_susp_p & w_drained & (PARA_CTX_EN == 1) & w_gcm;
  // New work is not started while an override is pending, so the pipeline drains.
  assign w_stop = w_g1 | reg_susp_p;

  // ------------------------------------------------------------------- data movement

  // Setup message: N >= 2 sends {J0, 0^128} as one batch, N = 1 sends 0^128 then J0.
  assign w_su_in_fire  = (w_in_su_run) &
                         o_aes_in_valid & i_aes_in_ready;
  assign w_su_out_fire = (w_in_su_run) & i_aes_out_valid;

  // AAD and pass-1 entries go to GHASH only; payload entries go to the AES core.
  assign w_aad_take = (w_in_aad) & ~w_aad_zero &
                      ~i_in_empty & i_gh_ready & ~w_stop;
  assign w_p1_take  = (w_in_pay) & w_feed_pass1 &
                      ~w_dat_zero & ~i_in_empty & i_gh_ready & ~w_stop;
  assign w_pay_send = (w_in_pay) & w_aes_pay &
                      ~w_dat_zero & ~i_in_empty & (~w_dec_gh | i_gh_ready) & ~w_stop &
                      (reg_outst != {LPARA_OUTST_W{1'b1}});
  assign w_in_fire  = w_pay_send & i_aes_in_ready;
  assign w_out_fire = (w_in_pay) & i_aes_out_valid &
                      o_aes_out_ready;
  assign w_gh_fire  = o_gh_valid & i_gh_ready;
  assign w_pay_done_raw = w_dat_zero & w_drained & (w_feed_pass1 | w_out_zero);

  // The payload is done when the length is consumed, nothing is in flight and the output side is
  // empty. In the PAY state this only turns from 0 to 1, so it is registered: the state leaves
  // PAY one clock later and no state decode or counter flag sits in front of the next state.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_pay_done
    if (!i_rst_n_core)
      reg_pay_done <= 1'b0;
    else
      reg_pay_done <= w_pay_done_raw & w_in_pay;
  end

  // Input FIFO read and decode controls.
  assign o_in_rd_en = w_aad_take | w_p1_take | w_in_fire;
  assign o_fin_seg  = (~w_in_aad);
  assign o_fin_rem_lo  = (w_in_aad) ? w_aad_lo : w_dat_lo;
  assign o_fin_rem_big = (w_in_aad) ? w_aad_big : w_dat_big;
  assign o_fout_rem_lo  = w_out_lo;
  assign o_fout_rem_big = w_out_big;

  // Setup message of the AES core: block 0 is zeros (hash key) and block 1 is J0 (tag mask); a
  // multi-lane build sends both in one batch, a one-lane build in two.
  always_comb begin : p_com_su_in
    w_su_valid = 1'b0;
    w_su_data  = '0;
    w_su_lane  = '0;
    w_su_last  = 1'b0;
    if (PARA_LANE_NUM > 1) begin
      w_su_valid = (reg_su_sent == 2'd0);
      for (int idx = 0; idx < PARA_LANE_NUM; idx++) begin
        if (idx == 1)
          w_su_data[idx*LPARA_BLK_W +: LPARA_BLK_W] = w_j0;
        if (idx < 2)
          w_su_lane[idx] = 1'b1;
      end
      w_su_last = 1'b1;
    end else begin
      w_su_valid = (reg_su_sent != 2'd2);
      w_su_data[LPARA_BLK_W-1:0] = (reg_su_sent == 2'd0) ? '0 : w_j0;
      w_su_lane[0] = 1'b1;
      w_su_last = (reg_su_sent == 2'd1);
    end
  end

  // AES core input batch: the setup message in SU_RUN, the payload entry in PAY. The state flags
  // are one-hot, so each output is an AND-OR of its two sources.
  assign o_aes_in_valid = (w_in_su_run & w_su_valid) | w_pay_send;
  assign o_aes_in_data  = ({LPARA_DATA_W{w_in_su_run}} & w_su_data) |
                          ({LPARA_DATA_W{w_in_pay}} & i_fin_data);
  assign o_aes_in_lane  = ({PARA_LANE_NUM{w_in_su_run}} & w_su_lane) |
                          ({PARA_LANE_NUM{w_in_pay}} & i_fin_mask);
  assign o_aes_in_last  = (w_in_su_run & w_su_last) |
                          (w_in_pay & ~w_dat_big & (i_fin_bytes == w_dat_lo));

  // AES core output: setup results are always taken; payload results need room in the output
  // FIFO and, when encrypting, a GHASH slot.
  assign o_aes_out_ready = ~w_in_pay | (~i_out_full & (~w_enc_gh | i_gh_ready));

  assign o_out_wr_en = w_out_fire;

  // GHASH input: AAD, pass-1 ciphertext, decrypt core input, encrypt core output, length. Every
  // valid term is already qualified by its state.
  assign o_gh_valid = w_aad_take |
                      (w_enc_gh ? w_out_fire : (w_p1_take | (w_in_fire & w_dec_gh))) |
                      (w_in_len & ~reg_len_sent);
  assign o_gh_data  = w_in_len ? LPARA_DATA_W'(w_len_blk) :
                      ((w_in_pay & w_enc_gh) ? i_fout_data : i_fin_data);
  assign o_gh_mask  = w_in_len ? PARA_LANE_NUM'(1'b1) :
                      ((w_in_pay & w_enc_gh) ? i_aes_out_lane : i_fin_mask);

  // AES core configuration of the setup message (ECB encrypt) and the payload message.
  assign o_aes_cfg_valid    = w_in_su_cfg | w_in_py_cfg;
  assign o_aes_cfg_key_size = reg_ksize;
  assign o_aes_cfg_mode     = w_in_py_cfg ? (w_gcm ? ENUM_MODE_CTR : reg_mode) : ENUM_MODE_ECB;
  assign o_aes_cfg_decipher = w_in_py_cfg & ~w_gcm & reg_dec;
  assign o_aes_cfg_iv       = ~w_in_py_cfg ? '0 :
                              (w_gcm ? {reg_iv[LPARA_BLK_W-1 -: LPARA_IV_W], reg_ctr} : reg_iv);
  assign o_aes_cfg_cfb      = (w_in_py_cfg & ~w_gcm) ? reg_cfb : '0;

  // ------------------------------------------------------------------- FSM seq

  // One-hot state flags and phase code.
  assign w_in_idle   = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_IDLE);
  assign w_in_key    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_KEY);
  assign w_in_su_cfg = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_SU_CFG);
  assign w_in_su_run = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_SU_RUN);
  assign w_in_pow    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_POW);
  assign w_in_aad    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_AAD);
  assign w_in_py_cfg = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_PY_CFG);
  assign w_in_pay    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_PAY);
  assign w_in_len    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_LEN);
  assign w_in_tag    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_TAG);
  assign w_in_fin    = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_FIN);
  assign w_in_susp   = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_SUSP);
  assign w_in_rest   = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_REST);
  assign w_in_abrt   = |(reg_fsm_seq_current_state & ENUM_ST_SEQ_ABRT);

  assign w_seq_phase = seq_phase_type_def'(({4{w_in_key}}    & ENUM_PHASE_KEY)    | ({4{w_in_su_cfg}} & ENUM_PHASE_SU_CFG) |
                       ({4{w_in_su_run}} & ENUM_PHASE_SU_RUN) | ({4{w_in_pow}}    & ENUM_PHASE_POW)    |
                       ({4{w_in_aad}}    & ENUM_PHASE_AAD)    | ({4{w_in_py_cfg}} & ENUM_PHASE_PY_CFG) |
                       ({4{w_in_pay}}    & ENUM_PHASE_PAY)    | ({4{w_in_len}}    & ENUM_PHASE_LEN)    |
                       ({4{w_in_tag}}    & ENUM_PHASE_TAG)    | ({4{w_in_fin}}    & ENUM_PHASE_FIN)    |
                       ({4{w_in_susp}}   & ENUM_PHASE_SUSP)   | ({4{w_in_rest}}   & ENUM_PHASE_REST)   |
                       ({4{w_in_abrt}}   & ENUM_PHASE_ABRT));

  // Next-state flags of the states that the report and the entry actions look at.
  assign w_nx_su_cfg = |(w_fsm_seq_nxt_state & ENUM_ST_SEQ_SU_CFG);
  assign w_nx_py_cfg = |(w_fsm_seq_nxt_state & ENUM_ST_SEQ_PY_CFG);
  assign w_nx_pow    = |(w_fsm_seq_nxt_state & ENUM_ST_SEQ_POW);
  assign w_nx_pay    = |(w_fsm_seq_nxt_state & ENUM_ST_SEQ_PAY);
  assign w_nx_fin    = |(w_fsm_seq_nxt_state & ENUM_ST_SEQ_FIN);
  assign w_nx_abrt   = |(w_fsm_seq_nxt_state & ENUM_ST_SEQ_ABRT);

  // True when the flag vector is not one-hot: no flag set, or more than one.
  function automatic logic f_not_onehot(input logic [LPARA_ST_W-1:0] i_flags);
    logic w_seen;
    logic w_multi;
    begin
      w_seen  = 1'b0;
      w_multi = 1'b0;
      for (int idx = 0; idx < LPARA_ST_W; idx++) begin
        w_multi = w_multi | (w_seen & i_flags[idx]);
        w_seen  = w_seen | i_flags[idx];
      end
      f_not_onehot = w_multi | ~w_seen;
    end
  endfunction

  // Part 1, sequential: FSM current state, reset to IDLE.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_fsm_seq
    if (!i_rst_n_core)
      reg_fsm_seq_current_state <= ENUM_ST_SEQ_IDLE;
    else
      reg_fsm_seq_current_state <= w_fsm_seq_nxt_state;
  end

  // Invalid encoding (no flag or more than one flag set), seen from the state register one clock
  // later; the next state is then the aborting state, which restores a single flag (ENM-03).
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_st_bad
    if (!i_rst_n_core)
      reg_st_bad <= 1'b0;
    else
      reg_st_bad <= f_not_onehot(reg_fsm_seq_current_state);
  end

  // Key ready and the setup choice of the KEY state.
  assign w_key_go = i_key_ready & ~reg_first;

  // Part 2, combinational: transitions of the state table, then G2, then G1 (highest). Each next
  // flag is the OR of the arcs that enter the state and of the stay term of the state itself.
  // G1 (abort) takes every state except IDLE, FIN and ABRT; G2 (suspend) takes AAD and PAY when
  // G1 is not set.
  always_comb begin : p_com_fsm_seq_nxt
    logic w_nog1;
    logic w_nosus;
    logic w_sus;
    logic w_c_rest;
    logic w_c_key;
    logic w_c_key_su;
    logic w_c_key_py;
    logic w_c_su_run;
    logic w_c_pow;
    logic w_c_aad;
    logic w_c_len;
    logic w_c_fin;
    logic w_c_abrt;
    logic w_c_aad_pay;
    logic w_c_aad_py;
    logic w_c_pay_len;
    logic w_c_pay_fin;
    logic w_t_idle;
    logic w_t_key;
    logic w_t_su_cfg;
    logic w_t_su_run;
    logic w_t_pow;
    logic w_t_aad;
    logic w_t_py_cfg;
    logic w_t_pay;
    logic w_t_len;
    logic w_t_tag;
    logic w_t_fin;
    logic w_t_susp;
    logic w_t_rest;
    logic w_t_abrt;
    logic w_t_stay;
    logic [LPARA_ST_W-1:0] w_raw;
    w_nog1      = ~w_g1;
    w_nosus     = ~w_g1 & ~w_g2;
    w_sus       = ~w_g1 & w_g2;
    w_c_rest    = i_cfg_valid & w_b_op & (PARA_CTX_EN == 1);
    w_c_key     = i_cfg_valid & ~w_b_op;
    w_c_key_su  = w_key_go & w_gcm & (reg_pass != 2'd2);
    w_c_key_py  = w_key_go & ~(w_gcm & (reg_pass != 2'd2));
    w_c_su_run  = (reg_su_rcv == 2'd2);
    w_c_pow     = ~reg_first & i_gh_pow_done;
    w_c_aad     = w_aad_zero & i_gh_idle;
    w_c_aad_pay = w_aad_zero & i_gh_idle & w_feed_pass1;
    w_c_aad_py  = w_aad_zero & i_gh_idle & ~w_feed_pass1;
    w_c_pay_len = reg_pay_done & w_gcm;
    w_c_pay_fin = reg_pay_done & ~w_gcm;
    w_c_len     = reg_len_sent & i_gh_idle;
    w_c_fin     = ~reg_first & ~reg_dirty & i_sts_idle;
    w_c_abrt    = ~reg_first & reg_zdone & ~i_out_flush_busy;
    w_t_idle    = (w_in_idle & ~w_c_rest & ~w_c_key) | (w_in_fin & w_c_fin);
    w_t_key     = (w_in_idle & w_c_key) | (w_in_key & w_nog1 & ~w_key_go);
    w_t_su_cfg  = (w_in_key & w_nog1 & w_c_key_su) | (w_in_su_cfg & w_nog1 & ~i_aes_cfg_ready);
    w_t_su_run  = (w_in_su_cfg & w_nog1 & i_aes_cfg_ready) | (w_in_su_run & w_nog1 & ~w_c_su_run);
    w_t_pow     = (w_in_su_run & w_nog1 & w_c_su_run) | (w_in_rest & w_nog1 & i_ctx_done) |
                  (w_in_pow & w_nog1 & ~w_c_pow);
    w_t_aad     = (w_in_pow & w_nog1 & w_c_pow) | (w_in_aad & w_nosus & ~w_c_aad);
    w_t_py_cfg  = (w_in_key & w_nog1 & w_c_key_py) | (w_in_aad & w_nosus & w_c_aad_py) |
                  (w_in_py_cfg & w_nog1 & ~i_aes_cfg_ready);
    w_t_pay     = (w_in_aad & w_nosus & w_c_aad_pay) | (w_in_py_cfg & w_nog1 & i_aes_cfg_ready) |
                  (w_in_pay & w_nosus & ~reg_pay_done);
    w_t_len     = (w_in_pay & w_nosus & w_c_pay_len) | (w_in_len & w_nog1 & ~w_c_len);
    w_t_tag     = w_in_len & w_nog1 & w_c_len;
    w_t_fin     = (w_in_pay & w_nosus & w_c_pay_fin) | (w_in_tag & w_nog1) |
                  (w_in_susp & w_nog1 & i_ctx_done) | (w_in_fin & ~w_c_fin) |
                  (w_in_abrt & w_c_abrt);
    w_t_susp    = ((w_in_aad | w_in_pay) & w_sus) | (w_in_susp & w_nog1 & ~i_ctx_done);
    w_t_rest    = (w_in_idle & w_c_rest) | (w_in_rest & w_nog1 & ~i_ctx_done);
    w_t_abrt    = (w_g1 & (w_in_key | w_in_su_cfg | w_in_su_run | w_in_pow | w_in_aad |
                           w_in_py_cfg | w_in_pay | w_in_len | w_in_tag | w_in_susp |
                           w_in_rest)) | (w_in_abrt & ~w_c_abrt);
    w_raw = ({LPARA_ST_W{w_t_idle}}   & ENUM_ST_SEQ_IDLE)   | ({LPARA_ST_W{w_t_key}}    & ENUM_ST_SEQ_KEY)    |
            ({LPARA_ST_W{w_t_su_cfg}} & ENUM_ST_SEQ_SU_CFG) | ({LPARA_ST_W{w_t_su_run}} & ENUM_ST_SEQ_SU_RUN) |
            ({LPARA_ST_W{w_t_pow}}    & ENUM_ST_SEQ_POW)    | ({LPARA_ST_W{w_t_aad}}    & ENUM_ST_SEQ_AAD)    |
            ({LPARA_ST_W{w_t_py_cfg}} & ENUM_ST_SEQ_PY_CFG) | ({LPARA_ST_W{w_t_pay}}    & ENUM_ST_SEQ_PAY)    |
            ({LPARA_ST_W{w_t_len}}    & ENUM_ST_SEQ_LEN)    | ({LPARA_ST_W{w_t_tag}}    & ENUM_ST_SEQ_TAG)    |
            ({LPARA_ST_W{w_t_fin}}    & ENUM_ST_SEQ_FIN)    | ({LPARA_ST_W{w_t_susp}}   & ENUM_ST_SEQ_SUSP)   |
            ({LPARA_ST_W{w_t_rest}}   & ENUM_ST_SEQ_REST)   | ({LPARA_ST_W{w_t_abrt}}   & ENUM_ST_SEQ_ABRT);
    w_t_stay = (w_in_idle & ~w_c_rest & ~w_c_key) | (w_in_key & w_nog1 & ~w_key_go) |
               (w_in_su_cfg & w_nog1 & ~i_aes_cfg_ready) | (w_in_su_run & w_nog1 & ~w_c_su_run) |
               (w_in_pow & w_nog1 & ~w_c_pow) | (w_in_aad & w_nosus & ~w_c_aad) |
               (w_in_py_cfg & w_nog1 & ~i_aes_cfg_ready) | (w_in_pay & w_nosus & ~reg_pay_done) |
               (w_in_len & w_nog1 & ~w_c_len) | (w_in_fin & ~w_c_fin) |
               (w_in_susp & w_nog1 & ~i_ctx_done) | (w_in_rest & w_nog1 & ~i_ctx_done) |
               (w_in_abrt & ~w_c_abrt);
    w_st_chg = ~w_t_stay | reg_st_bad;
    w_fsm_seq_nxt_state = seq_state_type_def'((w_raw & {LPARA_ST_W{~reg_st_bad}}) |
                                              ({LPARA_ST_W{reg_st_bad}} & ENUM_ST_SEQ_ABRT));
  end

  // The state change marker w_st_chg (entry actions use reg_first, which is 1 in the first clock
  // of a state) is formed in the next-state process from the stay terms.

  // Part 3, combinational: Moore outputs and entry pulses, each an AND-OR of the state flags.
  assign o_key_zeroize  = (w_in_idle & w_idle_zero) | (w_in_abrt & reg_first & reg_zero_act);
  assign o_key_load     = (w_in_key & reg_first) |
                          (w_in_rest & i_ctx_done & (PARA_CTX_MODE == 1));
  assign o_key_src      = reg_ksrc & ~(w_in_rest & (PARA_CTX_MODE == 1));
  assign o_key_restore  = w_in_rest & i_ctx_done & (PARA_CTX_MODE == 0);
  assign o_aes_zeroize  = (w_in_idle & w_idle_zero) | ((w_in_fin | w_in_abrt) & reg_first);
  // DES engine: the key copy and the usage count stay across messages, so no request at FIN.
  assign o_des_zeroize  = (w_in_idle & w_idle_zero) | (w_in_abrt & reg_first);
  assign o_out_flush    = (w_in_idle & w_idle_zero) | (w_in_abrt & reg_first);
  assign o_gh_zeroize   = (w_in_idle & w_idle_zero) | (w_in_abrt & reg_first & reg_zero_act);
  assign o_gh_clr       = (w_in_idle & w_idle_zero) |
                          (w_in_key & reg_first & (reg_pass != 2'd2)) | (w_in_abrt & reg_first);
  assign o_gh_pow_start = w_in_pow & reg_first;
  assign o_ctx_zeroize  = (w_in_idle & w_idle_zero) | (w_in_abrt & reg_first & reg_zero_act);
  assign o_ctx_save     = w_in_susp & reg_first;
  assign o_ctx_load     = w_in_rest & reg_first;

  // Zeroize command received while idle: cleared in place, reported, FSM stays in IDLE.
  assign w_idle_zero = (w_in_idle) & reg_zero_p;
  // Abort or suspend received while idle: nothing to stop, the command is acknowledged.
  assign w_idle_cmd  = (w_in_idle) & (reg_abort_p | reg_susp_p);

  // GHASH, tag, context and key connections that follow the registers.
  assign o_gh_load_y = ((w_in_key) & reg_first &
                        (reg_pass == 2'd2)) |
                       ((w_in_rest) & i_ctx_done);
  assign o_gh_y      = (w_in_rest) ?
                       i_ctx_img[LPARA_BLK_W-1:0] : reg_y_aad;
  assign o_gh_h      = reg_h;
  assign o_tag_ej0   = reg_ej0;
  assign o_tag_len   = reg_tlen;
  assign o_tag_exp   = reg_tag_exp;
  assign o_ctx_slot  = (i_cmd_valid & i_cmd[2]) ? i_cmd[1:0] : reg_slot;
  assign o_ctx_img   = w_img;
  assign o_key_ctx   = i_ctx_img[LPARA_SLOT_W-4*32-1 -: LPARA_KEY_W];
  assign o_cfg_clr   = reg_cfg_clr;
  assign w_slot_vld  = (PARA_CTX_MODE == 1) ? i_ctx_vld[0] : i_ctx_vld[reg_slot];

  // ------------------------------------------------------------------- errors and events

  // The six error sources of this clock. They are independent of each other, so the winner of the
  // error code is chosen in one step from the flags and not along a chain of compares.
  assign w_c_ctr   = i_aes_err_valid & (i_aes_err_code == 4'(LPARA_CORE_ERR_CTR));
  assign w_c_core  = i_aes_err_valid & (i_aes_err_code != 4'(LPARA_CORE_ERR_CTR));
  assign w_c_key   = (w_in_key) & i_key_err;
  assign w_c_len   = o_in_rd_en & i_fin_seg_err;
  assign w_c_proto = ((w_in_key) & reg_first & (reg_pass == 2'd2) & w_gcm & ~reg_vc_valid) |
                     ((w_in_rest) & reg_first & ~w_slot_vld) |
                     (w_nx_abrt & ~w_g1 & ~w_in_abrt);
  assign w_c_tag   = (w_in_tag) & reg_dec & ~i_tag_match;

  // New events and errors of this clock. The error code that is kept follows a fixed priority:
  // length, counter, key, protocol, core, tag (the order the code has always had: the length error
  // overwrites, key and protocol replace a core error, a tag error only fills an empty code).
  always_comb begin : p_com_err
    w_evt_new                 = '0;
    w_err_new                 = ENUM_ERR_NONE;
    w_evt_new[LPARA_EVT_CEXH] = w_c_ctr;
    w_evt_new[LPARA_EVT_PERR] = w_c_core | w_c_proto;
    w_evt_new[LPARA_EVT_KERR] = w_c_key;
    w_evt_new[LPARA_EVT_LERR] = w_c_len;
    w_evt_new[LPARA_EVT_TAGF] = w_c_tag;
    w_fatal_new               = i_aes_err_valid | w_c_key | w_c_len | w_c_proto;
    w_err_core_new            = w_c_core ? i_aes_err_code : 4'd0;
    casez ({w_c_len, w_c_ctr, w_c_key, w_c_proto, w_c_core, w_c_tag})
      6'b1?????: w_err_new = ENUM_ERR_LEN;
      6'b01????: w_err_new = ENUM_ERR_CTR;
      6'b001???: w_err_new = ENUM_ERR_KEY;
      6'b0001??: w_err_new = ENUM_ERR_PROTO;
      6'b00001?: w_err_new = ENUM_ERR_CORE;
      6'b000001: w_err_new = ENUM_ERR_TAG;
      default:   w_err_new = ENUM_ERR_NONE;
    endcase
    // DONE leaves in the last report of the message, when the sequencer is back in IDLE (phase,
    // busy and tag are then final and no later report changes them, DEC-036).
    if ((w_in_idle) && reg_done_p)
      w_evt_new[LPARA_EVT_DONE] = 1'b1;
    // A resume is reported at once; a suspend leaves in the last report of the message, when the
    // sequencer is back in IDLE and busy is 0 (DEC-039).
    if ((w_in_rest) && i_ctx_done)
      w_evt_new[LPARA_EVT_CSWD] = 1'b1;
    if ((w_in_idle) && reg_cswd_p)
      w_evt_new[LPARA_EVT_CSWD] = 1'b1;
  end

  assign w_new_evt_any = |w_evt_new;

  // ------------------------------------------------------------------- status report

  // Status bundle of CDC-002.
  assign o_sts = {reg_msg_end, reg_suspended, reg_resumed, reg_cmd_ack, reg_tag_ok, reg_ver_ok,
                  reg_zeroized, i_key_ld, reg_evt, reg_err_code, reg_err_core,
                  w_seq_phase, i_ctx_vld, reg_failcnt, reg_des_fl,
                  {reg_aad_d3, reg_aad_d2[7:0], reg_aad_d1[7:0], reg_aad_d0[7:0]},
                  {reg_dat_d3, reg_dat_d2[7:0], reg_dat_d1[7:0], reg_dat_d0[7:0]}, w_aad_val, w_dat_val,
                  reg_tag};
  // The report leaves only when the counters and the consumed-bytes pipeline have settled, so every
  // value of the bundle belongs to the same clock (DEC-052, item C2).
  assign w_sts_stable = ~reg_busy_d1 & ~reg_busy_d2 & ~reg_busy_d3 & ~reg_busy_d4 & w_aad_settled &
                        w_dat_settled;
  assign o_sts_send   = reg_dirty & i_sts_idle & w_sts_stable & w_early_ok;

  // ------------------------------------------------------------------- registers

  // Commands, the fatal flag and the entry marker.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_ctl
    if (!i_rst_n_core) begin
      reg_abort_p  <= 1'b0;
      reg_zero_p   <= 1'b0;
      reg_susp_p   <= 1'b0;
      reg_zero_act <= 1'b0;
      reg_fatal    <= 1'b0;
      reg_first    <= 1'b1;
      reg_cfg_clr  <= 1'b0;
    end else begin
      reg_first   <= w_st_chg;
      reg_cfg_clr <= w_st_chg & ((w_nx_su_cfg) |
                                 (w_nx_py_cfg) |
                                 (w_nx_pow) |
                                 (w_nx_abrt) |
                                 (w_nx_fin));
      // Pending commands are consumed by ABRT, by the zeroize in IDLE, and by FIN.
      if (w_cmd_abort)
        reg_abort_p <= 1'b1;
      else if ((w_in_abrt) ||
               (w_in_idle))
        reg_abort_p <= 1'b0;
      // A zeroize that arrives after the ABRT state has started (reg_zero_act = 0) is kept until
      // the sequencer is idle and carried out there (DEC-038).
      if (w_cmd_zero)
        reg_zero_p <= 1'b1;
      else if (((w_in_abrt) && reg_zero_act) || w_idle_zero)
        reg_zero_p <= 1'b0;
      if (w_cmd_susp)
        reg_susp_p <= 1'b1;
      else if ((w_in_susp) ||
               (w_in_fin) ||
               (w_in_idle))
        reg_susp_p <= 1'b0;
      if ((~w_in_abrt) && (w_nx_abrt))
        reg_zero_act <= reg_zero_p | w_cmd_zero;
      if ((w_in_abrt) ||
          (w_in_idle))
        reg_fatal <= 1'b0;
      else if (w_fatal_new)
        reg_fatal <= 1'b1;
    end
  end

  // Message configuration: start bundles load everything; resume bundles keep the key and
  // expected tag for the export mode, the rest comes from the context image.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cfg
    if (!i_rst_n_core) begin
      reg_mode    <= ENUM_MODE_ECB;
      reg_dec     <= 1'b0;
      reg_ksize   <= 1'b0;
      reg_ksrc    <= 1'b0;
      reg_pass    <= '0;
      reg_tlen    <= '0;
      reg_cfb     <= '0;
      reg_slot    <= '0;
      reg_iv      <= '0;
      reg_tag_exp <= '0;
      reg_dc      <= '0;
      reg_dko     <= 1'b0;
      reg_knew    <= 1'b0;
    end else if ((w_in_idle) && i_cfg_valid) begin
      reg_mode    <= mode_type_def'(w_b_mode);
      reg_dec     <= w_b_dec;
      reg_ksize   <= w_b_ksize;
      reg_ksrc    <= w_b_ksrc;
      reg_pass    <= w_b_pass;
      reg_tlen    <= w_b_tlen;
      reg_cfb     <= w_b_cfb;
      reg_slot    <= w_b_slot;
      reg_iv      <= w_b_iv;
      reg_tag_exp <= w_b_tag;
      reg_dc      <= (PARA_DES_ENG_EN == 1) ? w_b_dc : 2'd0;
      reg_dko     <= (PARA_DES_ENG_EN == 1) & w_b_dko;
      reg_knew    <= (PARA_DES_ENG_EN == 1) & w_b_knew;
    end else if ((w_in_rest) && i_ctx_done) begin
      reg_dc    <= 2'd0;
      reg_mode  <= ENUM_MODE_GCM;
      reg_ksize <= i_ctx_img[20*32];
      reg_tlen  <= i_ctx_img[20*32+1 +: 3];
      reg_pass  <= i_ctx_img[20*32+4 +: 2];
      reg_dec   <= i_ctx_img[20*32+6];
      reg_iv    <= {i_ctx_img[12*32 +: LPARA_IV_W], LPARA_CTR_W'(0)};
      if (PARA_CTX_MODE == 0)
        reg_tag_exp <= i_ctx_img[29*32 +: LPARA_BLK_W];
    end
  end

  // GCM values: H and E(K,J0) from the setup message or the context; the verified context of
  // policy A; tag results.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_gcm
    if (!i_rst_n_core) begin
      reg_h        <= '0;
      reg_ej0      <= '0;
      reg_y_aad    <= '0;
      reg_vc_valid <= 1'b0;
      reg_ver_ok   <= 1'b0;
      reg_tag_ok   <= 1'b0;
      reg_tag      <= '0;
      reg_failcnt  <= '0;
    end else begin
      if (w_idle_zero || ((w_in_abrt) && reg_first &&
                          reg_zero_act)) begin
        reg_h        <= '0;
        reg_ej0      <= '0;
        reg_y_aad    <= '0;
        reg_vc_valid <= 1'b0;
        reg_ver_ok   <= 1'b0;
        reg_tag      <= '0;
      end
      if ((w_in_idle) && i_cfg_valid && !w_b_op) begin
        reg_tag_ok <= 1'b0;
        reg_ver_ok <= 1'b0;
        if (w_b_knew || (w_b_pass != 2'd2))
          reg_vc_valid <= 1'b0;
      end
      if (w_su_out_fire) begin
        if (PARA_LANE_NUM > 1) begin
          reg_h   <= i_aes_out_data[LPARA_BLK_W-1:0];
          reg_ej0 <= i_aes_out_data[(PARA_LANE_NUM > 1 ? 1 : 0)*LPARA_BLK_W +: LPARA_BLK_W];
        end else if (reg_su_rcv == 2'd0) begin
          reg_h <= i_aes_out_data[LPARA_BLK_W-1:0];
        end else begin
          reg_ej0 <= i_aes_out_data[LPARA_BLK_W-1:0];
        end
      end
      if ((w_in_rest) && i_ctx_done) begin
        reg_h   <= i_ctx_img[4*32 +: LPARA_BLK_W];
        reg_ej0 <= i_ctx_img[8*32 +: LPARA_BLK_W];
      end
      if ((w_in_aad) && w_feed_pass1 &&
          (w_nx_pay))
        reg_y_aad <= i_gh_y;
      if (w_in_tag) begin
        reg_tag    <= i_tag;
        reg_tag_ok <= reg_dec & i_tag_match;
        if (reg_dec && !i_tag_match)
          reg_failcnt <= w_fail_sat ? reg_failcnt : {w_fail_nxt, w_fail_lo};
        if (w_feed_pass1) begin
          reg_ver_ok   <= i_tag_match;
          reg_vc_valid <= i_tag_match;
        end else if (reg_pass == 2'd2) begin
          reg_vc_valid <= 1'b0;
        end
      end
    end
  end

  // Remaining byte counts: AAD, payload in and payload out, each in four 8-bit parts with exact
  // flags (DEC-052, item C2). A message start or a context restore loads them; a take decrements.
  assign w_start_ld = (w_in_idle) & i_cfg_valid & ~w_b_op;
  assign w_rest_ld  = (w_in_rest) & i_ctx_done;

  m_aesgcm_cnt_dn u_cnt_aad (
    .i_clk_cnt  (i_clk_core),
    .i_rst_n_cnt(i_rst_n_core),
    .i_load     (w_start_ld | w_rest_ld),
    .i_load_val (w_rest_ld ? i_ctx_img[16*32 +: 32] : w_b_aad),
    .i_dec_en   (w_aad_take),
    .i_dec_val  (i_fin_bytes),
    .i_dec_alt_val(8'd0),
    .i_dec_alt_sel(1'b0),
    .o_lo       (w_aad_lo),
    .o_bit8     (),
    .o_big      (w_aad_big),
    .o_ge512    (),
    .o_zero     (w_aad_zero),
    .o_settled  (w_aad_settled),
    .o_val      (w_aad_val)
  );

  m_aesgcm_cnt_dn u_cnt_dat (
    .i_clk_cnt  (i_clk_core),
    .i_rst_n_cnt(i_rst_n_core),
    .i_load     (w_start_ld | w_rest_ld),
    .i_load_val (w_rest_ld ? i_ctx_img[17*32 +: 32] : w_b_dat),
    .i_dec_en   (w_p1_take | w_in_fire),
    .i_dec_val  (i_fin_bytes),
    .i_dec_alt_val(8'd0),
    .i_dec_alt_sel(1'b0),
    .o_lo       (w_dat_lo),
    .o_bit8     (),
    .o_big      (w_dat_big),
    .o_ge512    (),
    .o_zero     (w_dat_zero),
    .o_settled  (w_dat_settled),
    .o_val      (w_dat_val)
  );

  m_aesgcm_cnt_dn u_cnt_out (
    .i_clk_cnt  (i_clk_core),
    .i_rst_n_cnt(i_rst_n_core),
    .i_load     (w_start_ld | w_rest_ld),
    .i_load_val (w_rest_ld ? i_ctx_img[17*32 +: 32] : w_b_dat),
    .i_dec_en   (w_out_fire),
    .i_dec_val  (i_fout_bytes),
    .i_dec_alt_val(8'd0),
    .i_dec_alt_sel(1'b0),
    .o_lo       (w_out_lo),
    .o_bit8     (),
    .o_big      (w_out_big),
    .o_ge512    (),
    .o_zero     (w_out_zero),
    .o_settled  (),
    .o_val      ()
  );

  // Busy: a load or a take in this clock, or a borrow still travelling in a counter. The history of
  // the last two clocks tells that the totals, the counters and the registered differences below
  // are all from the same state.
  assign w_cnt_busy = w_start_ld | w_rest_ld | w_aad_take | w_p1_take | w_in_fire |
                      ~w_aad_settled | ~w_dat_settled;

  // Bytes consumed so far, total minus remaining, in four registered 8-bit steps: every step takes
  // the borrow of the step below from the previous clock, so the difference is exact after four
  // clocks without a change (the busy history of four clocks covers it).
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_done
    if (!i_rst_n_core) begin
      reg_busy_d1 <= 1'b0;
      reg_busy_d2 <= 1'b0;
      reg_busy_d3 <= 1'b0;
      reg_busy_d4 <= 1'b0;
      reg_aad_d0  <= '0;
      reg_aad_d1  <= '0;
      reg_aad_d2  <= '0;
      reg_aad_d3  <= '0;
      reg_dat_d0  <= '0;
      reg_dat_d1  <= '0;
      reg_dat_d2  <= '0;
      reg_dat_d3  <= '0;
    end else begin
      reg_busy_d1 <= w_cnt_busy;
      reg_busy_d2 <= reg_busy_d1;
      reg_busy_d3 <= reg_busy_d2;
      reg_busy_d4 <= reg_busy_d3;
      reg_aad_d0  <= {1'b0, reg_aad_tot[7:0]} - {1'b0, w_aad_val[7:0]};
      reg_aad_d1  <= {1'b0, reg_aad_tot[15:8]} - {1'b0, w_aad_val[15:8]} - 9'(reg_aad_d0[8]);
      reg_aad_d2  <= {1'b0, reg_aad_tot[23:16]} - {1'b0, w_aad_val[23:16]} - 9'(reg_aad_d1[8]);
      reg_aad_d3  <= reg_aad_tot[31:24] - w_aad_val[31:24] - 8'(reg_aad_d2[8]);
      reg_dat_d0  <= {1'b0, reg_dat_tot[7:0]} - {1'b0, w_dat_val[7:0]};
      reg_dat_d1  <= {1'b0, reg_dat_tot[15:8]} - {1'b0, w_dat_val[15:8]} - 9'(reg_dat_d0[8]);
      reg_dat_d2  <= {1'b0, reg_dat_tot[23:16]} - {1'b0, w_dat_val[23:16]} - 9'(reg_dat_d1[8]);
      reg_dat_d3  <= reg_dat_tot[31:24] - w_dat_val[31:24] - 8'(reg_dat_d2[8]);
    end
  end

  // Block counter: the low byte adds the blocks of the entry, a carry out of it adds one to the
  // upper field. The upper field is incremented with the all-ones flags of its four-bit groups,
  // which are registered (the field changes at most once in 64 clocks, so the flags are always
  // current), so the carry has no long chain to run through.
  assign w_ctr_lo = {1'b0, reg_ctr[7:0]} + 9'(i_fin_cnt);

  always_comb begin : p_com_ctr_hi
    logic w_below;
    logic w_low_ones;
    w_low_ones   = 1'b1;
    w_ctr_hi_nxt = reg_ctr[LPARA_CTR_W-1:8];
    w_below      = w_ctr_lo[8];
    for (int grp = 0; grp < LPARA_CTR_HW_W; grp++) begin
      w_low_ones = 1'b1;
      for (int pos = 0; pos < 4; pos++) begin
        if ((4 * grp + pos) < (LPARA_CTR_W - 8)) begin
          if (w_below & w_low_ones)
            w_ctr_hi_nxt[4*grp+pos] = ~reg_ctr[8+4*grp+pos];
          w_low_ones = w_low_ones & reg_ctr[8+4*grp+pos];
        end
      end
      w_below = w_below & reg_ctr_grp[grp];
    end
  end

  // All-ones flag of every four-bit group of the upper counter field.
  always_comb begin : p_com_ctr_grp
    logic w_grp_ones;
    w_grp_ones    = 1'b1;
    w_ctr_grp_nxt = '0;
    for (int grp = 0; grp < LPARA_CTR_HW_W; grp++) begin
      w_grp_ones = 1'b1;
      for (int pos = 0; pos < 4; pos++) begin
        if ((4 * grp + pos) < (LPARA_CTR_W - 8))
          w_grp_ones = w_grp_ones & reg_ctr[8+4*grp+pos];
      end
      w_ctr_grp_nxt[grp] = w_grp_ones;
    end
  end

  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_ctr_grp
    if (!i_rst_n_core)
      reg_ctr_grp <= '0;
    else
      reg_ctr_grp <= w_ctr_grp_nxt;
  end

  // Byte, counter and batch accounting.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cnt
    if (!i_rst_n_core) begin
      reg_aad_tot  <= '0;
      reg_dat_tot  <= '0;
      reg_ctr      <= '0;
      reg_outst    <= '0;
      reg_su_sent  <= '0;
      reg_su_rcv   <= '0;
      reg_len_sent <= 1'b0;
      reg_zdone    <= 1'b0;
    end else begin
      if ((w_in_idle) && i_cfg_valid && !w_b_op) begin
        // Pass 2 carries no AAD; its length block uses len(A) of the verified pass 1.
        if (w_b_pass != 2'd2)
          reg_aad_tot <= w_b_aad;
        reg_dat_tot <= w_b_dat;
        reg_ctr     <= LPARA_CTR_W'(2);
      end
      if ((w_in_rest) && i_ctx_done) begin
        reg_ctr     <= i_ctx_img[15*32 +: 32];
        reg_aad_tot <= i_ctx_img[18*32 +: 32];
        reg_dat_tot <= i_ctx_img[19*32 +: 32];
      end
      if (w_p1_take || w_in_fire)
        reg_ctr     <= {w_ctr_hi_nxt, w_ctr_lo[7:0]};
      casez ({w_in_fire, w_out_fire})
        2'b10:   reg_outst <= reg_outst + LPARA_OUTST_W'(1);
        2'b01:   reg_outst <= reg_outst - LPARA_OUTST_W'(1);
        default: reg_outst <= reg_outst;
      endcase
      if (w_in_abrt)
        reg_outst <= '0;
      if (~w_in_su_run) begin
        reg_su_sent <= '0;
        reg_su_rcv  <= '0;
      end else begin
        if (w_su_in_fire)
          reg_su_sent <= (PARA_LANE_NUM > 1) ? 2'd2 : (reg_su_sent + 2'd1);
        if (w_su_out_fire)
          reg_su_rcv <= (PARA_LANE_NUM > 1) ? 2'd2 : (reg_su_rcv + 2'd1);
      end
      if (~w_in_len)
        reg_len_sent <= 1'b0;
      else if (w_gh_fire)
        reg_len_sent <= 1'b1;
      if (~w_in_abrt)
        reg_zdone <= 1'b0;
      else if (i_aes_zeroize_done)
        reg_zdone <= 1'b1;
    end
  end

  // Failed-tag counter plus one, saturating at 0xFFFFFFFF (REQ-SEC-005): the low byte adds one, a
  // carry out of it increments the upper 24 bits through the registered all-ones flags of their
  // six four-bit groups. A failed tag is counted once per message, in the one clock of the TAG
  // state, so the counter changes at most once in ten clocks and the flags are always current.
  assign w_fail_lo = reg_failcnt[7:0] + 8'd1;

  always_comb begin : p_com_fail_nxt
    logic w_below;
    logic w_low_ones;
    w_low_ones = 1'b1;
    w_below    = &reg_failcnt[7:0];
    w_fail_nxt = reg_failcnt[31:8];
    for (int grp = 0; grp < 6; grp++) begin
      w_low_ones = 1'b1;
      for (int pos = 0; pos < 4; pos++) begin
        w_fail_nxt[4*grp+pos] = reg_failcnt[8+4*grp+pos] ^ (w_below & w_low_ones);
        w_low_ones            = w_low_ones & reg_failcnt[8+4*grp+pos];
      end
      w_below = w_below & reg_fail_grp[grp];
    end
    w_fail_sat = w_below;
  end

  // All-ones flag of every four-bit group of the upper 24 bits, one clock behind the counter.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_fail_grp
    if (!i_rst_n_core) begin
      reg_fail_grp <= '0;
    end else begin
      for (int grp = 0; grp < 6; grp++)
        reg_fail_grp[grp] <= &reg_failcnt[8+4*grp +: 4];
    end
  end

  // Report values: events and one-shot flags are sticky until a report carries them; error
  // code keeps the first error of a message; the report is marked dirty on every change.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_report
    if (!i_rst_n_core) begin
      reg_evt       <= '0;
      reg_err_code  <= ENUM_ERR_NONE;
      reg_err_core  <= '0;
      reg_zeroized  <= 1'b0;
      reg_msg_end   <= 1'b0;
      reg_suspended <= 1'b0;
      reg_resumed   <= 1'b0;
      reg_cmd_ack   <= 1'b0;
      reg_cmd_seen  <= 1'b0;
      reg_dirty     <= 1'b0;
    end else begin
      if (o_sts_send) begin
        reg_evt       <= w_evt_new;
        reg_msg_end   <= 1'b0;
        reg_suspended <= 1'b0;
        reg_resumed   <= 1'b0;
        reg_cmd_ack   <= 1'b0;
      end else begin
        reg_evt <= reg_evt | w_evt_new;
      end
      if ((w_in_idle) && i_cfg_valid) begin
        reg_err_code <= ENUM_ERR_NONE;
        reg_err_core <= '0;
        reg_zeroized <= 1'b0;
      end else if ((reg_err_code == ENUM_ERR_NONE) && (w_err_new != ENUM_ERR_NONE)) begin
        reg_err_code <= w_err_new;
        reg_err_core <= w_err_core_new;
      end
      if (w_idle_zero || ((w_in_abrt) &&
                          (w_nx_fin) && reg_zero_act))
        reg_zeroized <= 1'b1;
      if ((w_in_fin) && reg_first)
        reg_msg_end <= 1'b1;
      if ((w_in_susp) && i_ctx_done)
        reg_suspended <= 1'b1;
      if ((w_in_rest) && i_ctx_done)
        reg_resumed <= 1'b1;
      // Commands are acknowledged when they have been carried out (FIN) or found nothing to do.
      if (w_cmd_abort || w_cmd_zero || w_cmd_susp)
        reg_cmd_seen <= 1'b1;
      else if (o_sts_send && reg_cmd_ack)
        reg_cmd_seen <= 1'b0;
      if (w_idle_zero || w_idle_cmd ||
          ((w_in_fin) && reg_first && reg_cmd_seen))
        reg_cmd_ack <= 1'b1;
      // A slot operation that ends while the sequencer is idle is a free: its result (the slot
      // valid flags) is reported when it ends, after the acknowledge of the command (DEC-030).
      if (w_st_chg || w_new_evt_any || w_idle_zero || w_idle_cmd || i_cmd_valid ||
          ((w_in_idle) && i_ctx_done))
        reg_dirty <= 1'b1;
      else if (o_sts_send)
        reg_dirty <= 1'b0;
    end
  end

  // The end of a message that was carried out (tag state, or payload end of a legacy mode) is
  // remembered until the sequencer is back in IDLE, which raises DONE.
  assign w_done_new = (w_in_idle) & i_cfg_valid;
  assign w_done_set = (w_in_tag) |
                      ((w_in_pay) & reg_pay_done & ~w_gcm);
  assign w_done_clr = (w_in_idle) & reg_done_p;

  assign w_cswd_set = (w_in_susp) & i_ctx_done;
  assign w_cswd_clr = (w_in_idle) & reg_cswd_p;

  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cswd_p
    if (!i_rst_n_core) begin
      reg_cswd_p <= 1'b0;
    end else begin
      casez ({w_cswd_clr, w_cswd_set})
        2'b1?:   reg_cswd_p <= 1'b0;
        2'b01:   reg_cswd_p <= 1'b1;
        default: reg_cswd_p <= reg_cswd_p;
      endcase
    end
  end

  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_done_p
    if (!i_rst_n_core) begin
      reg_done_p <= 1'b0;
    end else begin
      casez ({w_done_new, w_done_set, w_done_clr})
        3'b1??:  reg_done_p <= 1'b0;
        3'b01?:  reg_done_p <= 1'b1;
        3'b001:  reg_done_p <= 1'b0;
        default: reg_done_p <= reg_done_p;
      endcase
    end
  end

endmodule
