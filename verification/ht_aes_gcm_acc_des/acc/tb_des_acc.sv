`timescale 1ns/1ps
// Integration testbench of the DES option wrapper m_aesgcm_des_acc_apb_top (APB, PIO data path).
//
// Expected values come from the independent models through tb_acc_vectors.svh (gen_acc_vec.py: DES and
// Triple DES from doc/des_tdes_research/cavp/des_model.py, AES from verification/ht_aes128_256). The
// register offsets are those of the two workbooks (aesgcm_regs.json and des_CSR.xlsx). The RTL is read
// only for the port list and the hierarchical names of the sideband probes.
//
// Checks: messages of single DES, Triple DES (three-key and two-key) in ECB, CBC and CTR with both
// directions through the whole sequencer, key-check flags and events, CFG_ERR and LEN_ERR cases of the
// build, AES messages between DES messages, the DES register window and the unmapped window, the
// interrupt line, zeroize.
module tb_des_acc #(
  parameter DES_EN   = 1,
  parameter TDES_EN  = 1,
  parameter LANES    = 1,
  parameter RND_CLK  = 1,
  parameter KS_MODE  = 0,
  parameter DIR_MODE = 0,
  parameter KCHK     = 1,
  parameter ASYNC    = 1,
  parameter GAP      = 0
);
  localparam logic [15:0] A_VERSION = 16'h0000, A_CTRL = 16'h0008, A_CFG = 16'h000C, A_AADLEN = 16'h0010,
                          A_DATALEN = 16'h0014, A_KEY = 16'h0020, A_IV = 16'h0040, A_TAGIN = 16'h0050,
                          A_STS = 16'h0070, A_FIFOSTS = 16'h0074, A_IRQ_RAW = 16'h0080, A_ERR_CODE = 16'h0090,
                          A_PIO_DIN = 16'h009C, A_PIO_DOUT = 16'h00A0;
  localparam logic [15:0] D_VERSION = 16'h1000, D_CAP = 16'h1004, D_CFG = 16'h1008, D_STS = 16'h100C,
                          D_IRQ_RAW = 16'h1010, D_IRQ_EN = 16'h1014, D_IRQ_INJ = 16'h1018, D_IRQ_STS = 16'h101C;
  localparam logic [31:0] CTRL_EN = 32'h100, CTRL_START = 32'h1, CTRL_ZEROIZE = 32'h4, CTRL_KEY_NEW = 32'h20;
  localparam int EV_CERR = 2, EV_LERR = 3;
  localparam logic [9:0] EV_END = 10'b11_0001_1111 & ~10'b00_0110_0000;

  logic clk_bus = 1'b0, clk_core = 1'b0, rst_n = 1'b0;
  logic psel = 1'b0, penable = 1'b0, pwrite = 1'b0;
  logic [15:0] paddr = '0;
  logic [31:0] pwdata = '0;
  logic [3:0]  pstrb = 4'hF;
  logic [2:0]  pprot = '0;
  wire         pready, pslverr, int_aes, int_des;
  wire  [31:0] prdata;
  logic        slverr_en = 1'b1;

  m_aesgcm_des_acc_apb_top #(
    .PARA_AES_LANE_NUM (LANES), .PARA_AES_GCM_EN (1), .PARA_CLK_ASYNC (ASYNC),
    .PARA_DES_EN (DES_EN), .PARA_TDES_EN (TDES_EN), .PARA_DES_DIR_MODE (DIR_MODE),
    .PARA_DES_RND_CLK (RND_CLK), .PARA_DES_KS_MODE (KS_MODE), .PARA_DES_KCHK_EN (KCHK)
  ) dut (
    .i_clk_bus (clk_bus), .i_rst_n_bus (rst_n), .i_clk_core (clk_core), .i_rst_n_core (rst_n),
    .i_apb_psel (psel), .i_apb_penable (penable), .i_apb_pwrite (pwrite), .i_apb_paddr (paddr),
    .i_apb_pwdata (pwdata), .i_apb_pstrb (pstrb), .i_apb_pprot (pprot), .o_apb_pready (pready),
    .o_apb_prdata (prdata), .o_apb_pslverr (pslverr), .i_protect_en (1'b0), .i_slverr_en (slverr_en),
    .o_int_aesgcm (int_aes), .o_int_des (int_des), .o_dma_in_req (), .i_dma_in_ack (1'b0),
    .o_dma_out_req (), .i_dma_out_ack (1'b0), .i_key_side_valid (1'b0), .i_key_side_size (1'b0),
    .i_key_side (256'd0), .o_key_side_ack (), .i_gcm_secure_only (1'b0), .i_dft_scan_mode (1'b0),
    .i_dft_scan_rst_n (1'b1)
  );

  always #5 clk_bus = ~clk_bus;
  always #3.8 clk_core = ~clk_core;

  // ---------------------------------------------------------------- bookkeeping
  integer cases = 0, fails = 0, checks = 0;
  integer n_early = 0, n_sts = 0, n_kwk_we = 0, n_kdg_we = 0, n_klim_we = 0;
  integer t_early = 0, t_sts = 0;
  integer cyc = 0;
  always @(posedge clk_bus) begin
    cyc <= cyc + 1;
    if (dut.w_des_early_vld) begin n_early = n_early + 1; t_early = cyc; end
    if (dut.w_des_sts_vld)   begin n_sts = n_sts + 1; t_sts = cyc; end
  end
  if (DES_EN + TDES_EN > 0) begin : gen_probe
    always @(posedge clk_bus) begin
      if (dut.gen_des.u_des_bus.o_hw_we_kwk)  n_kwk_we = n_kwk_we + 1;
      if (dut.gen_des.u_des_bus.o_hw_we_kdg)  n_kdg_we = n_kdg_we + 1;
      if (dut.gen_des.u_des_bus.o_hw_we_klim) n_klim_we = n_klim_we + 1;
    end
  end

  // Testbench-only deposit into the block counter of the usage limit (REQ-SEC-103), so that the 2^20
  // boundary is reached through the whole wrapper without running a million blocks.
  event        ev_dep;
  logic [20:0] dep_val = '0;
  if ((DES_EN + TDES_EN > 0) && (KCHK == 1)) begin : gen_dep
    always @(ev_dep) dut.u_aes_acc.u_core_dom.gen_des.u_des_core.gen_kchk.u_des_kchk.reg_cnt = dep_val;
  end


  task automatic dep_cnt(input logic [20:0] v);
    dep_val = v;
    -> ev_dep;
    #1;
  endtask

  task automatic chk(input string name, input bit ok, input string detail);
    checks = checks + 1;
    if (!ok) begin fails = fails + 1; $display("FAIL %s: %s", name, detail); end
  endtask

  // ---------------------------------------------------------------- APB requester
  task automatic apb_wr(input logic [15:0] a, input logic [31:0] d);
    int tmo;
    @(posedge clk_bus); #1;
    psel = 1'b1; pwrite = 1'b1; paddr = a; pwdata = d; pstrb = 4'hF; penable = 1'b0;
    @(posedge clk_bus); #1;
    penable = 1'b1;
    tmo = 0;
    do begin @(posedge clk_bus); tmo++; end while (!pready && tmo < 100);
    #1; psel = 1'b0; penable = 1'b0; pwrite = 1'b0;
    if (GAP > 0) repeat ($urandom % (GAP + 1)) @(posedge clk_bus);
  endtask

  task automatic apb_rd(input logic [15:0] a, output logic [31:0] d);
    int tmo;
    @(posedge clk_bus); #1;
    psel = 1'b1; pwrite = 1'b0; paddr = a; penable = 1'b0;
    @(posedge clk_bus); #1;
    penable = 1'b1;
    tmo = 0;
    do begin @(posedge clk_bus); tmo++; end while (!pready && tmo < 100);
    d = prdata;
    #1; psel = 1'b0; penable = 1'b0;
    if (GAP > 0) repeat ($urandom % (GAP + 1)) @(posedge clk_bus);
  endtask

  // Read with the PSLVERR value of the access.
  task automatic apb_rd_err(input logic [15:0] a, output logic [31:0] d, output logic err);
    int tmo;
    @(posedge clk_bus); #1;
    psel = 1'b1; pwrite = 1'b0; paddr = a; penable = 1'b0;
    @(posedge clk_bus); #1;
    penable = 1'b1;
    tmo = 0;
    do begin @(posedge clk_bus); tmo++; end while (!pready && tmo < 100);
    d = prdata; err = pslverr;
    #1; psel = 1'b0; penable = 1'b0;
  endtask

  // ---------------------------------------------------------------- message data
  logic [7:0] m_key [0:31];
  logic [7:0] m_iv  [0:15];
  logic [7:0] m_in  [0:255];
  logic [7:0] m_exp [0:255];
  logic [7:0] m_out [0:255];
  integer     m_kind, m_cipher, m_ko, m_mode, m_dec, m_keynew, m_len;
  logic [4:0] m_flags;

  function automatic logic [31:0] cfg_word(input int mode, input int dec);
    logic [31:0] w;
    w = '0;
    w[2:0] = mode[2:0];
    w[3]   = dec[0];
    w[6]   = 1'b1;           // data source: PIO
    return w;
  endfunction

  // Register cipher code of the current record and the verdict of the build (spec 5.3, 10.4).
  function automatic int cipher_code();
    return (m_kind == 0) ? (m_cipher + 1) : 0;
  endfunction

  function automatic bit accepted();
    bit inv;
    inv = ((m_mode == 0) || (m_mode == 1)) && (m_dec != 0);
    if (m_kind != 0) return 1'b1;
    if (cipher_code() == 1 && DES_EN == 0) return 1'b0;
    if (cipher_code() == 2 && TDES_EN == 0) return 1'b0;
    if (DIR_MODE == 1 && inv) return 1'b0;
    if (DIR_MODE == 2 && !inv) return 1'b0;
    return 1'b1;
  endfunction

  task automatic set_des_cfg(input int cipher, input int ko);
    apb_wr(D_CFG, {29'd0, ko[0], cipher[1:0]});
  endtask

  task automatic prog_regs(input int cipher, input int ko, input int mode, input int dec, input int len,
                           input int aad);
    set_des_cfg(cipher, ko);
    apb_wr(A_CFG, cfg_word(mode, dec));
    apb_wr(A_AADLEN, aad);
    apb_wr(A_DATALEN, len);
    for (int k = 0; k < 4; k++)
      apb_wr(A_IV + 4 * k, {m_iv[4*k+3], m_iv[4*k+2], m_iv[4*k+1], m_iv[4*k]});
    for (int k = 0; k < 4; k++) apb_wr(A_TAGIN + 4 * k, 32'h0);
  endtask

  task automatic write_key();
    for (int k = 0; k < 8; k++)
      apb_wr(A_KEY + 4 * k, {m_key[4*k+3], m_key[4*k+2], m_key[4*k+1], m_key[4*k]});
  endtask

  task automatic key_new();
    logic [31:0] v;
    int n;
    apb_wr(A_CTRL, CTRL_EN | CTRL_KEY_NEW);
    n = 0;
    do begin apb_rd(A_CTRL, v); n++; end while (v[5] && n < 50);
    chk("key_new_clear", !v[5], "aesgcm_ctrl.key_new not cleared by hardware");
  endtask

  // Wait until a bit of mask is set in aesgcm_irq_raw; returns the read value.
  task automatic wait_raw(input logic [9:0] mask, input int polls, output bit ok);
    logic [31:0] v;
    ok = 1'b0;
    for (int i = 0; i < polls; i++) begin
      apb_rd(A_IRQ_RAW, v);
      if ((v[9:0] & mask) != 10'h0) begin ok = 1'b1; break; end
    end
    if (ok) repeat (30) @(posedge clk_bus);
  endtask

  // Push the stream words and pull the result words through the PIO window.
  task automatic pio_move(input int len, output bit ok);
    int words, pushed, popped, idle;
    logic [31:0] fs, w;
    words = (len + 3) / 4;
    pushed = 0; popped = 0; idle = 0; ok = 1'b1;
    for (int i = 0; i < 256; i++) m_out[i] = 8'h00;
    while (((pushed < words) || (popped < words)) && (idle < 30000)) begin
      apb_rd(A_FIFOSTS, fs);
      if ((popped < words) && !fs[26]) begin
        apb_rd(A_PIO_DOUT, w);
        for (int j = 0; j < 4; j++) m_out[popped * 4 + j] = w[8 * j +: 8];
        popped++; idle = 0;
      end else if ((pushed < words) && !fs[9]) begin
        for (int j = 0; j < 4; j++) w[8 * j +: 8] = (pushed * 4 + j < len) ? m_in[pushed * 4 + j] : 8'h00;
        apb_wr(A_PIO_DIN, w);
        pushed++; idle = 0;
      end else idle++;
    end
    if (idle >= 30000) begin ok = 1'b0; $display("TB-ERROR: PIO stalled (%0d/%0d pushed, %0d/%0d popped)", pushed, words, popped, words); end
  endtask

  // Clear the raw events of both CSRs and the probe counters.
  task automatic clear_all();
    apb_wr(A_IRQ_RAW, 32'h3FF);
    if (DES_EN + TDES_EN > 0) apb_wr(D_IRQ_RAW, 32'h7);
    n_early = 0; n_sts = 0; n_kwk_we = 0; n_kdg_we = 0; n_klim_we = 0;
  endtask

  // One message of the vector file.
  task automatic run_msg(input string name);
    logic [31:0] v, ev, dsts;
    bit ok, mv_ok;
    int nbad;
    // Both options off: the wrapper has no DES window and no cipher selection, so only AES records apply.
    if ((m_kind == 0) && (DES_EN + TDES_EN == 0)) return;
    cases = cases + 1;
    clear_all();
    prog_regs(cipher_code(), m_ko, m_mode, m_dec, m_len, 0);
    write_key();
    if (m_keynew != 0) key_new();
    apb_wr(A_CTRL, CTRL_EN | CTRL_START);
    if (!accepted()) begin
      wait_raw(10'h1 << EV_CERR, 200, ok);
      apb_rd(A_ERR_CODE, v);
      chk(name, ok && (v[3:0] == 4'd1), $sformatf("rejected message: raw cerr %0d err_code %0d (want CFG_ERR 1)", ok, v[3:0]));
      apb_rd(A_CTRL, v);
      chk(name, !v[0], "rejected message: start bit not cleared");
      return;
    end
    pio_move(m_len, mv_ok);
    wait_raw(EV_END, 4000, ok);
    chk(name, mv_ok && ok, $sformatf("message did not complete (move %0d, end %0d)", mv_ok, ok));
    apb_rd(A_ERR_CODE, v);
    chk(name, v[3:0] == 4'd0, $sformatf("err_code %0d", v[3:0]));
    apb_rd(A_IRQ_RAW, ev);
    chk(name, ev[0], "DONE event missing");
    nbad = 0;
    for (int i = 0; i < m_len; i++)
      if (m_out[i] !== m_exp[i]) begin
        if (nbad < 4) $display("FAIL %s: byte %0d got %02h expected %02h", name, i, m_out[i], m_exp[i]);
        nbad++;
      end
    chk(name, nbad == 0, $sformatf("%0d result bytes differ", nbad));
    if (m_kind == 0) begin
      apb_rd(D_STS, dsts);
      if (KCHK == 1) begin
        chk(name, dsts[4:0] == m_flags, $sformatf("des_sts %05b expected %05b", dsts[4:0], m_flags));
        chk(name, n_early == 1, $sformatf("early pulses %0d, expected 1", n_early));
        chk(name, n_sts == 1, $sformatf("status pulses %0d, expected 1", n_sts));
        chk(name, t_early < t_sts, "early pulse is not before the status pulse");
        chk(name, n_kwk_we == ((m_flags[2:0] != 0) ? 1 : 0), $sformatf("KEY_WEAK loads %0d", n_kwk_we));
        chk(name, n_kdg_we == (m_flags[3] ? 1 : 0), $sformatf("KEY_DEGEN loads %0d", n_kdg_we));
        chk(name, n_klim_we == (m_flags[4] ? 1 : 0), $sformatf("KEY_LIMIT loads %0d", n_klim_we));
      end else begin
        chk(name, dsts[4:0] == 5'd0, $sformatf("des_sts %05b expected 0 without key checks", dsts[4:0]));
        chk(name, n_early == 0, $sformatf("early pulses %0d without key checks", n_early));
      end
    end
    if (nbad == 0 && ok && mv_ok) $display("PASS %s", name);
  endtask

  // Start with the registers as they are and check the CFG_ERR or LEN_ERR verdict.
  task automatic reject_case(input string name, input int cipher, input int ko, input int mode, input int dec,
                             input int len, input int aad, input int want_code, input int want_ev);
    logic [31:0] v;
    bit ok;
    cases = cases + 1;
    clear_all();
    for (int i = 0; i < 16; i++) m_iv[i] = 8'h00;
    for (int i = 0; i < 32; i++) m_key[i] = 8'h11 + i;
    prog_regs(cipher, ko, mode, dec, len, aad);
    write_key();
    apb_wr(A_CTRL, CTRL_EN | CTRL_START);
    wait_raw(10'h1 << want_ev, 200, ok);
    apb_rd(A_ERR_CODE, v);
    chk(name, ok && (v[3:0] == want_code[3:0]), $sformatf("raw %0d err_code %0d want %0d", ok, v[3:0], want_code));
    apb_rd(A_CTRL, v);
    chk(name, !v[0], "start bit not cleared");
    if (ok && v[0] == 1'b0) $display("PASS %s", name);
  endtask

  // ---------------------------------------------------------------- directed tests
  task automatic test_regs();
    logic [31:0] v, w;
    logic e;
    cases = cases + 1;
    if (DES_EN + TDES_EN > 0) begin
      apb_rd(D_VERSION, v);
      chk("des_version", v == 32'h0001_0000, $sformatf("des_version %08h", v));
      apb_rd(D_CAP, v);
      w = '0;
      w[7] = (KCHK == 1); w[6] = (KS_MODE == 1); w[5:4] = DIR_MODE[1:0]; w[2] = (RND_CLK == 2);
      w[1] = (TDES_EN == 1); w[0] = (DES_EN == 1);
      chk("des_cap", v == w, $sformatf("des_cap %08h expected %08h", v, w));
      apb_wr(D_CFG, 32'h7);
      apb_rd(D_CFG, v);
      chk("des_cfg_rw", v == 32'h7, $sformatf("des_cfg %08h", v));
      apb_wr(D_CFG, 32'h0);
      apb_rd(D_CFG, v);
      chk("des_cfg_clear", v == 32'h0, $sformatf("des_cfg %08h", v));
      apb_rd_err(16'h1100, v, e);
      chk("des_window_end", e, "access above the DES window (0x1100) gave no PSLVERR");
    end
    apb_rd(A_VERSION, v);
    chk("aes_version", v == 32'h0001_0000, $sformatf("aesgcm_version %08h", v));
    if (DES_EN + TDES_EN > 0) begin
      apb_rd_err(16'h2000, v, e);
      chk("unmapped_err", e, $sformatf("unmapped read PSLVERR %0d with slverr_en = 1", e));
      slverr_en = 1'b0;
      apb_rd_err(16'h2000, v, e);
      chk("unmapped_noerr", !e, $sformatf("unmapped read with slverr_en = 0 gave PSLVERR %0d", e));
      slverr_en = 1'b1;
    end
    $display("PASS test_regs");
  endtask

  task automatic test_irq();
    logic [31:0] v;
    bit ok;
    if ((DES_EN + TDES_EN == 0) || (KCHK == 0) || (TDES_EN == 0)) return;
    cases = cases + 1;
    // Enable the three causes, run a weak-key Triple DES message, expect the interrupt, clear it.
    apb_wr(D_IRQ_EN, 32'h7);
    apb_rd(D_IRQ_EN, v);
    chk("irq_en", v[2:0] == 3'h7, $sformatf("des_irq_en %0h", v));
    chk("irq_idle", int_des === 1'b0, "o_int_des high before any cause");
    for (int i = 0; i < 16; i++) m_iv[i] = 8'h00;
    for (int i = 0; i < 8; i++) m_key[i] = 8'h01 + i * 16;
    for (int i = 8; i < 16; i++) m_key[i] = 8'h01;      // weak key 0101010101010101 as Key2
    for (int i = 16; i < 24; i++) m_key[i] = 8'h13 + i;
    for (int i = 24; i < 32; i++) m_key[i] = 8'h00;
    for (int i = 0; i < 16; i++) m_in[i] = i;
    clear_all();
    prog_regs(2, 0, 0, (DIR_MODE == 2) ? 1 : 0, 16, 0);   // a decrypt-only build takes the decrypt direction
    write_key(); key_new();
    apb_wr(A_CTRL, CTRL_EN | CTRL_START);
    pio_move(16, ok);
    wait_raw(EV_END, 4000, ok);
    repeat (10) @(posedge clk_bus);
    apb_rd(D_IRQ_RAW, v);
    chk("irq_raw_kwk", v[0] && !v[1] && !v[2], $sformatf("des_irq_raw %03b (want only kwk)", v[2:0]));
    apb_rd(D_IRQ_STS, v);
    chk("irq_sts_kwk", v[0], $sformatf("des_irq_sts %03b", v[2:0]));
    chk("int_des_high", int_des === 1'b1, "o_int_des low with kwk raw and enabled");
    apb_wr(D_IRQ_RAW, 32'h7);
    repeat (3) @(posedge clk_bus);
    chk("int_des_clear", int_des === 1'b0, "o_int_des high after the w1c clear");
    // Injection of KEY_DEGEN by a rising edge of des_irq_inj.kdg
    apb_wr(D_IRQ_INJ, 32'h2);
    repeat (4) @(posedge clk_bus);
    apb_rd(D_IRQ_RAW, v);
    chk("irq_inj_kdg", v[1], $sformatf("des_irq_raw %03b after injection of kdg", v[2:0]));
    chk("int_des_inj", int_des === 1'b1, "o_int_des low after injection");
    apb_wr(D_IRQ_INJ, 32'h0);
    apb_wr(D_IRQ_RAW, 32'h7);
    repeat (3) @(posedge clk_bus);
    chk("int_des_clear2", int_des === 1'b0, "o_int_des high after the second clear");
    apb_wr(D_IRQ_EN, 32'h0);
    $display("PASS test_irq");
  endtask

  task automatic test_zeroize();
    logic [31:0] v;
    bit ok;
    if (DES_EN + TDES_EN == 0) return;
    cases = cases + 1;
    // Weak key message, then zeroize: flags, key registers and the key copy are cleared.
    for (int i = 0; i < 16; i++) m_iv[i] = 8'h00;
    for (int i = 0; i < 32; i++) m_key[i] = 8'h00;
    for (int i = 0; i < 8; i++) m_key[i] = 8'h01;       // weak key as the single DES key
    for (int i = 0; i < 8; i++) m_in[i] = 8'hA0 + i;
    clear_all();
    prog_regs((DES_EN == 1) ? 1 : 2, 0, 0, 0, 8, 0);
    write_key(); key_new();
    apb_wr(A_CTRL, CTRL_EN | CTRL_START);
    if (!(DIR_MODE == 2)) begin
      pio_move(8, ok);
      wait_raw(EV_END, 4000, ok);
      apb_rd(D_STS, v);
      if (KCHK == 1) chk("zeroize_pre_flags", v[0], $sformatf("weak flag %05b before zeroize", v[4:0]));
    end else begin
      wait_raw(10'h1 << EV_CERR, 200, ok);
    end
    apb_wr(A_CTRL, CTRL_EN | CTRL_ZEROIZE);
    for (int i = 0; i < 200; i++) begin
      apb_rd(A_STS, v);
      if (v[3]) break;
    end
    chk("zeroize_sts", v[3], "aesgcm_sts.zeroized not set");
    repeat (20) @(posedge clk_bus);
    apb_rd(D_STS, v);
    chk("zeroize_flags", v[4:0] == 5'd0, $sformatf("des_sts %05b after zeroize", v[4:0]));
    for (int k = 0; k < 8; k++) begin
      apb_rd(A_KEY + 4 * k, v);
      chk("zeroize_key", v == 32'h0, $sformatf("key word %0d reads %08h", k, v));
    end
    apb_wr(A_IRQ_RAW, 32'h3FF);
    $display("PASS test_zeroize");
  endtask

  // ---------------------------------------------------------------- sequence
  initial begin
    for (int i = 0; i < 32; i++) m_key[i] = 8'h00;
    for (int i = 0; i < 16; i++) m_iv[i] = 8'h00;
    for (int i = 0; i < 256; i++) begin m_in[i] = 8'h00; m_exp[i] = 8'h00; m_out[i] = 8'h00; end
    repeat (6) @(posedge clk_bus);
    #1 rst_n = 1'b1;
    repeat (12) @(posedge clk_bus);
    test_regs();
`include "tb_acc_vectors.svh"
    // Rejected configurations (CFG_ERR at start, LEN_ERR for a length that is not a block multiple)
    if (DES_EN + TDES_EN > 0) begin
      reject_case("rej_cipher3", 3, 0, 0, 0, 16, 0, 1, EV_CERR);
      reject_case("rej_mode_cfb", (TDES_EN == 1) ? 2 : 1, 0, 2, 0, 16, 0, 1, EV_CERR);
      reject_case("rej_mode_gcm", (TDES_EN == 1) ? 2 : 1, 0, 5, 0, 16, 0, 1, EV_CERR);
      reject_case("rej_aad", (TDES_EN == 1) ? 2 : 1, 0, 0, 0, 16, 8, 1, EV_CERR);
      if (DIR_MODE == 0) begin
        reject_case("rej_len_ecb", (TDES_EN == 1) ? 2 : 1, 0, 0, 0, 12, 0, 2, EV_LERR);
        reject_case("rej_len_cbc", (TDES_EN == 1) ? 2 : 1, 0, 1, 0, 20, 0, 2, EV_LERR);
        reject_case("rej_len_zero", (TDES_EN == 1) ? 2 : 1, 0, 4, 0, 0, 0, 2, EV_LERR);
      end
    end
    test_irq();
    test_zeroize();
    $display("SUMMARY des=%0d tdes=%0d lanes=%0d rnd=%0d ks=%0d dir=%0d kchk=%0d async=%0d: cases=%0d checks=%0d fails=%0d",
             DES_EN, TDES_EN, LANES, RND_CLK, KS_MODE, DIR_MODE, KCHK, ASYNC, cases, checks, fails);
    if (fails == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
    $finish;
  end

  initial begin
    #2000000000;
    $display("TB-TIMEOUT global");
    $display("RESULT: FAIL");
    $finish;
  end
endmodule
