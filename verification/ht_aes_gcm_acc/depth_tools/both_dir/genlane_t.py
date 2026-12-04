"""Lane prototypes of option T (tower basis): lane_t2 (two clocks), lane_t1 (one clock), lane_t2k (key mux in the stage).
Needs rnd_t.sv from tower.py (run `python tower.py` first)."""
s = open("rnd_t.sv").read()
head = s.split("module rnd_t")[0]
net = s.split("  wire [127:0] next_f,next_d,fin_f,fin_d;\n")[1].split("  assign nxt")[0]
REG = """
  always @(posedge clk) begin
    if (clear) reg_state <= 0;
    else if (accept) reg_state <= i_data ^ ik_init;
    else if (take) reg_state <= 0;
    else if (step) reg_state <= rout;
  end
endmodule
"""
core = """  for (genvar i=0;i<16;i++) begin: g
    p_core uc(.u(u[8*i+:8]),.v(vc[8*i+:8]));
  end
"""
t2 = f"""
module lane_t2(input wire clk, input wire clear, input wire accept, input wire take, input wire step, input wire half,
  input wire dec, input wire fin, input wire [127:0] i_data, input wire [127:0] k, input wire [127:0] ik_init, output reg [127:0] reg_state);
  wire [127:0] vc; wire [127:0] u = reg_state; wire [127:0] v = reg_state;
{core}  wire [127:0] next_f,next_d,fin_f,fin_d;
{net}  wire [127:0] nxt = dec ? next_d : next_f;
  wire [127:0] y   = dec ? fin_d : fin_f;
  wire [127:0] rout = half ? (fin ? y : nxt) : vc;
{REG}"""
t1 = f"""
module lane_t1(input wire clk, input wire clear, input wire accept, input wire take, input wire step,
  input wire dec, input wire fin, input wire [127:0] i_data, input wire [127:0] k, input wire [127:0] ik_init, output reg [127:0] reg_state);
  wire [127:0] v; wire [127:0] vc = v; wire [127:0] u = reg_state;
  for (genvar i=0;i<16;i++) begin: g
    p_core uc(.u(u[8*i+:8]),.v(v[8*i+:8]));
  end
  wire [127:0] next_f,next_d,fin_f,fin_d;
{net}  wire [127:0] nxt = dec ? next_d : next_f;
  wire [127:0] y   = dec ? fin_d : fin_f;
  wire [127:0] rout = fin ? y : nxt;
{REG}"""
t2k = t2.replace("module lane_t2(", "module lane_t2k(").replace(
    "input wire [127:0] k,", "input wire [2047:0] rks, input wire [3:0] kidx,").replace(
    "  wire [127:0] vc;", "  wire [127:0] k = rks[kidx*128 +: 128];\n  wire [127:0] vc;")
open("lane_t.sv", "w").write(head + t2 + t1 + t2k)
