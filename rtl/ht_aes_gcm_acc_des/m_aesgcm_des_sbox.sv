/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-06
 * Description  : S-box index of the Data Encryption Algorithm (FIPS 46-3 Appendix A, REF-002):
 *                six input bits (b1 b2 b3 b4 b5 b6 with b1 the most significant), four output
 *                bits; row = b1 b6, column = b2 b3 b4 b5. Combinational, eight instances per
 *                round datapath, index selected by PARA_SBOX_IDX.
 * Decisions    : DEC-054 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_sbox #(
  // Parameter Description: index of the S-box of FIPS 46-3 Appendix A.
  // Parameter values: 1 to 8; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_SBOX_IDX = 1
) (
  // S-box input and output
  input  wire  [5:0] i_in,
  output logic [3:0] o_out
);

  case (PARA_SBOX_IDX)
    1: begin : gen_sbox_1
      // Table of S-box 1: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_1
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'hE;
          6'h01: o_out = 4'h0;
          6'h02: o_out = 4'h4;
          6'h03: o_out = 4'hF;
          6'h04: o_out = 4'hD;
          6'h05: o_out = 4'h7;
          6'h06: o_out = 4'h1;
          6'h07: o_out = 4'h4;
          6'h08: o_out = 4'h2;
          6'h09: o_out = 4'hE;
          6'h0A: o_out = 4'hF;
          6'h0B: o_out = 4'h2;
          6'h0C: o_out = 4'hB;
          6'h0D: o_out = 4'hD;
          6'h0E: o_out = 4'h8;
          6'h0F: o_out = 4'h1;
          6'h10: o_out = 4'h3;
          6'h11: o_out = 4'hA;
          6'h12: o_out = 4'hA;
          6'h13: o_out = 4'h6;
          6'h14: o_out = 4'h6;
          6'h15: o_out = 4'hC;
          6'h16: o_out = 4'hC;
          6'h17: o_out = 4'hB;
          6'h18: o_out = 4'h5;
          6'h19: o_out = 4'h9;
          6'h1A: o_out = 4'h9;
          6'h1B: o_out = 4'h5;
          6'h1C: o_out = 4'h0;
          6'h1D: o_out = 4'h3;
          6'h1E: o_out = 4'h7;
          6'h1F: o_out = 4'h8;
          6'h20: o_out = 4'h4;
          6'h21: o_out = 4'hF;
          6'h22: o_out = 4'h1;
          6'h23: o_out = 4'hC;
          6'h24: o_out = 4'hE;
          6'h25: o_out = 4'h8;
          6'h26: o_out = 4'h8;
          6'h27: o_out = 4'h2;
          6'h28: o_out = 4'hD;
          6'h29: o_out = 4'h4;
          6'h2A: o_out = 4'h6;
          6'h2B: o_out = 4'h9;
          6'h2C: o_out = 4'h2;
          6'h2D: o_out = 4'h1;
          6'h2E: o_out = 4'hB;
          6'h2F: o_out = 4'h7;
          6'h30: o_out = 4'hF;
          6'h31: o_out = 4'h5;
          6'h32: o_out = 4'hC;
          6'h33: o_out = 4'hB;
          6'h34: o_out = 4'h9;
          6'h35: o_out = 4'h3;
          6'h36: o_out = 4'h7;
          6'h37: o_out = 4'hE;
          6'h38: o_out = 4'h3;
          6'h39: o_out = 4'hA;
          6'h3A: o_out = 4'hA;
          6'h3B: o_out = 4'h0;
          6'h3C: o_out = 4'h5;
          6'h3D: o_out = 4'h6;
          6'h3E: o_out = 4'h0;
          6'h3F: o_out = 4'hD;
          default: o_out = 4'h0;
        endcase
      end
    end
    2: begin : gen_sbox_2
      // Table of S-box 2: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_2
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'hF;
          6'h01: o_out = 4'h3;
          6'h02: o_out = 4'h1;
          6'h03: o_out = 4'hD;
          6'h04: o_out = 4'h8;
          6'h05: o_out = 4'h4;
          6'h06: o_out = 4'hE;
          6'h07: o_out = 4'h7;
          6'h08: o_out = 4'h6;
          6'h09: o_out = 4'hF;
          6'h0A: o_out = 4'hB;
          6'h0B: o_out = 4'h2;
          6'h0C: o_out = 4'h3;
          6'h0D: o_out = 4'h8;
          6'h0E: o_out = 4'h4;
          6'h0F: o_out = 4'hE;
          6'h10: o_out = 4'h9;
          6'h11: o_out = 4'hC;
          6'h12: o_out = 4'h7;
          6'h13: o_out = 4'h0;
          6'h14: o_out = 4'h2;
          6'h15: o_out = 4'h1;
          6'h16: o_out = 4'hD;
          6'h17: o_out = 4'hA;
          6'h18: o_out = 4'hC;
          6'h19: o_out = 4'h6;
          6'h1A: o_out = 4'h0;
          6'h1B: o_out = 4'h9;
          6'h1C: o_out = 4'h5;
          6'h1D: o_out = 4'hB;
          6'h1E: o_out = 4'hA;
          6'h1F: o_out = 4'h5;
          6'h20: o_out = 4'h0;
          6'h21: o_out = 4'hD;
          6'h22: o_out = 4'hE;
          6'h23: o_out = 4'h8;
          6'h24: o_out = 4'h7;
          6'h25: o_out = 4'hA;
          6'h26: o_out = 4'hB;
          6'h27: o_out = 4'h1;
          6'h28: o_out = 4'hA;
          6'h29: o_out = 4'h3;
          6'h2A: o_out = 4'h4;
          6'h2B: o_out = 4'hF;
          6'h2C: o_out = 4'hD;
          6'h2D: o_out = 4'h4;
          6'h2E: o_out = 4'h1;
          6'h2F: o_out = 4'h2;
          6'h30: o_out = 4'h5;
          6'h31: o_out = 4'hB;
          6'h32: o_out = 4'h8;
          6'h33: o_out = 4'h6;
          6'h34: o_out = 4'hC;
          6'h35: o_out = 4'h7;
          6'h36: o_out = 4'h6;
          6'h37: o_out = 4'hC;
          6'h38: o_out = 4'h9;
          6'h39: o_out = 4'h0;
          6'h3A: o_out = 4'h3;
          6'h3B: o_out = 4'h5;
          6'h3C: o_out = 4'h2;
          6'h3D: o_out = 4'hE;
          6'h3E: o_out = 4'hF;
          6'h3F: o_out = 4'h9;
          default: o_out = 4'h0;
        endcase
      end
    end
    3: begin : gen_sbox_3
      // Table of S-box 3: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_3
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'hA;
          6'h01: o_out = 4'hD;
          6'h02: o_out = 4'h0;
          6'h03: o_out = 4'h7;
          6'h04: o_out = 4'h9;
          6'h05: o_out = 4'h0;
          6'h06: o_out = 4'hE;
          6'h07: o_out = 4'h9;
          6'h08: o_out = 4'h6;
          6'h09: o_out = 4'h3;
          6'h0A: o_out = 4'h3;
          6'h0B: o_out = 4'h4;
          6'h0C: o_out = 4'hF;
          6'h0D: o_out = 4'h6;
          6'h0E: o_out = 4'h5;
          6'h0F: o_out = 4'hA;
          6'h10: o_out = 4'h1;
          6'h11: o_out = 4'h2;
          6'h12: o_out = 4'hD;
          6'h13: o_out = 4'h8;
          6'h14: o_out = 4'hC;
          6'h15: o_out = 4'h5;
          6'h16: o_out = 4'h7;
          6'h17: o_out = 4'hE;
          6'h18: o_out = 4'hB;
          6'h19: o_out = 4'hC;
          6'h1A: o_out = 4'h4;
          6'h1B: o_out = 4'hB;
          6'h1C: o_out = 4'h2;
          6'h1D: o_out = 4'hF;
          6'h1E: o_out = 4'h8;
          6'h1F: o_out = 4'h1;
          6'h20: o_out = 4'hD;
          6'h21: o_out = 4'h1;
          6'h22: o_out = 4'h6;
          6'h23: o_out = 4'hA;
          6'h24: o_out = 4'h4;
          6'h25: o_out = 4'hD;
          6'h26: o_out = 4'h9;
          6'h27: o_out = 4'h0;
          6'h28: o_out = 4'h8;
          6'h29: o_out = 4'h6;
          6'h2A: o_out = 4'hF;
          6'h2B: o_out = 4'h9;
          6'h2C: o_out = 4'h3;
          6'h2D: o_out = 4'h8;
          6'h2E: o_out = 4'h0;
          6'h2F: o_out = 4'h7;
          6'h30: o_out = 4'hB;
          6'h31: o_out = 4'h4;
          6'h32: o_out = 4'h1;
          6'h33: o_out = 4'hF;
          6'h34: o_out = 4'h2;
          6'h35: o_out = 4'hE;
          6'h36: o_out = 4'hC;
          6'h37: o_out = 4'h3;
          6'h38: o_out = 4'h5;
          6'h39: o_out = 4'hB;
          6'h3A: o_out = 4'hA;
          6'h3B: o_out = 4'h5;
          6'h3C: o_out = 4'hE;
          6'h3D: o_out = 4'h2;
          6'h3E: o_out = 4'h7;
          6'h3F: o_out = 4'hC;
          default: o_out = 4'h0;
        endcase
      end
    end
    4: begin : gen_sbox_4
      // Table of S-box 4: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_4
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'h7;
          6'h01: o_out = 4'hD;
          6'h02: o_out = 4'hD;
          6'h03: o_out = 4'h8;
          6'h04: o_out = 4'hE;
          6'h05: o_out = 4'hB;
          6'h06: o_out = 4'h3;
          6'h07: o_out = 4'h5;
          6'h08: o_out = 4'h0;
          6'h09: o_out = 4'h6;
          6'h0A: o_out = 4'h6;
          6'h0B: o_out = 4'hF;
          6'h0C: o_out = 4'h9;
          6'h0D: o_out = 4'h0;
          6'h0E: o_out = 4'hA;
          6'h0F: o_out = 4'h3;
          6'h10: o_out = 4'h1;
          6'h11: o_out = 4'h4;
          6'h12: o_out = 4'h2;
          6'h13: o_out = 4'h7;
          6'h14: o_out = 4'h8;
          6'h15: o_out = 4'h2;
          6'h16: o_out = 4'h5;
          6'h17: o_out = 4'hC;
          6'h18: o_out = 4'hB;
          6'h19: o_out = 4'h1;
          6'h1A: o_out = 4'hC;
          6'h1B: o_out = 4'hA;
          6'h1C: o_out = 4'h4;
          6'h1D: o_out = 4'hE;
          6'h1E: o_out = 4'hF;
          6'h1F: o_out = 4'h9;
          6'h20: o_out = 4'hA;
          6'h21: o_out = 4'h3;
          6'h22: o_out = 4'h6;
          6'h23: o_out = 4'hF;
          6'h24: o_out = 4'h9;
          6'h25: o_out = 4'h0;
          6'h26: o_out = 4'h0;
          6'h27: o_out = 4'h6;
          6'h28: o_out = 4'hC;
          6'h29: o_out = 4'hA;
          6'h2A: o_out = 4'hB;
          6'h2B: o_out = 4'h1;
          6'h2C: o_out = 4'h7;
          6'h2D: o_out = 4'hD;
          6'h2E: o_out = 4'hD;
          6'h2F: o_out = 4'h8;
          6'h30: o_out = 4'hF;
          6'h31: o_out = 4'h9;
          6'h32: o_out = 4'h1;
          6'h33: o_out = 4'h4;
          6'h34: o_out = 4'h3;
          6'h35: o_out = 4'h5;
          6'h36: o_out = 4'hE;
          6'h37: o_out = 4'hB;
          6'h38: o_out = 4'h5;
          6'h39: o_out = 4'hC;
          6'h3A: o_out = 4'h2;
          6'h3B: o_out = 4'h7;
          6'h3C: o_out = 4'h8;
          6'h3D: o_out = 4'h2;
          6'h3E: o_out = 4'h4;
          6'h3F: o_out = 4'hE;
          default: o_out = 4'h0;
        endcase
      end
    end
    5: begin : gen_sbox_5
      // Table of S-box 5: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_5
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'h2;
          6'h01: o_out = 4'hE;
          6'h02: o_out = 4'hC;
          6'h03: o_out = 4'hB;
          6'h04: o_out = 4'h4;
          6'h05: o_out = 4'h2;
          6'h06: o_out = 4'h1;
          6'h07: o_out = 4'hC;
          6'h08: o_out = 4'h7;
          6'h09: o_out = 4'h4;
          6'h0A: o_out = 4'hA;
          6'h0B: o_out = 4'h7;
          6'h0C: o_out = 4'hB;
          6'h0D: o_out = 4'hD;
          6'h0E: o_out = 4'h6;
          6'h0F: o_out = 4'h1;
          6'h10: o_out = 4'h8;
          6'h11: o_out = 4'h5;
          6'h12: o_out = 4'h5;
          6'h13: o_out = 4'h0;
          6'h14: o_out = 4'h3;
          6'h15: o_out = 4'hF;
          6'h16: o_out = 4'hF;
          6'h17: o_out = 4'hA;
          6'h18: o_out = 4'hD;
          6'h19: o_out = 4'h3;
          6'h1A: o_out = 4'h0;
          6'h1B: o_out = 4'h9;
          6'h1C: o_out = 4'hE;
          6'h1D: o_out = 4'h8;
          6'h1E: o_out = 4'h9;
          6'h1F: o_out = 4'h6;
          6'h20: o_out = 4'h4;
          6'h21: o_out = 4'hB;
          6'h22: o_out = 4'h2;
          6'h23: o_out = 4'h8;
          6'h24: o_out = 4'h1;
          6'h25: o_out = 4'hC;
          6'h26: o_out = 4'hB;
          6'h27: o_out = 4'h7;
          6'h28: o_out = 4'hA;
          6'h29: o_out = 4'h1;
          6'h2A: o_out = 4'hD;
          6'h2B: o_out = 4'hE;
          6'h2C: o_out = 4'h7;
          6'h2D: o_out = 4'h2;
          6'h2E: o_out = 4'h8;
          6'h2F: o_out = 4'hD;
          6'h30: o_out = 4'hF;
          6'h31: o_out = 4'h6;
          6'h32: o_out = 4'h9;
          6'h33: o_out = 4'hF;
          6'h34: o_out = 4'hC;
          6'h35: o_out = 4'h0;
          6'h36: o_out = 4'h5;
          6'h37: o_out = 4'h9;
          6'h38: o_out = 4'h6;
          6'h39: o_out = 4'hA;
          6'h3A: o_out = 4'h3;
          6'h3B: o_out = 4'h4;
          6'h3C: o_out = 4'h0;
          6'h3D: o_out = 4'h5;
          6'h3E: o_out = 4'hE;
          6'h3F: o_out = 4'h3;
          default: o_out = 4'h0;
        endcase
      end
    end
    6: begin : gen_sbox_6
      // Table of S-box 6: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_6
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'hC;
          6'h01: o_out = 4'hA;
          6'h02: o_out = 4'h1;
          6'h03: o_out = 4'hF;
          6'h04: o_out = 4'hA;
          6'h05: o_out = 4'h4;
          6'h06: o_out = 4'hF;
          6'h07: o_out = 4'h2;
          6'h08: o_out = 4'h9;
          6'h09: o_out = 4'h7;
          6'h0A: o_out = 4'h2;
          6'h0B: o_out = 4'hC;
          6'h0C: o_out = 4'h6;
          6'h0D: o_out = 4'h9;
          6'h0E: o_out = 4'h8;
          6'h0F: o_out = 4'h5;
          6'h10: o_out = 4'h0;
          6'h11: o_out = 4'h6;
          6'h12: o_out = 4'hD;
          6'h13: o_out = 4'h1;
          6'h14: o_out = 4'h3;
          6'h15: o_out = 4'hD;
          6'h16: o_out = 4'h4;
          6'h17: o_out = 4'hE;
          6'h18: o_out = 4'hE;
          6'h19: o_out = 4'h0;
          6'h1A: o_out = 4'h7;
          6'h1B: o_out = 4'hB;
          6'h1C: o_out = 4'h5;
          6'h1D: o_out = 4'h3;
          6'h1E: o_out = 4'hB;
          6'h1F: o_out = 4'h8;
          6'h20: o_out = 4'h9;
          6'h21: o_out = 4'h4;
          6'h22: o_out = 4'hE;
          6'h23: o_out = 4'h3;
          6'h24: o_out = 4'hF;
          6'h25: o_out = 4'h2;
          6'h26: o_out = 4'h5;
          6'h27: o_out = 4'hC;
          6'h28: o_out = 4'h2;
          6'h29: o_out = 4'h9;
          6'h2A: o_out = 4'h8;
          6'h2B: o_out = 4'h5;
          6'h2C: o_out = 4'hC;
          6'h2D: o_out = 4'hF;
          6'h2E: o_out = 4'h3;
          6'h2F: o_out = 4'hA;
          6'h30: o_out = 4'h7;
          6'h31: o_out = 4'hB;
          6'h32: o_out = 4'h0;
          6'h33: o_out = 4'hE;
          6'h34: o_out = 4'h4;
          6'h35: o_out = 4'h1;
          6'h36: o_out = 4'hA;
          6'h37: o_out = 4'h7;
          6'h38: o_out = 4'h1;
          6'h39: o_out = 4'h6;
          6'h3A: o_out = 4'hD;
          6'h3B: o_out = 4'h0;
          6'h3C: o_out = 4'hB;
          6'h3D: o_out = 4'h8;
          6'h3E: o_out = 4'h6;
          6'h3F: o_out = 4'hD;
          default: o_out = 4'h0;
        endcase
      end
    end
    7: begin : gen_sbox_7
      // Table of S-box 7: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_7
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'h4;
          6'h01: o_out = 4'hD;
          6'h02: o_out = 4'hB;
          6'h03: o_out = 4'h0;
          6'h04: o_out = 4'h2;
          6'h05: o_out = 4'hB;
          6'h06: o_out = 4'hE;
          6'h07: o_out = 4'h7;
          6'h08: o_out = 4'hF;
          6'h09: o_out = 4'h4;
          6'h0A: o_out = 4'h0;
          6'h0B: o_out = 4'h9;
          6'h0C: o_out = 4'h8;
          6'h0D: o_out = 4'h1;
          6'h0E: o_out = 4'hD;
          6'h0F: o_out = 4'hA;
          6'h10: o_out = 4'h3;
          6'h11: o_out = 4'hE;
          6'h12: o_out = 4'hC;
          6'h13: o_out = 4'h3;
          6'h14: o_out = 4'h9;
          6'h15: o_out = 4'h5;
          6'h16: o_out = 4'h7;
          6'h17: o_out = 4'hC;
          6'h18: o_out = 4'h5;
          6'h19: o_out = 4'h2;
          6'h1A: o_out = 4'hA;
          6'h1B: o_out = 4'hF;
          6'h1C: o_out = 4'h6;
          6'h1D: o_out = 4'h8;
          6'h1E: o_out = 4'h1;
          6'h1F: o_out = 4'h6;
          6'h20: o_out = 4'h1;
          6'h21: o_out = 4'h6;
          6'h22: o_out = 4'h4;
          6'h23: o_out = 4'hB;
          6'h24: o_out = 4'hB;
          6'h25: o_out = 4'hD;
          6'h26: o_out = 4'hD;
          6'h27: o_out = 4'h8;
          6'h28: o_out = 4'hC;
          6'h29: o_out = 4'h1;
          6'h2A: o_out = 4'h3;
          6'h2B: o_out = 4'h4;
          6'h2C: o_out = 4'h7;
          6'h2D: o_out = 4'hA;
          6'h2E: o_out = 4'hE;
          6'h2F: o_out = 4'h7;
          6'h30: o_out = 4'hA;
          6'h31: o_out = 4'h9;
          6'h32: o_out = 4'hF;
          6'h33: o_out = 4'h5;
          6'h34: o_out = 4'h6;
          6'h35: o_out = 4'h0;
          6'h36: o_out = 4'h8;
          6'h37: o_out = 4'hF;
          6'h38: o_out = 4'h0;
          6'h39: o_out = 4'hE;
          6'h3A: o_out = 4'h5;
          6'h3B: o_out = 4'h2;
          6'h3C: o_out = 4'h9;
          6'h3D: o_out = 4'h3;
          6'h3E: o_out = 4'h2;
          6'h3F: o_out = 4'hC;
          default: o_out = 4'h0;
        endcase
      end
    end
    8: begin : gen_sbox_8
      // Table of S-box 8: row = b1 b6, column = b2 b3 b4 b5.
      always_comb begin : p_com_sbox_8
        o_out = 4'h0;
        case (i_in)
          6'h00: o_out = 4'hD;
          6'h01: o_out = 4'h1;
          6'h02: o_out = 4'h2;
          6'h03: o_out = 4'hF;
          6'h04: o_out = 4'h8;
          6'h05: o_out = 4'hD;
          6'h06: o_out = 4'h4;
          6'h07: o_out = 4'h8;
          6'h08: o_out = 4'h6;
          6'h09: o_out = 4'hA;
          6'h0A: o_out = 4'hF;
          6'h0B: o_out = 4'h3;
          6'h0C: o_out = 4'hB;
          6'h0D: o_out = 4'h7;
          6'h0E: o_out = 4'h1;
          6'h0F: o_out = 4'h4;
          6'h10: o_out = 4'hA;
          6'h11: o_out = 4'hC;
          6'h12: o_out = 4'h9;
          6'h13: o_out = 4'h5;
          6'h14: o_out = 4'h3;
          6'h15: o_out = 4'h6;
          6'h16: o_out = 4'hE;
          6'h17: o_out = 4'hB;
          6'h18: o_out = 4'h5;
          6'h19: o_out = 4'h0;
          6'h1A: o_out = 4'h0;
          6'h1B: o_out = 4'hE;
          6'h1C: o_out = 4'hC;
          6'h1D: o_out = 4'h9;
          6'h1E: o_out = 4'h7;
          6'h1F: o_out = 4'h2;
          6'h20: o_out = 4'h7;
          6'h21: o_out = 4'h2;
          6'h22: o_out = 4'hB;
          6'h23: o_out = 4'h1;
          6'h24: o_out = 4'h4;
          6'h25: o_out = 4'hE;
          6'h26: o_out = 4'h1;
          6'h27: o_out = 4'h7;
          6'h28: o_out = 4'h9;
          6'h29: o_out = 4'h4;
          6'h2A: o_out = 4'hC;
          6'h2B: o_out = 4'hA;
          6'h2C: o_out = 4'hE;
          6'h2D: o_out = 4'h8;
          6'h2E: o_out = 4'h2;
          6'h2F: o_out = 4'hD;
          6'h30: o_out = 4'h0;
          6'h31: o_out = 4'hF;
          6'h32: o_out = 4'h6;
          6'h33: o_out = 4'hC;
          6'h34: o_out = 4'hA;
          6'h35: o_out = 4'h9;
          6'h36: o_out = 4'hD;
          6'h37: o_out = 4'h0;
          6'h38: o_out = 4'hF;
          6'h39: o_out = 4'h3;
          6'h3A: o_out = 4'h3;
          6'h3B: o_out = 4'h5;
          6'h3C: o_out = 4'h5;
          6'h3D: o_out = 4'h6;
          6'h3E: o_out = 4'h8;
          6'h3F: o_out = 4'hB;
          default: o_out = 4'h0;
        endcase
      end
    end
    default: begin : gen_sbox_x
      // Index out of range: output 0.
      always_comb begin : p_com_sbox_x
        o_out = 4'h0;
      end
    end
  endcase

endmodule
