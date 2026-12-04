src=open("C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes128_256/m_aes128_256_sbox.sv").read().splitlines()
start=next(i for i,l in enumerate(src) if "GF(2^4) multiply" in l)
end=max(i for i,l in enumerate(src) if l.strip()=="endfunction")
fn="\n".join(src[start:end+1])
rnd=open("C:/HQuan/102_MyGithub/AES-128-256/rtl/ht_aes128_256/m_aes128_256_aes_round.sv").read().splitlines()
rs=next(i for i,l in enumerate(rnd) if "Multiply one byte by x" in l)
re_=next(i for i,l in enumerate(rnd) if "Part A: byte substitution" in l)
rfn="\n".join(rnd[rs:re_])
out=f"""
module p_in(input wire [7:0] i_x, input wire i_dec, output wire [7:0] o_u);
{fn}
assign o_u = i_dec ? f_map_in_dec(i_x ^ 8'h63) : f_map_in_fwd(i_x);
endmodule
module p_core(input wire [7:0] u, output wire [7:0] v);
{fn}
wire [3:0] a=u[7:4], b=u[3:0]; wire [3:0] n;
assign n = f_inv16(f_mul16(f_mul16(a, a), 4'h8) ^ f_mul16(a, b) ^ f_mul16(b, b));
assign v = {{f_mul16(a, n), f_mul16(a ^ b, n)}};
endmodule
module p_core_half1(input wire [7:0] u, output wire [3:0] d);
{fn}
wire [3:0] a=u[7:4], b=u[3:0];
assign d = f_mul16(f_mul16(a, a), 4'h8) ^ f_mul16(a, b) ^ f_mul16(b, b);
endmodule
module p_core_half2(input wire [7:0] u, input wire [3:0] d, output wire [7:0] v);
{fn}
wire [3:0] a=u[7:4], b=u[3:0]; wire [3:0] n = f_inv16(d);
assign v = {{f_mul16(a, n), f_mul16(a ^ b, n)}};
endmodule
module p_out(input wire [7:0] v, input wire i_dec, output wire [7:0] o_y);
{fn}
assign o_y = i_dec ? f_map_out_dec(v) : (f_map_out_fwd(v) ^ 8'h63);
endmodule
module p_mixb(input wire [127:0] s, input wire [127:0] k, input wire fin, input wire dec, output reg [127:0] o);
{rfn}
reg [127:0] w_mix_in, w_mix_out, w_core, w_kst;
always @* begin
  w_kst = s ^ k;
  w_mix_in = dec ? w_kst : s;
  if (dec) for (int idx=0; idx<4; idx++) w_mix_in[idx*32 +: 32] = f_inv_pre_column(w_kst[idx*32 +: 32]);
  for (int idx=0; idx<4; idx++) w_mix_out[idx*32 +: 32] = f_mix_column(w_mix_in[idx*32 +: 32]);
  if (fin) w_core = dec ? w_kst : s; else w_core = w_mix_out;
  o = dec ? w_core : (w_core ^ k);
end
endmodule
module p_mixcols(input wire [127:0] s, input wire dec, output reg [127:0] o);
{rfn}
reg [127:0] w_mix_in;
always @* begin
  w_mix_in = s;
  if (dec) for (int idx=0; idx<4; idx++) w_mix_in[idx*32 +: 32] = f_inv_pre_column(s[idx*32 +: 32]);
  for (int idx=0; idx<4; idx++) o[idx*32 +: 32] = f_mix_column(w_mix_in[idx*32 +: 32]);
end
endmodule
"""
open("pieces.sv","w").write(out)
