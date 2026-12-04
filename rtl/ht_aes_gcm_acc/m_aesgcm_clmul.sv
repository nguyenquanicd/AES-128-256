/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-03
 * Description  : Carry-less (GF(2)[x]) multiplier of two PARA_CLMUL_W-bit polynomials. Above
 *                PARA_CLMUL_BASE bits it splits into halves and uses the Karatsuba identity
 *                (three half-size products instead of four), recursively; at or below
 *                PARA_CLMUL_BASE it uses the schoolbook AND/XOR array. PARA_CLMUL_W must be
 *                PARA_CLMUL_BASE times a power of two. Product bit k is the coefficient of x^k.
 */
`timescale 1ns/1ps

module m_aesgcm_clmul #(
  // Parameter Description: operand width in bits.
  // Parameter values: PARA_CLMUL_BASE times a power of two; default is 128.
  // Parameter unit: bit
  parameter logic [31:0] PARA_CLMUL_W = 128,
  // Parameter Description: width at or below which the schoolbook array is used.
  // Parameter values: 2 to 32, a power of two; default is 8.
  // Parameter unit: bit
  parameter logic [31:0] PARA_CLMUL_BASE = 8,
  localparam logic [31:0] LPARA_CLMUL_H = PARA_CLMUL_W / 2
) (
  // Operands and product
  input  wire  [PARA_CLMUL_W-1:0]   i_a,
  input  wire  [PARA_CLMUL_W-1:0]   i_b,
  output logic [2*PARA_CLMUL_W-2:0] o_p
);

  if (PARA_CLMUL_W <= PARA_CLMUL_BASE) begin : gen_base
    // Schoolbook: product bit k is the XOR of all a[i] & b[k - i].
    always_comb begin : p_com_base
      o_p = '0;
      for (int idx_i = 0; idx_i < PARA_CLMUL_W; idx_i++)
        for (int idx_j = 0; idx_j < PARA_CLMUL_W; idx_j++)
          o_p[idx_i + idx_j] = o_p[idx_i + idx_j] ^ (i_a[idx_i] & i_b[idx_j]);
    end
  end else begin : gen_karatsuba
    logic [2*LPARA_CLMUL_H-2:0] w_low;
    logic [2*LPARA_CLMUL_H-2:0] w_high;
    logic [2*LPARA_CLMUL_H-2:0] w_mid;
    logic [2*LPARA_CLMUL_H-2:0] w_cross;

    // Low x low, high x high and (low + high) x (low + high).
    m_aesgcm_clmul #(.PARA_CLMUL_W (LPARA_CLMUL_H), .PARA_CLMUL_BASE (PARA_CLMUL_BASE)) u_low (
      .i_a (i_a[LPARA_CLMUL_H-1:0]),
      .i_b (i_b[LPARA_CLMUL_H-1:0]),
      .o_p (w_low)
    );
    m_aesgcm_clmul #(.PARA_CLMUL_W (LPARA_CLMUL_H), .PARA_CLMUL_BASE (PARA_CLMUL_BASE)) u_high (
      .i_a (i_a[PARA_CLMUL_W-1:LPARA_CLMUL_H]),
      .i_b (i_b[PARA_CLMUL_W-1:LPARA_CLMUL_H]),
      .o_p (w_high)
    );
    m_aesgcm_clmul #(.PARA_CLMUL_W (LPARA_CLMUL_H), .PARA_CLMUL_BASE (PARA_CLMUL_BASE)) u_mid (
      .i_a (i_a[LPARA_CLMUL_H-1:0] ^ i_a[PARA_CLMUL_W-1:LPARA_CLMUL_H]),
      .i_b (i_b[LPARA_CLMUL_H-1:0] ^ i_b[PARA_CLMUL_W-1:LPARA_CLMUL_H]),
      .o_p (w_mid)
    );

    // Middle term = low x high + high x low = mid + low + high.
    assign w_cross = w_mid ^ w_low ^ w_high;

    // Product = low + cross x^H + high x^(2H).
    always_comb begin : p_com_join
      o_p = '0;
      o_p[2*LPARA_CLMUL_H-2:0] = w_low;
      o_p[2*PARA_CLMUL_W-2:2*LPARA_CLMUL_H] = o_p[2*PARA_CLMUL_W-2:2*LPARA_CLMUL_H] ^ w_high;
      o_p[LPARA_CLMUL_H +: (2*LPARA_CLMUL_H-1)] = o_p[LPARA_CLMUL_H +: (2*LPARA_CLMUL_H-1)] ^ w_cross;
    end
  end

endmodule
