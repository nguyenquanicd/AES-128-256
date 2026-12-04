src=open("C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes128_256/m_aes128_256_sbox.sv").read().splitlines()
start=next(i for i,l in enumerate(src) if "GF(2^4) multiply" in l)
end=max(i for i,l in enumerate(src) if l.strip()=="endfunction")
fn="\n".join(src[start:end+1])
rnd=open("C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes128_256/m_aes128_256_aes_round.sv").read().splitlines()
rs=next(i for i,l in enumerate(rnd) if "Shift AES rows left" in l)
re_=next(i for i,l in enumerate(rnd) if "Part A: byte substitution" in l)
rfn="\n".join(rnd[rs:re_])
HDR=f"{fn}\n{rfn}\n"
def stage1(name, isr=True):
    return f"""
module {name}(input wire [127:0] s, input wire dec, output reg [127:0] v);
{HDR}
reg [127:0] sub_in;
reg [7:0] u,n_; reg [3:0] a,b,n;
always @* begin
  sub_in = {"dec ? f_inv_shift_rows(s) : s" if isr else "s"};
  for (int i=0;i<16;i++) begin
    u = dec ? f_map_in_dec(sub_in[i*8+:8] ^ 8'h63) : f_map_in_fwd(sub_in[i*8+:8]);
    a=u[7:4]; b=u[3:0];
    n = f_inv16(f_mul16(f_mul16(a, a), 4'h8) ^ f_mul16(a, b) ^ f_mul16(b, b));
    v[i*8+:8] = {{f_mul16(a, n), f_mul16(a ^ b, n)}};
  end
end
endmodule
"""
def stage2(name, isr_here=False):
    return f"""
module {name}(input wire [127:0] v, input wire [127:0] k, input wire fin, input wire dec, output reg [127:0] o);
{HDR}
reg [127:0] sub_out, part_a, w_mix_in, w_mix_out, w_core, w_kst;
always @* begin
  for (int i=0;i<16;i++) sub_out[i*8+:8] = dec ? f_map_out_dec(v[i*8+:8]) : (f_map_out_fwd(v[i*8+:8]) ^ 8'h63);
  part_a = dec ? sub_out : f_shift_rows(sub_out);
  w_kst = part_a ^ k;
  w_mix_in = dec ? w_kst : part_a;
  if (dec) for (int idx=0; idx<4; idx++) w_mix_in[idx*32 +: 32] = f_inv_pre_column(w_kst[idx*32 +: 32]);
  for (int idx=0; idx<4; idx++) w_mix_out[idx*32 +: 32] = f_mix_column(w_mix_in[idx*32 +: 32]);
  if (fin) w_core = dec ? w_kst : part_a; else w_core = w_mix_out;
  o = dec ? w_core : (w_core ^ k);
end
endmodule
"""
# three-phase: stage1a = ISR+in-map+core half1 (needs to export u and d); stage1b = core half2 ; stage2 as above
three=f"""
module st3a(input wire [127:0] s, input wire dec, output reg [127:0] u_o, output reg [63:0] d_o);
{HDR}
reg [127:0] sub_in; reg [7:0] u; reg [3:0] a,b;
always @* begin
  sub_in = dec ? f_inv_shift_rows(s) : s;
  for (int i=0;i<16;i++) begin
    u = dec ? f_map_in_dec(sub_in[i*8+:8] ^ 8'h63) : f_map_in_fwd(sub_in[i*8+:8]);
    a=u[7:4]; b=u[3:0];
    u_o[i*8+:8]=u;
    d_o[i*4+:4] = f_mul16(f_mul16(a, a), 4'h8) ^ f_mul16(a, b) ^ f_mul16(b, b);
  end
end
endmodule
module st3b(input wire [127:0] u_i, input wire [63:0] d_i, output reg [127:0] v);
{HDR}
reg [3:0] a,b,n;
always @* for (int i=0;i<16;i++) begin
  a=u_i[i*8+4+:4]; b=u_i[i*8+:4]; n=f_inv16(d_i[i*4+:4]);
  v[i*8+:8] = {{f_mul16(a, n), f_mul16(a ^ b, n)}};
end
endmodule
"""
# whole current round (half A+B both dirs) reference
ref=f"""
module st_ref(input wire [127:0] s, input wire [127:0] k, input wire fin, input wire dec, output wire [127:0] o);
wire [127:0] v;
st1 u1(.s(s),.dec(dec),.v(v));
st2 u2(.v(v),.k(k),.fin(fin),.dec(dec),.o(o));
endmodule
"""
open("stages.sv","w").write(stage1("st1")+stage2("st2")+three+ref)
