/*
 * Project      : AES-128/AES-256 ECB/CBC/CFB/OFB/CTR
 * Author       : Nguyen Hung Quan (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-03
 * Description  : Iterative AES-128/AES-256 key expansion. A step derives the next 128-bit round key
 *                from a window of the two previous round keys with one SubWord (four S-boxes);
 *                PARA_AES_KEY_EXP_ITER steps are chained in one clock, so a schedule needs
 *                ceil((steps + 1) / PARA_AES_KEY_EXP_ITER) clocks. Round keys 0 and 1 of AES-256
 *                and round key 0 of AES-128 are the key itself, written by the core at the start.
 *                Step numbering: round key n is produced by group (n - 2) / ITER + 1, slot
 *                (n - 2) mod ITER, so that the slot of a round key does not depend on the key size;
 *                AES-128 produces round key 1 in group 0, slot ITER - 1.
 *                o_wr_en[n] enables the write of round key n with
 *                o_step_key[(n - 2) mod ITER].
 */
`timescale 1ns/1ps

module m_aes128_256_key_expand_iter #(
  // Parameter Description: key-expansion steps chained in one clock.
  // Parameter values: 1 to 13; default is 1.
  // Parameter unit: step
  parameter logic [31:0] PARA_AES_KEY_EXP_ITER = 1,
  // Parameter Description: S-box implementation, 0 = table, 1 = composite field.
  // Parameter values: 0 or 1; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_AES_SBOX_IMPL = 0,
  localparam logic [31:0] LPARA_AES128_LAST_KEY_IDX = 10,
  localparam logic [31:0] LPARA_AES256_LAST_KEY_IDX = 14,
  localparam logic [31:0] LPARA_AES_ITER = PARA_AES_KEY_EXP_ITER
) (
  // Clock, reset, and clear
  input  wire                           i_clk_core,
  input  wire                           i_rst_n_core,
  input  wire                           i_clear,

  // Start with the configured key
  input  wire                           i_start,
  input  wire                           i_key_size,
  input  wire  [255:0]                  i_key,

  // Schedule write interface
  output logic                          o_busy,
  output logic [14:0]                   o_wr_en,
  output logic [LPARA_AES_ITER*128-1:0] o_step_key
);

  // Internal signal declarations
  logic         reg_busy;
  logic         reg_key_size;
  logic [3:0]   reg_grp;
  logic [127:0] reg_win_p2;
  logic [127:0] reg_win_p1;
  logic [3:0]   w_last_grp;
  logic [127:0] w_slot_p2 [LPARA_AES_ITER:0];
  logic [127:0] w_slot_p1 [LPARA_AES_ITER:0];

  // Last group: the group of the last round key (10 or 14).
  assign w_last_grp = reg_key_size ? 4'((LPARA_AES256_LAST_KEY_IDX - 2) / LPARA_AES_ITER + 1)
                                   : 4'((LPARA_AES128_LAST_KEY_IDX - 2) / LPARA_AES_ITER + 1);
  assign o_busy = reg_busy;

  assign w_slot_p2[0] = reg_win_p2;
  assign w_slot_p1[0] = reg_win_p1;

  // Rcon of the round key n (even n of AES-256 uses Rcon[n / 2], AES-128 uses Rcon[n]), as the
  // byte that is added to the most significant byte of the first word.
  function automatic logic [7:0] f_rcon(input logic [4:0] i_n, input logic i_size);
    logic [3:0] w_idx;
    begin
      w_idx = i_size ? 4'(i_n >> 1) : 4'(i_n);
      case (w_idx)
        4'd1:    f_rcon = 8'h01;
        4'd2:    f_rcon = 8'h02;
        4'd3:    f_rcon = 8'h04;
        4'd4:    f_rcon = 8'h08;
        4'd5:    f_rcon = 8'h10;
        4'd6:    f_rcon = 8'h20;
        4'd7:    f_rcon = 8'h40;
        4'd8:    f_rcon = 8'h80;
        4'd9:    f_rcon = 8'h1b;
        4'd10:   f_rcon = 8'h36;
        default: f_rcon = 8'h00;
      endcase
    end
  endfunction

  for (genvar gen_slot = 0; gen_slot < LPARA_AES_ITER; gen_slot++) begin : gen_slot
    logic [6:0]   w_np;
    logic [4:0]   w_n;
    logic         w_en;
    logic         w_rot;
    logic [31:0]  w_sub;
    logic [31:0]  w_t;
    logic [127:0] w_base;
    logic [127:0] w_new;
    logic [31:0]  w_x0;
    logic [31:0]  w_x1;
    logic [31:0]  w_x2;
    logic [31:0]  w_x3;

    // Round key index of this slot: n = (group - 1) * ITER + slot + 2, computed as np - ITER so
    // that it stays unsigned (group 0 gives n <= 1, which only AES-128 uses for n = 1).
    assign w_np = 7'(reg_grp * 7'(LPARA_AES_ITER) + 7'(gen_slot + 2));
    assign w_n  = 5'(w_np - 7'(LPARA_AES_ITER));

    // A slot is productive for round keys 1 (AES-128 only) up to the last round key.
    always_comb begin : p_com_slot_en
      w_en = 1'b0;
      if (reg_busy) begin
        if (reg_key_size) begin
          if ((w_np >= 7'(LPARA_AES_ITER + 2)) &&
              ((w_np - 7'(LPARA_AES_ITER)) <= 7'(LPARA_AES256_LAST_KEY_IDX)))
            w_en = 1'b1;
        end else begin
          if ((w_np >= 7'(LPARA_AES_ITER + 1)) &&
              ((w_np - 7'(LPARA_AES_ITER)) <= 7'(LPARA_AES128_LAST_KEY_IDX)))
            w_en = 1'b1;
        end
      end
    end

    // AES-128 and even round keys of AES-256 rotate and add Rcon; odd round keys of AES-256 only
    // substitute.
    assign w_rot = reg_key_size ? ~w_n[0] : 1'b1;

    // Base words: AES-128 adds to the previous round key, AES-256 to the one before it.
    assign w_base = reg_key_size ? w_slot_p2[gen_slot] : w_slot_p1[gen_slot];

    for (genvar gen_byte = 0; gen_byte < 4; gen_byte++) begin : gen_sbox
      m_aes128_256_sbox #(
        .PARA_AES_SBOX_IMPL (PARA_AES_SBOX_IMPL),
        .PARA_AES_SBOX_DIR  (32'd1)
      ) u_aes128_256_sbox (
        .i_x   (w_slot_p1[gen_slot][gen_byte * 8 +: 8]),
        .i_dec (1'b0),
        .o_y   (w_sub[gen_byte * 8 +: 8])
      );
    end

    // SubWord(RotWord(w)) = RotWord(SubWord(w)); Rcon is added to the first byte.
    assign w_t = w_rot ? ({w_sub[23:0], w_sub[31:24]} ^ {f_rcon(w_n, reg_key_size), 24'd0})
                       : w_sub;

    // Words are chained as x0 = b0 + t, x1 = b1 + x0, ...; the prefix sums do not wait for t.
    assign w_x0 = w_base[127:96] ^ w_t;
    assign w_x1 = w_base[95:64] ^ w_base[127:96] ^ w_t;
    assign w_x2 = w_base[63:32] ^ w_base[95:64] ^ w_base[127:96] ^ w_t;
    assign w_x3 = w_base[31:0] ^ w_base[63:32] ^ w_base[95:64] ^ w_base[127:96] ^ w_t;
    assign w_new = {w_x0, w_x1, w_x2, w_x3};

    assign o_step_key[gen_slot * 128 +: 128] = w_new;

    // Window after this slot; an idle slot passes the window on.
    assign w_slot_p1[gen_slot + 1] = w_en ? w_new : w_slot_p1[gen_slot];
    assign w_slot_p2[gen_slot + 1] = w_en ? (reg_key_size ? w_slot_p1[gen_slot]
                                                           : w_slot_p2[gen_slot])
                                          : w_slot_p2[gen_slot];
  end

  // Write enable of each round key: n is produced in group (n - 2) / ITER + 1 of its key size.
  always_comb begin : p_com_wr_en
    o_wr_en = '0;
    for (int idx = 1; idx <= 14; idx++) begin
      if (reg_busy && (reg_grp == 4'((idx - 2 + LPARA_AES_ITER) / LPARA_AES_ITER))) begin
        if (idx == 1)
          o_wr_en[idx] = ~reg_key_size;
        else if (idx <= LPARA_AES128_LAST_KEY_IDX)
          o_wr_en[idx] = 1'b1;
        else
          o_wr_en[idx] = reg_key_size;
      end
    end
  end

  // Expansion control and the working window. The window holds key material and is cleared when
  // the schedule is complete and on zeroize.
  always_ff @(posedge i_clk_core, negedge i_rst_n_core) begin : p_ff_expand
    if (!i_rst_n_core) begin
      reg_busy     <= 1'b0;
      reg_key_size <= 1'b0;
      reg_grp      <= '0;
      reg_win_p2   <= '0;
      reg_win_p1   <= '0;
    end else begin
      casez ({i_clear, i_start, reg_busy})
        3'b1??: begin
          reg_busy     <= 1'b0;
          reg_key_size <= 1'b0;
          reg_grp      <= '0;
          reg_win_p2   <= '0;
          reg_win_p1   <= '0;
        end
        3'b01?: begin
          reg_busy     <= 1'b1;
          reg_key_size <= i_key_size;
          // AES-256 has round keys 0 and 1 in the key; its first group is group 1.
          reg_grp      <= i_key_size ? 4'd1 : 4'd0;
          reg_win_p2   <= i_key[255:128];
          reg_win_p1   <= i_key[127:0];
        end
        3'b001: begin
          reg_win_p2 <= w_slot_p2[LPARA_AES_ITER];
          reg_win_p1 <= w_slot_p1[LPARA_AES_ITER];
          if (reg_grp == w_last_grp) begin
            reg_busy   <= 1'b0;
            reg_grp    <= '0;
            reg_win_p2 <= '0;
            reg_win_p1 <= '0;
          end else begin
            reg_grp <= reg_grp + 4'd1;
          end
        end
        default: begin
        end
      endcase
    end
  end

endmodule
