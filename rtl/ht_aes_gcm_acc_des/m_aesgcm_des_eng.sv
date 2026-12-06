/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : Control of the DES engine, FSM des of spec 10.1 (states IDLE, KS, WAIT, LOAD,
 *                RND, FIN,
 *                EMIT, ERR, ZERO; global override G1 zeroize from every state except ZERO) and the
 *                batch handshake of spec 6.2.3 and 6.3.2. It takes the configuration, starts the
 *                precomputation of the round keys (PARA_DES_KS_MODE = 1, 16 clocks per distinct
 *                key),
 *                accepts one entry into the input buffer whenever that buffer is free, steps
 *                through the
 *                blocks of the entry (LOAD 1 clock, RND 16 x stages / PARA_DES_RND_CLK clocks, FIN
 *                1 clock),
 *                offers the result entry until it is taken, reports counter exhaustion and clears
 *                the
 *                engine at zeroize. The input buffer is freed when the last block of its entry is
 *                loaded, so the next entry arrives while the last block is processed and while a
 *                result waits (WF-107). All outputs to the datapath blocks are pulses or counters
 *                of
 *                this module; no key or data passes through it.
 * Decisions    : DEC-054, DEC-058, DEC-060, DEC-071 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_eng #(
  // Parameter Description: 1 builds the Triple DES three-stage sequence.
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
  localparam logic [31:0] LPARA_ERR_CTR = 3,
  localparam logic [31:0] LPARA_MODE_CTR = 4,
  localparam logic [31:0] LPARA_ST_W = 9,
  localparam logic [31:0] LPARA_STG_LAST = 2,
  localparam logic [31:0] LPARA_KS_DES = 15,
  localparam logic [31:0] LPARA_KS_TKO = 31,
  localparam logic [31:0] LPARA_KS_TDES = 47
) (
  // Clock and reset (CORE domain)
  input  wire        i_clk_core,
  input  wire        i_rst_n_core,

  // Batch handshake of the engine (spec 6.2.3)
  input  wire        i_cfg_valid,
  output logic       o_cfg_ready,
  input  wire        i_cfg_cipher,
  input  wire        i_cfg_tdes_ko,
  input  wire  [2:0] i_cfg_mode,
  input  wire        i_cfg_decipher,
  input  wire        i_batch_valid,
  output logic       o_batch_ready,
  output logic       o_batch_valid,
  input  wire        i_batch_ready,
  output logic       o_err_valid,
  input  wire        i_err_ready,
  output logic [3:0] o_err_code,
  input  wire        i_zeroize_req,
  output logic       o_zeroize_done,

  // Status of the datapath blocks
  input  wire        i_cfg_hit,
  input  wire        i_ctr_wrap,
  input  wire  [2:0] i_in_last_idx,
  input  wire  [2:0] i_cur_last_idx,
  input  wire        i_out_last,

  // Control of the datapath blocks
  output logic       o_cfg_ld,
  output logic       o_dec_eff,
  output logic       o_zero,
  output logic       o_clr,
  output logic       o_out_clr,
  output logic       o_ent_ld,
  output logic [2:0] o_blk_idx,
  output logic       o_ld_blk,
  output logic       o_fin_blk,
  output logic       o_step,
  output logic       o_swap,
  output logic       o_stg_last,
  output logic [1:0] o_stage,
  output logic [3:0] o_rnd,
  output logic [1:0] o_nxt_stage,
  output logic [3:0] o_nxt_rnd,
  output logic       o_ks_run,
  output logic [5:0] o_ks_cnt,
  output logic       o_ks_fin,
  output logic       o_chk_en,
  output logic       o_first_blk
);

  // FSM des states, one-hot (spec 10.1).
  typedef enum logic [8:0] {
    ENUM_ST_DES_IDLE = 9'h001,
    ENUM_ST_DES_KS   = 9'h002,
    ENUM_ST_DES_WAIT = 9'h004,
    ENUM_ST_DES_LOAD = 9'h008,
    ENUM_ST_DES_RND  = 9'h010,
    ENUM_ST_DES_FIN  = 9'h020,
    ENUM_ST_DES_EMIT = 9'h040,
    ENUM_ST_DES_ERR  = 9'h080,
    ENUM_ST_DES_ZERO = 9'h100
  } des_state_type_def;

  // Internal signal declarations
  des_state_type_def        reg_fsm_des_current_state;
  des_state_type_def        w_fsm_des_nxt_state;
  logic                     reg_st_bad;
  logic                     w_in_idle;
  logic                     w_in_ks;
  logic                     w_in_wait;
  logic                     w_in_load;
  logic                     w_in_rnd;
  logic                     w_in_fin;
  logic                     w_in_emit;
  logic                     w_in_err;
  logic                     w_in_zero;
  logic                     w_cfg_fire;
  logic                     w_zero_req;
  logic                     w_rnd_last;
  logic                     w_last_stage;
  logic                     w_more_blk;
  logic                     w_ks_last;
  logic [5:0]               w_ks_last_cnt;
  logic [3:0]               w_rnd_nxt;
  logic [1:0]               w_stg_nxt;
  logic                     reg_tdes;
  logic                     reg_ko;
  logic                     reg_ibuf_full;
  logic                     reg_first_blk;
  logic                     reg_zreq;
  logic                     reg_err_ack;
  logic [1:0]               reg_stage;
  logic [3:0]               reg_rnd;
  logic [2:0]               reg_blk;
  logic [5:0]               reg_ks_cnt;

  // ------------------------------------------------------------------- state flags

  assign w_in_idle = |(reg_fsm_des_current_state & ENUM_ST_DES_IDLE);
  assign w_in_ks   = |(reg_fsm_des_current_state & ENUM_ST_DES_KS);
  assign w_in_wait = |(reg_fsm_des_current_state & ENUM_ST_DES_WAIT);
  assign w_in_load = |(reg_fsm_des_current_state & ENUM_ST_DES_LOAD);
  assign w_in_rnd  = |(reg_fsm_des_current_state & ENUM_ST_DES_RND);
  assign w_in_fin  = |(reg_fsm_des_current_state & ENUM_ST_DES_FIN);
  assign w_in_emit = |(reg_fsm_des_current_state & ENUM_ST_DES_EMIT);
  assign w_in_err  = |(reg_fsm_des_current_state & ENUM_ST_DES_ERR);
  assign w_in_zero = |(reg_fsm_des_current_state & ENUM_ST_DES_ZERO);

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

  // ------------------------------------------------------------------- handshake and controls

  assign w_cfg_fire    = w_in_idle & i_cfg_valid;
  assign w_zero_req    = i_zeroize_req & ~w_in_zero;
  assign o_cfg_ready   = w_in_idle;
  assign o_cfg_ld      = w_cfg_fire;
  assign o_dec_eff     = i_cfg_decipher & (i_cfg_mode != LPARA_MODE_CTR[2:0]);
  assign o_batch_ready = (w_in_ks | w_in_wait | w_in_load | w_in_rnd | w_in_fin | w_in_emit) &
                         ~reg_ibuf_full;
  assign o_ent_ld      = o_batch_ready & i_batch_valid;
  assign o_batch_valid = w_in_emit;
  assign o_err_valid   = w_in_err & ~reg_err_ack;
  assign o_err_code    = 4'(LPARA_ERR_CTR);
  assign o_zeroize_done = w_in_zero & reg_zreq;
  assign o_zero        = w_in_zero;
  assign o_out_clr     = w_in_emit & i_batch_ready;
  assign o_clr         = w_in_emit & i_batch_ready & i_out_last;
  assign o_blk_idx     = reg_blk;
  assign o_ld_blk      = w_in_load;
  assign o_fin_blk     = w_in_fin;
  assign o_step        = w_in_rnd;
  assign o_stg_last    = w_in_rnd & w_rnd_last;
  assign o_swap        = w_in_rnd & w_rnd_last;
  assign o_stage       = reg_stage;
  assign o_rnd         = reg_rnd;
  assign o_ks_run      = w_in_ks;
  assign o_ks_cnt      = reg_ks_cnt;
  assign o_ks_fin      = w_in_ks & w_ks_last;
  assign o_chk_en      = w_in_rnd & reg_first_blk;
  assign o_first_blk   = reg_first_blk;

  // Round counter: one or two rounds per clock; the last step of a stage is round 15 or 14.
  assign w_rnd_last   = (PARA_DES_RND_CLK == 2) ? (reg_rnd == 4'hE) : (reg_rnd == 4'hF);
  assign w_rnd_nxt    = w_rnd_last ? 4'h0 : (reg_rnd + 4'(PARA_DES_RND_CLK));
  assign w_last_stage = reg_tdes ? (reg_stage == 2'(LPARA_STG_LAST)) : 1'b1;
  assign w_stg_nxt    = w_rnd_last ? (w_last_stage ? 2'd0 : (reg_stage + 2'd1)) : reg_stage;

  // Address of the next step for the key unit: stage 0 round 0 in LOAD, the following step in RND.
  assign o_nxt_stage  = w_in_rnd ? w_stg_nxt : 2'd0;
  assign o_nxt_rnd    = w_in_rnd ? w_rnd_nxt : 4'd0;

  // More blocks in the entry under work: the block index is below the index of the last block.
  assign w_more_blk   = (reg_blk != i_cur_last_idx);

  // Precomputation length: 16 clocks per distinct key (1, 2 or 3).
  assign w_ks_last_cnt = reg_tdes ? (reg_ko ? 6'(LPARA_KS_TKO) : 6'(LPARA_KS_TDES)) : 6'(LPARA_KS_DES);
  assign w_ks_last     = (reg_ks_cnt == w_ks_last_cnt);

  // ------------------------------------------------------------------- FSM des

  // Part 1, sequential: current state, reset to IDLE.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_fsm_des
    if (!i_rst_n_core)
      reg_fsm_des_current_state <= ENUM_ST_DES_IDLE;
    else
      reg_fsm_des_current_state <= w_fsm_des_nxt_state;
  end

  // Invalid encoding seen from the state register; the next state is then ZERO (recovery).
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_st_bad
    if (!i_rst_n_core)
      reg_st_bad <= 1'b0;
    else
      reg_st_bad <= f_not_onehot(reg_fsm_des_current_state);
  end

  // Part 2, combinational: transitions of the table of spec 10.1; G1 (zeroize) has the highest
  // priority from every state except ZERO.
  always_comb begin : p_com_fsm_des_nxt
    logic w_nog1;
    logic w_t_idle;
    logic w_t_ks;
    logic w_t_wait;
    logic w_t_load;
    logic w_t_rnd;
    logic w_t_fin;
    logic w_t_emit;
    logic w_t_err;
    logic w_t_zero;
    logic w_go_ks;
    logic [LPARA_ST_W-1:0] w_raw;
    w_nog1   = ~w_zero_req & ~reg_st_bad;
    w_go_ks  = (PARA_DES_KS_MODE == 1) & ~i_cfg_hit;
    w_t_idle = (w_in_idle & ~i_cfg_valid & w_nog1) | w_in_zero |
               (w_in_emit & w_nog1 & i_batch_ready & i_out_last);
    w_t_ks   = (w_in_idle & w_nog1 & i_cfg_valid & w_go_ks) | (w_in_ks & w_nog1 & ~w_ks_last);
    w_t_wait = (w_in_idle & w_nog1 & i_cfg_valid & ~w_go_ks) | (w_in_ks & w_nog1 & w_ks_last) |
               (w_in_wait & w_nog1 & ~reg_ibuf_full) |
               (w_in_emit & w_nog1 & i_batch_ready & ~i_out_last);
    w_t_load = (w_in_wait & w_nog1 & reg_ibuf_full) | (w_in_fin & w_nog1 & w_more_blk);
    w_t_rnd  = (w_in_load & w_nog1 & ~i_ctr_wrap) | (w_in_rnd & w_nog1 & ~(w_rnd_last & w_last_stage));
    w_t_fin  = w_in_rnd & w_nog1 & w_rnd_last & w_last_stage;
    w_t_emit = (w_in_fin & w_nog1 & ~w_more_blk) | (w_in_emit & w_nog1 & ~i_batch_ready);
    w_t_err  = (w_in_load & w_nog1 & i_ctr_wrap) | (w_in_err & w_nog1);
    w_t_zero = ~w_in_zero & ~w_nog1;
    w_raw    = ({LPARA_ST_W{w_t_idle}} & ENUM_ST_DES_IDLE) | ({LPARA_ST_W{w_t_ks}}   & ENUM_ST_DES_KS)   |
               ({LPARA_ST_W{w_t_wait}} & ENUM_ST_DES_WAIT) | ({LPARA_ST_W{w_t_load}} & ENUM_ST_DES_LOAD) |
               ({LPARA_ST_W{w_t_rnd}}  & ENUM_ST_DES_RND)  | ({LPARA_ST_W{w_t_fin}}  & ENUM_ST_DES_FIN)  |
               ({LPARA_ST_W{w_t_emit}} & ENUM_ST_DES_EMIT) | ({LPARA_ST_W{w_t_err}}  & ENUM_ST_DES_ERR)  |
               ({LPARA_ST_W{w_t_zero}} & ENUM_ST_DES_ZERO);
    w_fsm_des_nxt_state = des_state_type_def'(w_raw);
  end

  // ------------------------------------------------------------------- registers

  // Message flags: cipher kind, input buffer, first block, error acknowledge, zeroize cause.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_flags
    if (!i_rst_n_core) begin
      reg_tdes      <= 1'b0;
      reg_ko        <= 1'b0;
      reg_ibuf_full <= 1'b0;
      reg_first_blk <= 1'b0;
      reg_err_ack   <= 1'b0;
      reg_zreq      <= 1'b0;
    end else begin
      if (w_cfg_fire) begin
        reg_tdes      <= i_cfg_cipher & (PARA_TDES_EN == 1);
        reg_ko        <= i_cfg_tdes_ko & i_cfg_cipher & (PARA_TDES_EN == 1);
        reg_first_blk <= 1'b1;
      end else if (w_in_fin) begin
        reg_first_blk <= 1'b0;
      end
      casez ({w_in_zero | o_clr, o_ent_ld, (w_in_load & (reg_blk == i_in_last_idx))})
        3'b1??:  reg_ibuf_full <= 1'b0;
        3'b01?:  reg_ibuf_full <= 1'b1;
        3'b001:  reg_ibuf_full <= 1'b0;
        default: reg_ibuf_full <= reg_ibuf_full;
      endcase
      if (~w_in_err)
        reg_err_ack <= 1'b0;
      else if (i_err_ready & o_err_valid)
        reg_err_ack <= 1'b1;
      if (w_zero_req)
        reg_zreq <= 1'b1;
      else if (w_in_zero)
        reg_zreq <= 1'b0;
    end
  end

  // Round, stage, block and precomputation counters.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_cnt
    if (!i_rst_n_core) begin
      reg_stage  <= '0;
      reg_rnd    <= '0;
      reg_blk    <= '0;
      reg_ks_cnt <= '0;
    end else begin
      if (w_in_load) begin
        reg_stage <= '0;
        reg_rnd   <= '0;
      end else if (w_in_rnd) begin
        reg_stage <= w_stg_nxt;
        reg_rnd   <= w_rnd_nxt;
      end
      casez ({w_in_zero | w_cfg_fire, w_in_fin, w_more_blk})
        3'b1??:  reg_blk <= '0;
        3'b011:  reg_blk <= reg_blk + 3'd1;
        3'b010:  reg_blk <= '0;
        default: reg_blk <= reg_blk;
      endcase
      casez ({w_cfg_fire | w_in_zero, w_in_ks})
        2'b1?:   reg_ks_cnt <= '0;
        2'b01:   reg_ks_cnt <= reg_ks_cnt + 6'd1;
        default: reg_ks_cnt <= reg_ks_cnt;
      endcase
    end
  end

endmodule
