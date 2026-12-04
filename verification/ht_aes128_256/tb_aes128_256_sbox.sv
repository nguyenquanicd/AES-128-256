/*
 * Exhaustive check of m_aes128_256_sbox: every input byte, both implementations, all three
 * directions, against the FIPS-197 tables written below as generated constants.
 */
`timescale 1ns/1ps
module tb_aes128_256_sbox;
  logic [7:0] x;
  logic       dec;
  wire [7:0] y_t0, y_t1, y_t2, y_c0, y_c1, y_c2;
  m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(0), .PARA_AES_SBOX_DIR(0)) u_t0 (.i_x(x), .i_dec(dec), .o_y(y_t0));
  m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(0), .PARA_AES_SBOX_DIR(1)) u_t1 (.i_x(x), .i_dec(dec), .o_y(y_t1));
  m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(0), .PARA_AES_SBOX_DIR(2)) u_t2 (.i_x(x), .i_dec(dec), .o_y(y_t2));
  m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(1), .PARA_AES_SBOX_DIR(0)) u_c0 (.i_x(x), .i_dec(dec), .o_y(y_c0));
  m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(1), .PARA_AES_SBOX_DIR(1)) u_c1 (.i_x(x), .i_dec(dec), .o_y(y_c1));
  m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(1), .PARA_AES_SBOX_DIR(2)) u_c2 (.i_x(x), .i_dec(dec), .o_y(y_c2));
  integer i, d, bad, n;
  logic [7:0] ref_fwd [0:255];
  logic [7:0] ref_inv [0:255];
  initial begin
    $readmemh("sbox_fwd.hex", ref_fwd);
    $readmemh("sbox_inv.hex", ref_inv);
    bad = 0; n = 0;
    for (d = 0; d < 2; d++) begin
      for (i = 0; i < 256; i++) begin
        x = i[7:0]; dec = d[0]; #1;
        n = n + 6;
        if (y_t0 !== (dec ? ref_inv[i] : ref_fwd[i])) bad++;
        if (y_c0 !== (dec ? ref_inv[i] : ref_fwd[i])) bad++;
        if (y_t1 !== ref_fwd[i]) bad++;
        if (y_c1 !== ref_fwd[i]) bad++;
        if (y_t2 !== ref_inv[i]) bad++;
        if (y_c2 !== ref_inv[i]) bad++;
      end
    end
    $display("S-BOX CHECK: %s (%0d mismatches over %0d comparisons)", bad == 0 ? "PASS" : "FAIL", bad, n);
    if (bad != 0) $fatal(1, "S-box mismatch");
    $finish;
  end
endmodule
