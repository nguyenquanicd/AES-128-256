`timescale 1ns/1ps
// Standalone test of m_aesgcm_des_core against vectors computed by the independent model
// (doc/des_tdes_research/cavp/des_model.py, tables typed from FIPS 46-3 and verified with CAVP).
// Expected values come from tb_vectors.svh (gen_vec.py); the RTL is read only for ports and parameters.
module tb_des_core #(
  parameter LANES   = 1,
  parameter TDES_EN = 1,
  parameter RND_CLK = 1,
  parameter KS_MODE = 0,
  parameter KCHK    = 1,
  parameter STALL   = 0
);
  localparam EBLK = 2 * LANES;
  localparam DW   = 128 * LANES;

  logic          clk = 1'b0;
  logic          rst_n = 1'b0;
  logic          cfg_valid = 1'b0;
  wire           cfg_ready;
  logic          cfg_cipher, cfg_ko, cfg_dec, cfg_key_new;
  logic [255:0]  cfg_key;
  logic [2:0]    cfg_mode;
  logic [127:0]  cfg_iv;
  logic          b_valid = 1'b0;
  wire           b_ready;
  logic [DW-1:0] b_data;
  logic [LANES-1:0] b_lane;
  logic          b_half, b_last;
  wire           o_valid;
  logic          o_ready = 1'b1;
  wire  [DW-1:0] o_data;
  wire  [LANES-1:0] o_lane;
  wire           o_last;
  wire           err_valid;
  wire  [3:0]    err_code;
  wire  [4:0]    flags;
  wire           early;
  logic          zreq = 1'b0;
  wire           zdone;

  m_aesgcm_des_core #(
    .PARA_AES_LANE_NUM (LANES), .PARA_TDES_EN (TDES_EN), .PARA_DES_RND_CLK (RND_CLK),
    .PARA_DES_KS_MODE (KS_MODE), .PARA_DES_KCHK_EN (KCHK)
  ) u_dut (
    .i_clk_core (clk), .i_rst_n_core (rst_n),
    .i_cfg_valid (cfg_valid), .o_cfg_ready (cfg_ready), .i_cfg_cipher (cfg_cipher),
    .i_cfg_tdes_ko (cfg_ko), .i_cfg_key (cfg_key), .i_cfg_mode (cfg_mode),
    .i_cfg_decipher (cfg_dec), .i_cfg_iv (cfg_iv), .i_cfg_key_new (cfg_key_new),
    .i_batch_valid (b_valid), .o_batch_ready (b_ready), .i_batch_data (b_data),
    .i_batch_lane_valid (b_lane), .i_batch_half_last (b_half), .i_batch_last (b_last),
    .o_batch_valid (o_valid), .i_batch_ready (o_ready), .o_batch_data (o_data),
    .o_batch_lane_valid (o_lane), .o_batch_last (o_last),
    .o_err_valid (err_valid), .i_err_ready (1'b1), .o_err_code (err_code),
    .o_sts_flags (flags), .o_sts_early_vld (early),
    .i_zeroize_req (zreq), .o_zeroize_done (zdone)
  );

  always #5 clk = ~clk;

  // The 64 weak, semi-weak and possibly weak keys of NIST SP 800-67r2 3.3.2 (parity bits as printed).
`include "tb_weak.svh"

  // Test case data filled by the vector file.
  logic        tc_cipher, tc_ko, tc_dec;
  logic [2:0]  tc_mode;
  logic [255:0] tc_key;
  logic [127:0] tc_iv;
  integer      tc_n;
  logic [63:0] tc_in  [0:255];
  logic [63:0] tc_exp [0:255];
  logic [63:0] got    [0:255];
  integer      got_n, got_last, errs, cases, fails, lcnt, st_seed;
  integer      sent_ent, tot_ent, cyc_start, cyc_end, cyc;

  // Collector of the output entries.
  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (o_valid && o_ready) begin
      for (int l = 0; l < LANES; l++) begin
        if (o_lane[l]) begin
          got[got_n] = o_data[128 * l + 64 +: 64];
          got_n      = got_n + 1;
          // The lower block of the last lane is absent when the message has an odd block count.
          if (!(o_last && (tc_n % 2 == 1) && (o_lane >> l) == 1)) begin
            got[got_n] = o_data[128 * l +: 64];
            got_n      = got_n + 1;
          end
        end
      end
      got_last = got_last + 1;
    end
    if (STALL != 0) o_ready <= ($urandom % 4) != 0;
  end

  integer nerr_seen;
  always @(posedge clk) if (err_valid) nerr_seen = nerr_seen + 1;

  logic        tc_keynew = 1'b1;
  integer      early_seen;
  always @(posedge clk) if (early) early_seen = early_seen + 1;

  // Configure and send all entries of a message; the error path of a directed test may leave it open.
  task automatic send_msg(input string name);
    integer e, nb, lanes_e, bi, tmo;
    got_n = 0; got_last = 0; nerr_seen = 0; early_seen = 0;
    // configure
    @(posedge clk); #1;
    cfg_cipher = tc_cipher; cfg_ko = tc_ko; cfg_key = tc_key; cfg_mode = tc_mode;
    cfg_dec = tc_dec; cfg_iv = tc_iv; cfg_key_new = tc_keynew; cfg_valid = 1'b1;
    tmo = 0;
    forever begin
      @(posedge clk);
      if (cfg_ready) break;
      tmo = tmo + 1; if (tmo > 100000) begin $display("TB-TIMEOUT cfg %s", name); fails = fails + 1; $finish; end
    end
    #1; cfg_valid = 1'b0;
    // send the entries
    tot_ent = (tc_n + EBLK - 1) / EBLK;
    for (e = 0; e < tot_ent; e++) begin
      nb = tc_n - e * EBLK; if (nb > EBLK) nb = EBLK;
      lanes_e = (nb + 1) / 2;
      b_data = '0; b_lane = '0;
      for (int l = 0; l < lanes_e; l++) begin
        b_lane[l] = 1'b1;
        bi = e * EBLK + 2 * l;
        b_data[128 * l + 64 +: 64] = tc_in[bi];
        if (2 * l + 1 < nb) b_data[128 * l +: 64] = tc_in[bi + 1];
      end
      b_half = (e == tot_ent - 1) && (nb % 2 == 1);
      b_last = (e == tot_ent - 1);
      b_valid = 1'b1;
      tmo = 0;
      forever begin
        @(posedge clk);
        if (b_ready) break;
        tmo = tmo + 1; if (tmo > 100000) begin $display("TB-TIMEOUT entry %s", name); fails = fails + 1; $finish; end
      end
      #1; b_valid = 1'b0;
      if (STALL != 0) repeat ($urandom % 5) @(posedge clk);
    end
  endtask

  // Wait for the result entries of a message and compare them with the expected blocks.
  task automatic run_case(input string name);
    integer nb, b, tmo;
    cases = cases + 1;
    if (tc_cipher && (TDES_EN == 0)) begin
      $display("SKIP %s (Triple DES not built)", name);
      cases = cases - 1;
      return;
    end
    for (int i = 0; i < 256; i++) got[i] = 64'hDEAD_DEAD_DEAD_DEAD;
    send_msg(name);
    tmo = 0;
    while (got_last < tot_ent) begin
      @(posedge clk);
      tmo = tmo + 1; if (tmo > 200000) begin $display("TB-TIMEOUT result %s", name); fails = fails + 1; $finish; end
    end
    repeat (3) @(posedge clk);
    // compare
    nb = 0;
    if (got_n != tc_n) begin
      $display("FAIL %s: block count got %0d expected %0d", name, got_n, tc_n); nb = nb + 1;
    end
    for (b = 0; b < tc_n; b++) begin
      if (got[b] !== tc_exp[b]) begin
        if (nb < 4) $display("FAIL %s: block %0d got %016h expected %016h", name, b, got[b], tc_exp[b]);
        nb = nb + 1;
      end
    end
    if (nerr_seen != 0) begin $display("FAIL %s: unexpected error pulse (code %0d)", name, err_code); nb = nb + 1; end
    if (early_seen > 1) begin $display("FAIL %s: %0d early pulses", name, early_seen); nb = nb + 1; end
    if (nb == 0) $display("PASS %s", name); else fails = fails + 1;
    // back to idle
    tmo = 0;
    while (!cfg_ready) begin
      @(posedge clk);
      tmo = tmo + 1; if (tmo > 1000) begin $display("TB-TIMEOUT idle %s", name); fails = fails + 1; $finish; end
    end
  endtask

  // Run a message and wait for all result entries without comparing them (flag and error tests).
  task automatic run_nocmp(input string name);
    integer tmo;
    send_msg(name);
    tmo = 0;
    while (got_last < tot_ent) begin
      @(posedge clk);
      tmo = tmo + 1; if (tmo > 200000) begin $display("TB-TIMEOUT nocmp %s", name); fails = fails + 1; $finish; end
    end
    repeat (3) @(posedge clk);
    tmo = 0;
    while (!cfg_ready) begin
      @(posedge clk);
      tmo = tmo + 1; if (tmo > 1000) begin $display("TB-TIMEOUT idle %s", name); fails = fails + 1; $finish; end
    end
  endtask

  task automatic expect_flags(input string name, input logic [4:0] exp_flags, input integer exp_early);
    cases = cases + 1;
    if (KCHK == 0) begin
      cases = cases - 1;
    end else if (flags !== exp_flags || early_seen != exp_early) begin
      $display("FAIL %s: flags %05b expected %05b, early pulses %0d expected %0d", name, flags, exp_flags, early_seen, exp_early);
      fails = fails + 1;
    end else begin
      $display("PASS %s", name);
    end
  endtask

  // Set the block count of the usage limit just below 2^20 (testbench-only deposit into the DUT).
  task automatic force_cnt;
    if (KCHK == 1) u_dut.gen_kchk.u_des_kchk.reg_cnt = 21'h0FFFFE;
  endtask

  // Zeroize request of one clock and wait for the done pulse.
  task automatic do_zeroize(input string name);
    integer tmo;
    cases = cases + 1;
    @(posedge clk); #1 zreq = 1'b1;
    @(posedge clk); #1 zreq = 1'b0;
    tmo = 0;
    while (!zdone) begin
      @(posedge clk);
      tmo = tmo + 1; if (tmo > 1000) begin $display("FAIL %s: no zeroize done", name); fails = fails + 1; return; end
    end
    tmo = 0;
    while (!cfg_ready) begin
      @(posedge clk);
      tmo = tmo + 1; if (tmo > 1000) begin $display("FAIL %s: no idle after zeroize", name); fails = fails + 1; return; end
    end
    if (u_dut.u_des_ks.reg_key !== '0) begin $display("FAIL %s: key copy not cleared", name); fails = fails + 1; end
    else $display("PASS %s", name);
  endtask

  initial begin
    cases = 0; fails = 0; errs = 0; cyc = 0; got_n = 0; got_last = 0; nerr_seen = 0;
    cfg_cipher = 0; cfg_ko = 0; cfg_dec = 0; cfg_key_new = 0; cfg_key = '0; cfg_mode = 0; cfg_iv = '0;
    b_data = '0; b_lane = '0; b_half = 0; b_last = 0;
    repeat (4) @(posedge clk);
    #1 rst_n = 1'b1;
    repeat (4) @(posedge clk);
`include "tb_vectors.svh"
`include "tb_dir.svh"
    $display("SUMMARY lanes=%0d tdes=%0d rnd=%0d ks=%0d stall=%0d: cases=%0d fails=%0d", LANES, TDES_EN, RND_CLK, KS_MODE, STALL, cases, fails);
    if (fails == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
    $finish;
  end

  initial begin
    #500000000;
    $display("TB-TIMEOUT global");
    $finish;
  end
endmodule
