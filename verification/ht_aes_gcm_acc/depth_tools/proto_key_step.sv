module kx_chain(input wire [127:0] w, input wire [7:0] rcon, output wire [127:0] n);
  wire [31:0] w0=w[127:96], w1=w[95:64], w2=w[63:32], w3=w[31:0];
  wire [31:0] rot={w3[23:0],w3[31:24]};
  wire [31:0] s;
  for (genvar i=0;i<4;i++) begin: g
    m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(1),.PARA_AES_SBOX_DIR(1)) u(.i_x(rot[8*i+:8]),.i_dec(1'b0),.o_y(s[8*i+:8]));
  end
  wire [31:0] t={s[31:24]^rcon,s[23:0]};
  wire [31:0] n0=w0^t, n1=w1^n0, n2=w2^n1, n3=w3^n2;
  assign n={n0,n1,n2,n3};
endmodule
module kx_prefix(input wire [127:0] w, input wire [7:0] rcon, output wire [127:0] n);
  wire [31:0] w0=w[127:96], w1=w[95:64], w2=w[63:32], w3=w[31:0];
  wire [31:0] rot={w3[23:0],w3[31:24]};
  wire [31:0] s;
  for (genvar i=0;i<4;i++) begin: g
    m_aes128_256_sbox #(.PARA_AES_SBOX_IMPL(1),.PARA_AES_SBOX_DIR(1)) u(.i_x(rot[8*i+:8]),.i_dec(1'b0),.o_y(s[8*i+:8]));
  end
  wire [31:0] t={s[31:24]^rcon,s[23:0]};
  wire [31:0] p0=w0, p1=w0^w1, p2=w0^w1^w2, p3=w0^w1^w2^w3;
  assign n={t^p0,t^p1,t^p2,t^p3};
endmodule
