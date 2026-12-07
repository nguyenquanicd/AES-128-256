// Elaboration test of m_aesgcm_des_param_check (REQ-PARAM-102, TEST-077). Each define selects one set of
// values; elaboration must stop with the message of the rule, PC_LEGAL must elaborate without a message.
//   Command: lint-only run with +define+PC_DIR3 m_aesgcm_des_param_check.sv tb_des_param_check_top.sv --top-module tb_des_param_check_top
`timescale 1ps/1ps

module tb_des_param_check_top;
`ifdef PC_EN2
  localparam int E = 2, T = 1, D = 0, R = 1, K = 0, C = 1;
`elsif PC_TEN2
  localparam int E = 1, T = 2, D = 0, R = 1, K = 0, C = 1;
`elsif PC_DIR3
  localparam int E = 1, T = 1, D = 3, R = 1, K = 0, C = 1;
`elsif PC_RND0
  localparam int E = 1, T = 1, D = 0, R = 0, K = 0, C = 1;
`elsif PC_RND3
  localparam int E = 1, T = 1, D = 0, R = 3, K = 0, C = 1;
`elsif PC_KS2
  localparam int E = 1, T = 1, D = 0, R = 1, K = 2, C = 1;
`elsif PC_KCHK2
  localparam int E = 1, T = 1, D = 0, R = 1, K = 0, C = 2;
`else
  localparam int E = 1, T = 1, D = 2, R = 2, K = 1, C = 0;   // PC_LEGAL
`endif
  m_aesgcm_des_param_check #(.PARA_DES_EN (E), .PARA_TDES_EN (T), .PARA_DES_DIR_MODE (D),
                             .PARA_DES_RND_CLK (R), .PARA_DES_KS_MODE (K), .PARA_DES_KCHK_EN (C)) u_chk ();
endmodule
