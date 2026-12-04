# old cut using the project round module directly
s=open("lanes.sv").read()
s+="""
module lane_old(input wire clk, input wire clear, input wire accept, input wire take, input wire step, input wire half,
  input wire dec, input wire fin, input wire [127:0] i_data, input wire [127:0] ik, input wire [127:0] ik_init, output reg [127:0] reg_state);
wire [127:0] ra, rb, rout;
m_aes128_256_aes_round #(.PARA_AES_ROUND_PART(1),.PARA_AES_SBOX_IMPL(1),.PARA_AES_DIR_MODE(0)) ua(.i_state(reg_state),.i_round_key(128'd0),.o_state(ra),.i_final(1'b0),.i_decipher(dec));
m_aes128_256_aes_round #(.PARA_AES_ROUND_PART(2),.PARA_AES_SBOX_IMPL(1),.PARA_AES_DIR_MODE(0)) ub(.i_state(reg_state),.i_round_key(ik),.o_state(rb),.i_final(fin),.i_decipher(dec));
assign rout = half ? rb : ra;
always @(posedge clk) begin
  if (clear) reg_state <= 0;
  else if (accept) reg_state <= i_data ^ ik_init;
  else if (take) reg_state <= 0;
  else if (step) reg_state <= rout;
end
endmodule
"""
open("lanes.sv","w").write(s)
