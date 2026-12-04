exec(open("genstages.py").read().split("# three-phase")[0].replace('open("stages.sv"','#'))
lane_common=lambda body: f"""
module {body[0]}(input wire clk, input wire clear, input wire accept, input wire take, input wire step, input wire half,
  input wire dec, input wire fin, input wire [127:0] i_data, input wire [127:0] ik, input wire [127:0] ik_init, output reg [127:0] reg_state);
wire [127:0] ra, rb, rout;
{body[1]}
always @(posedge clk) begin
  if (clear) reg_state <= 0;
  else if (accept) reg_state <= i_data ^ ik_init;
  else if (take) reg_state <= 0;
  else if (step) reg_state <= rout;
end
endmodule
"""
# old cut: A = ISR + full sbox + SR ; B = mix. Build from RTL round module pieces: reuse st1/st2 for the new cut
new=("lane_new",
"""
 wire [127:0] v1, o2;
 st1 u1(.s(reg_state),.dec(dec),.v(v1));
 st2 u2(.v(reg_state),.k(ik),.fin(fin),.dec(dec),.o(o2));
 assign rout = half ? o2 : v1;
""")
open("lanes.sv","w").write(stage1("st1")+stage2("st2")+lane_common(new))
