/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-07
 * Description  : DES option wrapper (spec 5.1, 14.2, DEC-053, DEC-056) around the AXI4 base
 *                wrapper u_aes_acc: the APB decoder u_apb_dec splits the address space into the AES
 *                window (0x0000 to 0x0FFF) and the DES window (0x1000 to 0x10FF), the generated
 *                CSR u_csr_des holds the DES registers and the glue u_des_bus builds the events,
 *                the masked status and the interrupt o_int_des. With PARA_DES_EN = 0 and
 *                PARA_TDES_EN = 0 the decoder, the DES CSR and the glue are not built, the APB
 *                signals connect straight to u_aes_acc and o_int_des is 0. Structural top.
 * Deviation    : HIE-02 (SHOULD) - the selection between the decoder and the direct APB path and
 *                the tie-offs of the absent option are assigned in the generate branches.
 * Decisions    : DEC-053, DEC-056, DEC-062 (DES option specification, section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_des_acc_axi_top #(
  // Parameter Description: number of 128-bit AES block lanes of the AES core.
  // Parameter values: 1 to 4; default is 1.
  // Parameter unit: lane
  parameter logic [31:0] PARA_AES_LANE_NUM = 1,
  // Parameter Description: 1 builds GHASH, tag, J0 and policy logic (mode code 5).
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_GCM_EN = 1,
  // Parameter Description: release policy; 0 policy A only, 1 policy C only, 2 both.
  // Parameter values: 0, 1 or 2; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_GCM_REL_POLICY = 0,
  // Parameter Description: GHASH architecture; 0 digit-serial, 1 single, 2 aggregated.
  // Parameter values: 0, 1 or 2; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_GHASH_ARCH = 1,
  // Parameter Description: bits per clock of the digit-serial multiplier.
  // Parameter values: 4, 8, 16, 32 or 64; default is 16.
  // Parameter unit: bit
  parameter logic [31:0] PARA_GHASH_DIGIT_W = 16,
  // Parameter Description: feed-forward pipeline stage of the parallel GHASH.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_GHASH_PIPE = 0,
  // Parameter Description: structure of the parallel GHASH multiplier; 0 schoolbook array,
  // 1 Karatsuba.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_GHASH_MUL_IMPL = 0,
  // Parameter Description: AES lane architecture; 0 unrolled pipeline (one block per clock),
  // 1 iterative lane (one round hardware, 10 or 14 clocks per block).
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_ARCH = 0,
  // Parameter Description: AES S-box implementation; 0 table, 1 composite field.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_SBOX_IMPL = 0,
  // Parameter Description: AES cipher direction built; 0 both, 1 encrypt only (ECB and CBC
  // decryption are rejected with the configuration error), 2 decrypt only.
  // Parameter values: 0, 1 or 2; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_DIR_MODE = 0,
  // Parameter Description: stages or clocks per AES round; 0 one, 1 two.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_RND_SPLIT = 0,
  // Parameter Description: key-expansion steps per clock; 0 whole schedule in one clock.
  // Parameter values: 0 to 13; default is 0.
  // Parameter unit: step
  parameter logic [31:0] PARA_AES_KEY_EXP_ITER = 0,
  // Parameter Description: context storage; 0 internal slots, 1 export through the CSR.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_GCM_CTX_MODE = 0,
  // Parameter Description: number of internal context slots.
  // Parameter values: 0 to 4; default is 2.
  // Parameter unit: slot
  parameter logic [31:0] PARA_GCM_CTX_NUM = 2,
  // Parameter Description: 1 builds the key side-load path.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_KEY_SIDE_EN = 0,
  // Parameter Description: crossing structure; 1 asynchronous clocks, 0 related clocks.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_CLK_ASYNC = 1,
  // Parameter Description: depth of each data FIFO in entries of up to PARA_AES_LANE_NUM blocks.
  // Parameter values: 8, 16, 32, 64, 128 or 256; default is 16.
  // Parameter unit: entry
  parameter logic [31:0] PARA_FIFO_DEPTH = 16,
  // Parameter Description: read-side output stage of the data FIFOs (DEC-053); 1 = two-entry stage
  // (logic-depth cut, one added clock, capacity PARA_FIFO_DEPTH + 2 entries), 0 = none.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_FIFO_RDREG = 1,
  // Parameter Description: 1 builds single DES selection (DES option, REQ-FUNC-101).
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_EN = 0,
  // Parameter Description: 1 builds Triple DES selection (DES option, REQ-FUNC-102).
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_TDES_EN = 0,
  // Parameter Description: DES cipher direction built; 0 both, 1 encrypt only, 2 decrypt only.
  // Parameter values: 0, 1 or 2; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_DIR_MODE = 0,
  // Parameter Description: DES rounds per core clock.
  // Parameter values: 1 or 2; default is 1.
  // Parameter unit: round
  parameter logic [31:0] PARA_DES_RND_CLK = 1,
  // Parameter Description: DES key schedule; 0 generated during the rounds, 1 stored.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_KS_MODE = 0,
  // Parameter Description: 1 builds the DES key checks and the early flag crossing.
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_DES_KCHK_EN = 1,
  // Parameter Description: AXI4 data width of the window.
  // Parameter values: 32, 64 or 128; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_AXI_DATA_W = 32,
  // Parameter Description: AXI4 ID width.
  // Parameter values: 1 to 8; default is 4.
  // Parameter unit: bit
  parameter logic [31:0] PARA_AXI_ID_W = 4,
  // Parameter Description: AXI4 address width.
  // Parameter values: 12 to 32; default is 16.
  // Parameter unit: bit
  parameter logic [31:0] PARA_AXI_ADDR_W = 16,
  localparam logic [31:0] LPARA_KEY_W = 256,
  localparam logic [31:0] LPARA_WORD_W = 32,
  localparam logic [31:0] LPARA_ADDR_W = 16,
  localparam logic [31:0] LPARA_PROT_W = 3,
  localparam logic [31:0] LPARA_PSTRB_W = 4,
  localparam logic [31:0] LPARA_STRB_W = PARA_AXI_DATA_W / 8,
  localparam logic [31:0] LPARA_DES_ENG_W = ((PARA_DES_EN == 1) || (PARA_TDES_EN == 1)) ? 1 : 0,
  localparam logic [31:0] LPARA_VER_MAJOR = 1,
  localparam logic [31:0] LPARA_VER_MINOR = 0
) (
  // Clocks and resets
  input  wire                        i_clk_bus,
  input  wire                        i_rst_n_bus,
  input  wire                        i_clk_core,
  input  wire                        i_rst_n_core,

  // APB4 completer (IF-001) and static options (IF-007)
  input  wire                        i_apb_psel,
  input  wire                        i_apb_penable,
  input  wire                        i_apb_pwrite,
  input  wire  [LPARA_ADDR_W-1:0]    i_apb_paddr,
  input  wire  [LPARA_WORD_W-1:0]    i_apb_pwdata,
  input  wire  [LPARA_PSTRB_W-1:0]   i_apb_pstrb,
  input  wire  [LPARA_PROT_W-1:0]    i_apb_pprot,
  output logic                       o_apb_pready,
  output logic [LPARA_WORD_W-1:0]    o_apb_prdata,
  output logic                       o_apb_pslverr,
  input  wire                        i_protect_en,
  input  wire                        i_slverr_en,

  // Interrupt (IF-004) and DMA handshake (IF-003)
  output logic                       o_int_aesgcm,
  output logic                       o_int_des,
  output logic                       o_dma_in_req,
  input  wire                        i_dma_in_ack,
  output logic                       o_dma_out_req,
  input  wire                        i_dma_out_ack,

  // Key side-load (IF-005)
  input  wire                        i_key_side_valid,
  input  wire                        i_key_side_size,
  input  wire  [LPARA_KEY_W-1:0]     i_key_side,
  output logic                       o_key_side_ack,

  // Secure-only pin (IF-006) and DFT (IF-008)
  input  wire                        i_gcm_secure_only,
  input  wire                        i_dft_scan_mode,
  input  wire                        i_dft_scan_rst_n,

  // AXI4 data window (IF-002)
  input  wire  [PARA_AXI_ID_W-1:0]   i_axi_awid,
  input  wire  [PARA_AXI_ADDR_W-1:0] i_axi_awaddr,
  input  wire  [7:0]                 i_axi_awlen,
  input  wire  [2:0]                 i_axi_awsize,
  input  wire  [1:0]                 i_axi_awburst,
  input  wire                        i_axi_awvalid,
  output logic                       o_axi_awready,
  input  wire  [PARA_AXI_DATA_W-1:0] i_axi_wdata,
  input  wire  [LPARA_STRB_W-1:0]    i_axi_wstrb,
  input  wire                        i_axi_wlast,
  input  wire                        i_axi_wvalid,
  output logic                       o_axi_wready,
  output logic [PARA_AXI_ID_W-1:0]   o_axi_bid,
  output logic [1:0]                 o_axi_bresp,
  output logic                       o_axi_bvalid,
  input  wire                        i_axi_bready,
  input  wire  [PARA_AXI_ID_W-1:0]   i_axi_arid,
  input  wire  [PARA_AXI_ADDR_W-1:0] i_axi_araddr,
  input  wire  [7:0]                 i_axi_arlen,
  input  wire  [2:0]                 i_axi_arsize,
  input  wire  [1:0]                 i_axi_arburst,
  input  wire                        i_axi_arvalid,
  output logic                       o_axi_arready,
  output logic [PARA_AXI_ID_W-1:0]   o_axi_rid,
  output logic [PARA_AXI_DATA_W-1:0] o_axi_rdata,
  output logic [1:0]                 o_axi_rresp,
  output logic                       o_axi_rlast,
  output logic                       o_axi_rvalid,
  input  wire                        i_axi_rready
);

  // Internal signal declarations
  logic                    w_a_psel;
  logic                    w_a_penable;
  logic                    w_a_pwrite;
  logic [LPARA_ADDR_W-1:0] w_a_paddr;
  logic [LPARA_WORD_W-1:0] w_a_pwdata;
  logic [LPARA_PSTRB_W-1:0] w_a_pstrb;
  logic [LPARA_PROT_W-1:0] w_a_pprot;
  logic                    w_a_pready;
  logic [LPARA_WORD_W-1:0] w_a_prdata;
  logic                    w_a_pslverr;
  logic [1:0]              w_des_cipher;
  logic                    w_des_tdes_ko;
  logic                    w_des_sts_vld;
  logic                    w_des_early_vld;
  logic [4:0]              w_des_flags;

  if (LPARA_DES_ENG_W == 1) begin : gen_des
    // Signals of the decoder, the DES CSR and the glue.
    logic                    w_rst_n_bus;
    logic [11:0]             w_d_aes_paddr;
    logic                    w_d_des_psel;
    logic                    w_d_des_penable;
    logic                    w_d_des_pwrite;
    logic [7:0]              w_d_des_paddr;
    logic [LPARA_WORD_W-1:0] w_d_des_pwdata;
    logic [LPARA_PSTRB_W-1:0] w_d_des_pstrb;
    logic [LPARA_PROT_W-1:0] w_d_des_pprot;
    logic                    w_d_des_pready;
    logic                    w_d_des_pslverr;
    logic [LPARA_WORD_W-1:0] w_d_des_prdata;
    logic [1:0]              w_r_cipher;
    logic                    w_r_tdes_ko;
    logic                    w_r_raw_klim;
    logic                    w_r_raw_kdg;
    logic                    w_r_raw_kwk;
    logic                    w_r_en_klim;
    logic                    w_r_en_kdg;
    logic                    w_r_en_kwk;
    logic                    w_r_inj_klim;
    logic                    w_r_inj_kdg;
    logic                    w_r_inj_kwk;
    logic                    w_g_we_klim;
    logic                    w_g_we_kdg;
    logic                    w_g_we_kwk;
    logic                    w_g_wd_klim;
    logic                    w_g_wd_kdg;
    logic                    w_g_wd_kwk;
    logic                    w_g_sts_klim;
    logic                    w_g_sts_kdg;
    logic                    w_g_sts_kwk;

    // Reset synchronizer of the BUS domain for the DES CSR and the glue.
    m_aesgcm_rst_sync u_rst_sync_bus (
      .i_clk_dst        (i_clk_bus),
      .i_rst_n_src      (i_rst_n_bus),
      .i_dft_scan_mode  (i_dft_scan_mode),
      .i_dft_scan_rst_n (i_dft_scan_rst_n),
      .o_rst_n_dst      (w_rst_n_bus)
    );

    // APB decoder: AES window 0x0000 to 0x0FFF, DES window 0x1000 to 0x10FF.
    m_vlsit_apbdec u_apb_dec (
      .i_paddr           (i_apb_paddr),
      .i_pprot           (i_apb_pprot),
      .i_psel            (i_apb_psel),
      .i_penable         (i_apb_penable),
      .i_pwrite          (i_apb_pwrite),
      .i_pwdata          (i_apb_pwdata),
      .i_pstrb           (i_apb_pstrb),
      .o_pready          (o_apb_pready),
      .o_prdata          (o_apb_prdata),
      .o_pslverr         (o_apb_pslverr),
      .i_unmapped_err_en (i_slverr_en),
      .o_psel_aes        (w_a_psel),
      .o_penable_aes     (w_a_penable),
      .o_pwrite_aes      (w_a_pwrite),
      .o_paddr_aes       (w_d_aes_paddr),
      .o_pwdata_aes      (w_a_pwdata),
      .o_pstrb_aes       (w_a_pstrb),
      .o_pprot_aes       (w_a_pprot),
      .i_pready_aes      (w_a_pready),
      .i_pslverr_aes     (w_a_pslverr),
      .i_prdata_aes      (w_a_prdata),
      .o_psel_des        (w_d_des_psel),
      .o_penable_des     (w_d_des_penable),
      .o_pwrite_des      (w_d_des_pwrite),
      .o_paddr_des       (w_d_des_paddr),
      .o_pwdata_des      (w_d_des_pwdata),
      .o_pstrb_des       (w_d_des_pstrb),
      .o_pprot_des       (w_d_des_pprot),
      .i_pready_des      (w_d_des_pready),
      .i_pslverr_des     (w_d_des_pslverr),
      .i_prdata_des      (w_d_des_prdata)
    );

    assign w_a_paddr = LPARA_ADDR_W'(w_d_aes_paddr);

    // Generated DES CSR (workbook des_CSR.xlsx), register clock = APB clock.
    m_vlsit_csr_des #(
      .PARA_ASYNCHRONOUS (32'd0)
    ) u_csr_des (
      .i_clk_apb                   (i_clk_bus),
      .i_rst_n_apb                 (w_rst_n_bus),
      .i_clk_reg                   (i_clk_bus),
      .i_rst_n_reg                 (w_rst_n_bus),
      .i_apb_psel                  (w_d_des_psel),
      .i_apb_penable               (w_d_des_penable),
      .i_apb_pwrite                (w_d_des_pwrite),
      .i_apb_paddr                 (LPARA_ADDR_W'(w_d_des_paddr)),
      .i_apb_pwdata                (w_d_des_pwdata),
      .i_apb_pstrb                 (w_d_des_pstrb),
      .i_apb_pprot                 (w_d_des_pprot),
      .o_apb_pready                (w_d_des_pready),
      .o_apb_pslverr               (w_d_des_pslverr),
      .o_apb_prdata                (w_d_des_prdata),
      .i_protect_en                (i_protect_en),
      .i_slverr_en                 (i_slverr_en),
      .i_des_version_major         (16'(LPARA_VER_MAJOR)),
      .i_des_version_minor         (16'(LPARA_VER_MINOR)),
      .i_des_cap_kchk_en           (PARA_DES_KCHK_EN == 1),
      .i_des_cap_ks_mode           (PARA_DES_KS_MODE == 1),
      .i_des_cap_dir_mode          (2'(PARA_DES_DIR_MODE)),
      .i_des_cap_rnd2              (PARA_DES_RND_CLK == 2),
      .i_des_cap_tdes_en           (PARA_TDES_EN == 1),
      .i_des_cap_des_en            (PARA_DES_EN == 1),
      .o_des_cfg_tdes_ko           (w_r_tdes_ko),
      .o_des_cfg_cipher            (w_r_cipher),
      .i_des_sts_klim              (w_des_flags[4]),
      .i_des_sts_kdeg              (w_des_flags[3]),
      .i_des_sts_wk_k3             (w_des_flags[2]),
      .i_des_sts_wk_k2             (w_des_flags[1]),
      .i_des_sts_wk_k1             (w_des_flags[0]),
      .o_des_irq_raw_klim          (w_r_raw_klim),
      .i_hw_wdata_des_irq_raw_klim (w_g_wd_klim),
      .i_hw_we_des_irq_raw_klim    (w_g_we_klim),
      .o_des_irq_raw_kdg           (w_r_raw_kdg),
      .i_hw_wdata_des_irq_raw_kdg  (w_g_wd_kdg),
      .i_hw_we_des_irq_raw_kdg     (w_g_we_kdg),
      .o_des_irq_raw_kwk           (w_r_raw_kwk),
      .i_hw_wdata_des_irq_raw_kwk  (w_g_wd_kwk),
      .i_hw_we_des_irq_raw_kwk     (w_g_we_kwk),
      .o_des_irq_en_klim           (w_r_en_klim),
      .o_des_irq_en_kdg            (w_r_en_kdg),
      .o_des_irq_en_kwk            (w_r_en_kwk),
      .o_des_irq_inj_klim          (w_r_inj_klim),
      .o_des_irq_inj_kdg           (w_r_inj_kdg),
      .o_des_irq_inj_kwk           (w_r_inj_kwk),
      .i_des_irq_sts_klim          (w_g_sts_klim),
      .i_des_irq_sts_kdg           (w_g_sts_kdg),
      .i_des_irq_sts_kwk           (w_g_sts_kwk)
    );

    // BUS-domain glue: events, masked status, o_int_des and the forwarding of des_cfg.
    m_aesgcm_des_bus u_des_bus (
      .i_clk_bus       (i_clk_bus),
      .i_rst_n_bus     (w_rst_n_bus),
      .i_des_flags     (w_des_flags),
      .i_des_early_vld (w_des_early_vld),
      .i_des_sts_vld   (w_des_sts_vld),
      .i_cfg_cipher    (w_r_cipher),
      .i_cfg_tdes_ko   (w_r_tdes_ko),
      .o_des_cipher    (w_des_cipher),
      .o_des_tdes_ko   (w_des_tdes_ko),
      .i_irq_en_klim   (w_r_en_klim),
      .i_irq_en_kdg    (w_r_en_kdg),
      .i_irq_en_kwk    (w_r_en_kwk),
      .i_irq_inj_klim  (w_r_inj_klim),
      .i_irq_inj_kdg   (w_r_inj_kdg),
      .i_irq_inj_kwk   (w_r_inj_kwk),
      .i_irq_raw_klim  (w_r_raw_klim),
      .i_irq_raw_kdg   (w_r_raw_kdg),
      .i_irq_raw_kwk   (w_r_raw_kwk),
      .o_hw_we_klim    (w_g_we_klim),
      .o_hw_we_kdg     (w_g_we_kdg),
      .o_hw_we_kwk     (w_g_we_kwk),
      .o_hw_wdata_klim (w_g_wd_klim),
      .o_hw_wdata_kdg  (w_g_wd_kdg),
      .o_hw_wdata_kwk  (w_g_wd_kwk),
      .o_irq_sts_klim  (w_g_sts_klim),
      .o_irq_sts_kdg   (w_g_sts_kdg),
      .o_irq_sts_kwk   (w_g_sts_kwk),
      .o_int_des       (o_int_des)
    );
  end else begin : gen_no_des
    // The option is not built: the APB signals reach u_aes_acc directly and the DES sideband idles.
    assign w_a_psel        = i_apb_psel;
    assign w_a_penable     = i_apb_penable;
    assign w_a_pwrite      = i_apb_pwrite;
    assign w_a_paddr       = i_apb_paddr;
    assign w_a_pwdata      = i_apb_pwdata;
    assign w_a_pstrb       = i_apb_pstrb;
    assign w_a_pprot       = i_apb_pprot;
    assign o_apb_pready    = w_a_pready;
    assign o_apb_prdata    = w_a_prdata;
    assign o_apb_pslverr   = w_a_pslverr;
    assign w_des_cipher    = 2'd0;
    assign w_des_tdes_ko   = 1'b0;
    assign o_int_des       = 1'b0;
  end

  // Base wrapper with the DES sideband.
  m_aesgcm_acc_axi_top #(
    .PARA_AES_LANE_NUM     (PARA_AES_LANE_NUM),
    .PARA_AES_GCM_EN       (PARA_AES_GCM_EN),
    .PARA_GCM_REL_POLICY   (PARA_GCM_REL_POLICY),
    .PARA_GHASH_ARCH       (PARA_GHASH_ARCH),
    .PARA_GHASH_DIGIT_W    (PARA_GHASH_DIGIT_W),
    .PARA_GHASH_PIPE       (PARA_GHASH_PIPE),
    .PARA_GHASH_MUL_IMPL   (PARA_GHASH_MUL_IMPL),
    .PARA_AES_ARCH         (PARA_AES_ARCH),
    .PARA_AES_SBOX_IMPL    (PARA_AES_SBOX_IMPL),
    .PARA_AES_DIR_MODE     (PARA_AES_DIR_MODE),
    .PARA_AES_RND_SPLIT    (PARA_AES_RND_SPLIT),
    .PARA_AES_KEY_EXP_ITER (PARA_AES_KEY_EXP_ITER),
    .PARA_GCM_CTX_MODE     (PARA_GCM_CTX_MODE),
    .PARA_GCM_CTX_NUM      (PARA_GCM_CTX_NUM),
    .PARA_KEY_SIDE_EN      (PARA_KEY_SIDE_EN),
    .PARA_CLK_ASYNC        (PARA_CLK_ASYNC),
    .PARA_FIFO_DEPTH       (PARA_FIFO_DEPTH),
    .PARA_FIFO_RDREG       (PARA_FIFO_RDREG),
    .PARA_DES_EN           (PARA_DES_EN),
    .PARA_TDES_EN          (PARA_TDES_EN),
    .PARA_DES_DIR_MODE     (PARA_DES_DIR_MODE),
    .PARA_DES_RND_CLK      (PARA_DES_RND_CLK),
    .PARA_DES_KS_MODE      (PARA_DES_KS_MODE),
    .PARA_DES_KCHK_EN      (PARA_DES_KCHK_EN),
    .PARA_AXI_DATA_W       (PARA_AXI_DATA_W),
    .PARA_AXI_ID_W         (PARA_AXI_ID_W),
    .PARA_AXI_ADDR_W       (PARA_AXI_ADDR_W)
  ) u_aes_acc (
    .i_clk_bus         (i_clk_bus),
    .i_rst_n_bus       (i_rst_n_bus),
    .i_clk_core        (i_clk_core),
    .i_rst_n_core      (i_rst_n_core),
    .i_apb_psel        (w_a_psel),
    .i_apb_penable     (w_a_penable),
    .i_apb_pwrite      (w_a_pwrite),
    .i_apb_paddr       (w_a_paddr),
    .i_apb_pwdata      (w_a_pwdata),
    .i_apb_pstrb       (w_a_pstrb),
    .i_apb_pprot       (w_a_pprot),
    .o_apb_pready      (w_a_pready),
    .o_apb_prdata      (w_a_prdata),
    .o_apb_pslverr     (w_a_pslverr),
    .i_protect_en      (i_protect_en),
    .i_slverr_en       (i_slverr_en),
    .o_int_aesgcm      (o_int_aesgcm),
    .o_dma_in_req      (o_dma_in_req),
    .i_dma_in_ack      (i_dma_in_ack),
    .o_dma_out_req     (o_dma_out_req),
    .i_dma_out_ack     (i_dma_out_ack),
    .i_key_side_valid  (i_key_side_valid),
    .i_key_side_size   (i_key_side_size),
    .i_key_side        (i_key_side),
    .o_key_side_ack    (o_key_side_ack),
    .i_des_cipher      (w_des_cipher),
    .i_des_tdes_ko     (w_des_tdes_ko),
    .o_des_sts_vld     (w_des_sts_vld),
    .o_des_early_vld   (w_des_early_vld),
    .o_des_flags       (w_des_flags),
    .i_gcm_secure_only (i_gcm_secure_only),
    .i_dft_scan_mode   (i_dft_scan_mode),
    .i_dft_scan_rst_n  (i_dft_scan_rst_n),
    .i_axi_awid        (i_axi_awid),
    .i_axi_awaddr      (i_axi_awaddr),
    .i_axi_awlen       (i_axi_awlen),
    .i_axi_awsize      (i_axi_awsize),
    .i_axi_awburst     (i_axi_awburst),
    .i_axi_awvalid     (i_axi_awvalid),
    .o_axi_awready     (o_axi_awready),
    .i_axi_wdata       (i_axi_wdata),
    .i_axi_wstrb       (i_axi_wstrb),
    .i_axi_wlast       (i_axi_wlast),
    .i_axi_wvalid      (i_axi_wvalid),
    .o_axi_wready      (o_axi_wready),
    .o_axi_bid         (o_axi_bid),
    .o_axi_bresp       (o_axi_bresp),
    .o_axi_bvalid      (o_axi_bvalid),
    .i_axi_bready      (i_axi_bready),
    .i_axi_arid        (i_axi_arid),
    .i_axi_araddr      (i_axi_araddr),
    .i_axi_arlen       (i_axi_arlen),
    .i_axi_arsize      (i_axi_arsize),
    .i_axi_arburst     (i_axi_arburst),
    .i_axi_arvalid     (i_axi_arvalid),
    .o_axi_arready     (o_axi_arready),
    .o_axi_rid         (o_axi_rid),
    .o_axi_rdata       (o_axi_rdata),
    .o_axi_rresp       (o_axi_rresp),
    .o_axi_rlast       (o_axi_rlast),
    .o_axi_rvalid      (o_axi_rvalid),
    .i_axi_rready      (i_axi_rready)
  );

endmodule
