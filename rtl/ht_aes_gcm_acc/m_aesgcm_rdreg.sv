/*
 * Project      : AES-GCM Accelerator
 * Author       : Nguyen Hung Quan and Claude (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-05
 * Description  : Two-entry output stage of the show-ahead read side of a library FIFO (logic-depth
 *                program, spec 13.5, DEC-050..052). The library read enable no longer depends on
 *                the consumer read enable: the stage takes an entry from the library whenever the
 *                library is not empty and the stage has a free entry, and the consumer sees the
 *                stage. Two entries give full throughput (one entry per clock) with a registered
 *                handshake. The stage is cleared while the library read side is blocked by its
 *                software reset (library output o_rd_blk), so no entry survives a flush. The added
 *                latency is one clock of the read domain (spec C8). With PARA_STAGE = 0 the module
 *                is a wire-through (no flop), so the wrappers instantiate it unconditionally.
 *                Sequential module.
 * Decisions    : DEC-050, DEC-052 (spec section 20).
 */
`timescale 1ns/1ps

module m_aesgcm_rdreg #(
  // Parameter Description: width of one entry.
  // Parameter values: 1 or more; default is 8.
  // Parameter unit: bit
  parameter logic [31:0] PARA_DATA_W = 8,
  // Parameter Description: 1 = two-entry stage, 0 = wire-through (PARA_FIFO_RDREG of the top).
  // Parameter values: 0 or 1; default is 1.
  // Parameter unit: none
  parameter logic [31:0] PARA_STAGE = 1
) (
  // Read clock and reset
  input  wire                    i_clk_rd,
  input  wire                    i_rst_n_rd,

  // Library side (show-ahead FIFO read port)
  input  wire                    i_lib_empty,
  input  wire                    i_lib_blk,
  input  wire  [PARA_DATA_W-1:0] i_lib_data,
  output logic                   o_lib_rd_en,

  // Consumer side (show-ahead)
  input  wire                    i_rd_en,
  output logic [PARA_DATA_W-1:0] o_rd_data,
  output logic                   o_empty,

  // Number of entries held by the stage (0 to 2)
  output logic [1:0]             o_cnt
);

  if (PARA_STAGE == 1) begin : gen_stage
    // Internal signal declarations
    logic                   reg_v0;
    logic                   reg_v1;
    logic [PARA_DATA_W-1:0] reg_d0;
    logic [PARA_DATA_W-1:0] reg_d1;
    logic                   w_push;
    logic                   w_pop;

    // The library is read when it has an entry and the stage has a free one. The library empty
    // flag already includes the software-reset block.
    assign o_lib_rd_en = ~i_lib_empty & ~(reg_v0 & reg_v1);
    assign w_push      = o_lib_rd_en;
    assign w_pop       = i_rd_en & reg_v0 & ~i_lib_blk;

    // The consumer sees empty while the library is blocked, so an entry that is still in the
    // stage in the first blocked cycle is not read.
    assign o_empty   = ~reg_v0 | i_lib_blk;
    assign o_rd_data = reg_d0;
    assign o_cnt     = {reg_v0 & reg_v1, reg_v0 ^ reg_v1};

    // Valid bits: control state, asynchronously reset to 0, cleared while the library is blocked.
    always_ff @(posedge i_clk_rd, negedge i_rst_n_rd) begin : p_ff_val
      if (!i_rst_n_rd) begin
        reg_v0 <= 1'b0;
        reg_v1 <= 1'b0;
      end else begin
        casez ({i_lib_blk, w_pop, w_push})
          3'b1??: begin
            reg_v0 <= 1'b0;
            reg_v1 <= 1'b0;
          end
          3'b01?: begin
            reg_v0 <= reg_v1 | w_push;
            reg_v1 <= reg_v1 & w_push;
          end
          3'b001: begin
            reg_v0 <= 1'b1;
            reg_v1 <= reg_v0;
          end
          default: begin
            reg_v0 <= reg_v0;
            reg_v1 <= reg_v1;
          end
        endcase
      end
    end

    // Data registers: written only with valid data, no reset needed.
    always_ff @(posedge i_clk_rd) begin : p_ff_dat
      if (w_pop) begin
        reg_d0 <= reg_v1 ? reg_d1 : i_lib_data;
        reg_d1 <= i_lib_data;
      end else if (w_push) begin
        if (!reg_v0)
          reg_d0 <= i_lib_data;
        else
          reg_d1 <= i_lib_data;
      end
    end
  end else begin : gen_pass
    // No stage: the consumer drives the library read port directly.
    assign o_lib_rd_en = i_rd_en;
    assign o_empty     = i_lib_empty;
    assign o_rd_data   = i_lib_data;
    assign o_cnt       = 2'd0;
  end

endmodule
