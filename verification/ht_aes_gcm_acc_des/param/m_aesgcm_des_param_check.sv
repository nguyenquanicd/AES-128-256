/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-07
 * Description  : Verification-only parameter checker of the DES option (spec 8.3, REQ-PARAM-102). It
 *                stops elaboration with a message for every illegal value of the six parameters of the
 *                option. The parameters of the base wrapper stay with m_aesgcm_param_check. Rule P14
 *                keeps elaboration system tasks out of the design RTL, so this module is compiled only
 *                by the lint and simulation flows.
 */
`timescale 1ns/1ps

module m_aesgcm_des_param_check #(
  parameter logic [31:0] PARA_DES_EN = 0,
  parameter logic [31:0] PARA_TDES_EN = 0,
  parameter logic [31:0] PARA_DES_DIR_MODE = 0,
  parameter logic [31:0] PARA_DES_RND_CLK = 1,
  parameter logic [31:0] PARA_DES_KS_MODE = 0,
  parameter logic [31:0] PARA_DES_KCHK_EN = 1
) ();

  if ((PARA_DES_EN > 1) || (PARA_TDES_EN > 1)) begin : gen_err_en
    $error("PARA_DES_EN and PARA_TDES_EN must be 0 or 1");
  end
  if (PARA_DES_DIR_MODE > 2) begin : gen_err_dir
    $error("PARA_DES_DIR_MODE must be 0, 1 or 2");
  end
  if ((PARA_DES_RND_CLK < 1) || (PARA_DES_RND_CLK > 2)) begin : gen_err_rnd
    $error("PARA_DES_RND_CLK must be 1 or 2");
  end
  if ((PARA_DES_KS_MODE > 1) || (PARA_DES_KCHK_EN > 1)) begin : gen_err_opt
    $error("PARA_DES_KS_MODE and PARA_DES_KCHK_EN must be 0 or 1");
  end

endmodule
