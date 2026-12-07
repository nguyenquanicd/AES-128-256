/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-07
 * Description  : BUS-domain glue of the DES option (spec 5.1, 6.4, 11.3): it holds nothing of the
 *                message. It turns the key-check flags and the two arrival pulses of the base
 *                wrapper into the hardware loads of the raw events KEY_WEAK (kwk), KEY_DEGEN (kdg)
 *                and KEY_LIMIT (klim) of des_irq_raw, adds the rising edges of des_irq_inj, forms
 *                the masked status des_irq_sts, registers the level interrupt o_int_des and
 *                forwards des_cfg.cipher and des_cfg.tdes_ko to the base wrapper. The flags of
 *                des_sts are the flags of the base wrapper.
 *                KEY_WEAK: early bundle with wk_k1, wk_k2 or wk_k3. KEY_DEGEN: early bundle with
 *                kdeg. KEY_LIMIT: status bundle with klim. The status bundle repeats bits 3:0 of
 *                the early bundle and raises no second KEY_WEAK or KEY_DEGEN event.
 * Decisions    : DEC-062, DEC-071 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_bus (
  // Clock and reset (BUS domain)
  input  wire        i_clk_bus,
  input  wire        i_rst_n_bus,

  // Key-check flags and arrival pulses of the base wrapper (IF-010)
  input  wire  [4:0] i_des_flags,
  input  wire        i_des_early_vld,
  input  wire        i_des_sts_vld,

  // Forwarding of des_cfg to the base wrapper
  input  wire  [1:0] i_cfg_cipher,
  input  wire        i_cfg_tdes_ko,
  output logic [1:0] o_des_cipher,
  output logic       o_des_tdes_ko,

  // Raw events (hardware loads), enables, injections and masked status
  input  wire        i_irq_en_klim,
  input  wire        i_irq_en_kdg,
  input  wire        i_irq_en_kwk,
  input  wire        i_irq_inj_klim,
  input  wire        i_irq_inj_kdg,
  input  wire        i_irq_inj_kwk,
  input  wire        i_irq_raw_klim,
  input  wire        i_irq_raw_kdg,
  input  wire        i_irq_raw_kwk,
  output logic       o_hw_we_klim,
  output logic       o_hw_we_kdg,
  output logic       o_hw_we_kwk,
  output logic       o_hw_wdata_klim,
  output logic       o_hw_wdata_kdg,
  output logic       o_hw_wdata_kwk,
  output logic       o_irq_sts_klim,
  output logic       o_irq_sts_kdg,
  output logic       o_irq_sts_kwk,
  output logic       o_int_des
);

  // Internal signal declarations
  logic [2:0] reg_inj_q;
  logic       reg_int;
  logic [2:0] w_inj_rise;
  logic       w_wk_any;

  // Forwarding of the cipher selection (the flags of des_sts go straight to the CSR).
  assign o_des_cipher  = i_cfg_cipher;
  assign o_des_tdes_ko = i_cfg_tdes_ko;

  // Rising edges of the three injection bits {klim, kdg, kwk}.
  assign w_inj_rise = {i_irq_inj_klim, i_irq_inj_kdg, i_irq_inj_kwk} & ~reg_inj_q;
  assign w_wk_any   = |i_des_flags[2:0];

  // A raw event is loaded with 1 by its cause or by the rising edge of its injection bit.
  assign o_hw_we_kwk     = (i_des_early_vld & w_wk_any) | w_inj_rise[0];
  assign o_hw_we_kdg     = (i_des_early_vld & i_des_flags[3]) | w_inj_rise[1];
  assign o_hw_we_klim    = (i_des_sts_vld & i_des_flags[4]) | w_inj_rise[2];
  assign o_hw_wdata_kwk  = 1'b1;
  assign o_hw_wdata_kdg  = 1'b1;
  assign o_hw_wdata_klim = 1'b1;

  // Masked status of the raw events.
  assign o_irq_sts_kwk  = i_irq_raw_kwk & i_irq_en_kwk;
  assign o_irq_sts_kdg  = i_irq_raw_kdg & i_irq_en_kdg;
  assign o_irq_sts_klim = i_irq_raw_klim & i_irq_en_klim;

  // Injection history and the registered level interrupt.
  assign o_int_des = reg_int;

  always_ff @(posedge i_clk_bus, negedge i_rst_n_bus) begin : p_ff_irq
    if (!i_rst_n_bus) begin
      reg_inj_q <= '0;
      reg_int   <= 1'b0;
    end else begin
      reg_inj_q <= {i_irq_inj_klim, i_irq_inj_kdg, i_irq_inj_kwk};
      reg_int   <= o_irq_sts_kwk | o_irq_sts_kdg | o_irq_sts_klim;
    end
  end

endmodule
