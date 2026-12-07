/*
 * Project      : APB Decoder Generator
 * Author       : qtt\pc (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-07
 * Description  : APB4 decoder with 2 slave(s): window match, local address, response.
 */
`timescale 1ns/1ps

module m_vlsit_apbdec #(
  // Window of every slave (first and last byte, inclusive) and port width
  localparam logic [31:0] LPARA_AES_END = 32'h00000FFF,
  localparam logic [31:0] LPARA_AES_W = 12,
  localparam logic [31:0] LPARA_DES_START = 32'h00001000,
  localparam logic [31:0] LPARA_DES_END = 32'h000010FF,
  localparam logic [31:0] LPARA_DES_W = 8
) (
  // APB4 requester side
  input  wire  [15:0] i_paddr,
  input  wire  [2:0]  i_pprot,
  input  wire         i_psel,
  input  wire         i_penable,
  input  wire         i_pwrite,
  input  wire  [31:0] i_pwdata,
  input  wire  [3:0]  i_pstrb,
  output logic        o_pready,
  output logic [31:0] o_prdata,
  output logic        o_pslverr,

  // Response to an address that belongs to no slave: 1 = error, 0 = ready only
  input  wire         i_unmapped_err_en,

  // Slave 0: aes 0x0 to 0xFFF (AES-GCM CSR window, 4 KB)
  output logic        o_psel_aes,
  output logic        o_penable_aes,
  output logic        o_pwrite_aes,
  output logic [11:0] o_paddr_aes,
  output logic [31:0] o_pwdata_aes,
  output logic [3:0]  o_pstrb_aes,
  output logic [2:0]  o_pprot_aes,
  input  wire         i_pready_aes,
  input  wire         i_pslverr_aes,
  input  wire  [31:0] i_prdata_aes,

  // Slave 1: des 0x1000 to 0x10FF (DES CSR window, 256 B)
  output logic        o_psel_des,
  output logic        o_penable_des,
  output logic        o_pwrite_des,
  output logic [7:0]  o_paddr_des,
  output logic [31:0] o_pwdata_des,
  output logic [3:0]  o_pstrb_des,
  output logic [2:0]  o_pprot_des,
  input  wire         i_pready_des,
  input  wire         i_pslverr_des,
  input  wire  [31:0] i_prdata_des
);

  logic [1:0] w_sel;
  logic [1:0] w_psel;
  logic w_unmapped;
  logic w_pready_sel;
  logic w_pslverr_sel;
  logic [31:0] w_prdata_sel;

  // Window match: the address is inside [START, END] of the slave, all address bits compared.
  assign w_sel[0] = (i_paddr <= LPARA_AES_END[15:0]);
  assign w_sel[1] = (i_paddr >= LPARA_DES_START[15:0]) &
                  (i_paddr <= LPARA_DES_END[15:0]);

  // PSEL of a slave is the window match gated with the requester select.
  assign w_psel = w_sel & {2{i_psel}};

  // No window matches the address: the decoder answers the transfer itself.
  assign w_unmapped = ~(|w_sel);

  // Response of the selected slave. The select is one-hot, so one branch matches; no match is the
  // unmapped case: ready at once and no data.
  always_comb begin : p_com_resp_sel
    w_pready_sel  = 1'b1;
    w_pslverr_sel = 1'b0;
    w_prdata_sel  = 32'd0;
    casez (w_sel)
      2'b?1: begin
        w_pready_sel  = i_pready_aes;
        w_pslverr_sel = i_pslverr_aes;
        w_prdata_sel  = i_prdata_aes;
      end
      2'b10: begin
        w_pready_sel  = i_pready_des;
        w_pslverr_sel = i_pslverr_des;
        w_prdata_sel  = i_prdata_des;
      end
      default: begin
        w_pready_sel  = 1'b1;
        w_pslverr_sel = 1'b0;
        w_prdata_sel  = 32'd0;
      end
    endcase
  end

  // Ready and read data of the requester side are those of the selected slave.
  assign o_pready = w_pready_sel;
  assign o_prdata = w_prdata_sel;

  // PSLVERR is valid only in the last cycle of a transfer (PSEL, PENABLE and PREADY high). An
  // unmapped address takes the value of the pin; a mapped address takes the slave error.
  assign o_pslverr = i_psel & i_penable & w_pready_sel &
                     (w_unmapped ? i_unmapped_err_en : w_pslverr_sel);

  // Local address of every slave.
  // Address Rebase = 1: the slave sees the offset inside its window. The subtraction is
  // done modulo 2^W, which gives the low W bits of (i_paddr - START).
  assign o_paddr_aes = i_paddr[LPARA_AES_W-1:0];
  assign o_paddr_des = i_paddr[LPARA_DES_W-1:0] -
                         LPARA_DES_START[LPARA_DES_W-1:0];

  // Select of every slave; the other attributes reach every slave unchanged.
  assign o_psel_aes = w_psel[0];
  assign o_penable_aes = i_penable & w_psel[0];
  assign o_pwrite_aes = i_pwrite;
  assign o_pwdata_aes = i_pwdata;
  assign o_pstrb_aes = i_pstrb;
  assign o_pprot_aes = i_pprot;
  assign o_psel_des = w_psel[1];
  assign o_penable_des = i_penable & w_psel[1];
  assign o_pwrite_des = i_pwrite;
  assign o_pwdata_des = i_pwdata;
  assign o_pstrb_des = i_pstrb;
  assign o_pprot_des = i_pprot;

endmodule
