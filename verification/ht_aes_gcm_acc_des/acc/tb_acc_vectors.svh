  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 8; m_flags = 5'h00;
    m_key[0] = 8'h01;    m_key[1] = 8'h23;    m_key[2] = 8'h45;    m_key[3] = 8'h67;    m_key[4] = 8'h89;    m_key[5] = 8'hAB;    m_key[6] = 8'hCD;    m_key[7] = 8'hEF;    m_key[8] = 8'h00;    m_key[9] = 8'h00;    m_key[10] = 8'h00;    m_key[11] = 8'h00;    m_key[12] = 8'h00;    m_key[13] = 8'h00;    m_key[14] = 8'h00;    m_key[15] = 8'h00;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h4E; m_exp[0] = 8'h3F;    m_in[1] = 8'h6F; m_exp[1] = 8'hA4;    m_in[2] = 8'h77; m_exp[2] = 8'h0E;    m_in[3] = 8'h20; m_exp[3] = 8'h8A;
    m_in[4] = 8'h69; m_exp[4] = 8'h98;    m_in[5] = 8'h73; m_exp[5] = 8'h4D;    m_in[6] = 8'h20; m_exp[6] = 8'h48;    m_in[7] = 8'h74; m_exp[7] = 8'h15;

    run_msg("des_kat_ecb");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'hCD;    m_key[1] = 8'h61;    m_key[2] = 8'h3F;    m_key[3] = 8'h31;    m_key[4] = 8'hD9;    m_key[5] = 8'hF1;    m_key[6] = 8'h6B;    m_key[7] = 8'hDF;    m_key[8] = 8'h11;    m_key[9] = 8'h27;    m_key[10] = 8'hC5;    m_key[11] = 8'hD1;    m_key[12] = 8'hC3;    m_key[13] = 8'h87;    m_key[14] = 8'hBB;    m_key[15] = 8'hC5;    m_key[16] = 8'h1F;    m_key[17] = 8'h2F;    m_key[18] = 8'hEB;    m_key[19] = 8'h89;    m_key[20] = 8'h41;    m_key[21] = 8'h4D;    m_key[22] = 8'h35;    m_key[23] = 8'h3D;
    m_iv[0] = 8'hC2;    m_iv[1] = 8'hCE;    m_iv[2] = 8'h6F;    m_iv[3] = 8'h44;    m_iv[4] = 8'h7E;    m_iv[5] = 8'hD4;    m_iv[6] = 8'hD5;    m_iv[7] = 8'h7B;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h73; m_exp[0] = 8'h52;    m_in[1] = 8'h78; m_exp[1] = 8'hE4;    m_in[2] = 8'hA6; m_exp[2] = 8'h3B;    m_in[3] = 8'h61; m_exp[3] = 8'h45;
    m_in[4] = 8'hC9; m_exp[4] = 8'h30;    m_in[5] = 8'h35; m_exp[5] = 8'h2B;    m_in[6] = 8'h18; m_exp[6] = 8'hC7;    m_in[7] = 8'h7C; m_exp[7] = 8'hF3;
    m_in[8] = 8'h07; m_exp[8] = 8'hC5;    m_in[9] = 8'hE4; m_exp[9] = 8'h80;    m_in[10] = 8'hD5; m_exp[10] = 8'hFD;    m_in[11] = 8'h63; m_exp[11] = 8'h6C;
    m_in[12] = 8'h6E; m_exp[12] = 8'hAB;    m_in[13] = 8'h9B; m_exp[13] = 8'hB5;    m_in[14] = 8'hC3; m_exp[14] = 8'hB0;    m_in[15] = 8'hC4; m_exp[15] = 8'hA3;

    run_msg("c0_ko0_m0_d0_n16");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 64; m_flags = 5'h00;
    m_key[0] = 8'hB3;    m_key[1] = 8'h23;    m_key[2] = 8'h1B;    m_key[3] = 8'h59;    m_key[4] = 8'h01;    m_key[5] = 8'h8B;    m_key[6] = 8'h05;    m_key[7] = 8'hA7;    m_key[8] = 8'h45;    m_key[9] = 8'h2F;    m_key[10] = 8'h3D;    m_key[11] = 8'h43;    m_key[12] = 8'h73;    m_key[13] = 8'h05;    m_key[14] = 8'hE5;    m_key[15] = 8'h2D;    m_key[16] = 8'hCD;    m_key[17] = 8'h45;    m_key[18] = 8'h7F;    m_key[19] = 8'h35;    m_key[20] = 8'hB9;    m_key[21] = 8'hB7;    m_key[22] = 8'hD9;    m_key[23] = 8'hFF;
    m_iv[0] = 8'h97;    m_iv[1] = 8'h55;    m_iv[2] = 8'hD4;    m_iv[3] = 8'hC1;    m_iv[4] = 8'h3A;    m_iv[5] = 8'h90;    m_iv[6] = 8'h29;    m_iv[7] = 8'h31;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hF1; m_exp[0] = 8'hBE;    m_in[1] = 8'h1A; m_exp[1] = 8'h0F;    m_in[2] = 8'hE6; m_exp[2] = 8'h56;    m_in[3] = 8'h51; m_exp[3] = 8'hAB;
    m_in[4] = 8'h07; m_exp[4] = 8'hF0;    m_in[5] = 8'h05; m_exp[5] = 8'h6D;    m_in[6] = 8'h06; m_exp[6] = 8'h7D;    m_in[7] = 8'hA6; m_exp[7] = 8'h88;
    m_in[8] = 8'h8A; m_exp[8] = 8'hF1;    m_in[9] = 8'h02; m_exp[9] = 8'hFA;    m_in[10] = 8'hF0; m_exp[10] = 8'h4D;    m_in[11] = 8'hE1; m_exp[11] = 8'h4A;
    m_in[12] = 8'h61; m_exp[12] = 8'hC8;    m_in[13] = 8'hAF; m_exp[13] = 8'h6E;    m_in[14] = 8'h37; m_exp[14] = 8'h9B;    m_in[15] = 8'hF8; m_exp[15] = 8'h07;
    m_in[16] = 8'h6C; m_exp[16] = 8'h96;    m_in[17] = 8'hB9; m_exp[17] = 8'hB5;    m_in[18] = 8'h07; m_exp[18] = 8'h3F;    m_in[19] = 8'h87; m_exp[19] = 8'h48;
    m_in[20] = 8'h38; m_exp[20] = 8'hEC;    m_in[21] = 8'hC3; m_exp[21] = 8'hBD;    m_in[22] = 8'h70; m_exp[22] = 8'hDD;    m_in[23] = 8'hF0; m_exp[23] = 8'h0E;
    m_in[24] = 8'h7E; m_exp[24] = 8'h87;    m_in[25] = 8'h8D; m_exp[25] = 8'h7E;    m_in[26] = 8'h3B; m_exp[26] = 8'hC4;    m_in[27] = 8'h58; m_exp[27] = 8'h26;
    m_in[28] = 8'h3B; m_exp[28] = 8'h10;    m_in[29] = 8'hAD; m_exp[29] = 8'hAA;    m_in[30] = 8'h38; m_exp[30] = 8'hB2;    m_in[31] = 8'hC2; m_exp[31] = 8'hA6;
    m_in[32] = 8'h75; m_exp[32] = 8'h44;    m_in[33] = 8'hF3; m_exp[33] = 8'h69;    m_in[34] = 8'h4A; m_exp[34] = 8'h8B;    m_in[35] = 8'hED; m_exp[35] = 8'hE5;
    m_in[36] = 8'h05; m_exp[36] = 8'hCE;    m_in[37] = 8'h6A; m_exp[37] = 8'h1B;    m_in[38] = 8'hD6; m_exp[38] = 8'hD0;    m_in[39] = 8'hEA; m_exp[39] = 8'hB0;
    m_in[40] = 8'h8E; m_exp[40] = 8'hD3;    m_in[41] = 8'hEC; m_exp[41] = 8'h9E;    m_in[42] = 8'hA4; m_exp[42] = 8'hB8;    m_in[43] = 8'h19; m_exp[43] = 8'h56;
    m_in[44] = 8'h2F; m_exp[44] = 8'hE4;    m_in[45] = 8'hA1; m_exp[45] = 8'hB1;    m_in[46] = 8'hFE; m_exp[46] = 8'h91;    m_in[47] = 8'hB9; m_exp[47] = 8'hE9;
    m_in[48] = 8'hDC; m_exp[48] = 8'h04;    m_in[49] = 8'h4B; m_exp[49] = 8'hEB;    m_in[50] = 8'h1E; m_exp[50] = 8'h8A;    m_in[51] = 8'hBE; m_exp[51] = 8'h2B;
    m_in[52] = 8'h55; m_exp[52] = 8'h7F;    m_in[53] = 8'hE5; m_exp[53] = 8'h6F;    m_in[54] = 8'hB8; m_exp[54] = 8'hEC;    m_in[55] = 8'hF9; m_exp[55] = 8'h45;
    m_in[56] = 8'hB6; m_exp[56] = 8'h20;    m_in[57] = 8'h80; m_exp[57] = 8'h17;    m_in[58] = 8'hEF; m_exp[58] = 8'h73;    m_in[59] = 8'hF7; m_exp[59] = 8'hE9;
    m_in[60] = 8'h6C; m_exp[60] = 8'h5F;    m_in[61] = 8'h81; m_exp[61] = 8'h8A;    m_in[62] = 8'hD4; m_exp[62] = 8'hCD;    m_in[63] = 8'hE9; m_exp[63] = 8'h06;

    run_msg("c0_ko0_m0_d0_n64");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h49;    m_key[1] = 8'hBF;    m_key[2] = 8'hAB;    m_key[3] = 8'h13;    m_key[4] = 8'h4D;    m_key[5] = 8'hA9;    m_key[6] = 8'h8F;    m_key[7] = 8'h1D;    m_key[8] = 8'hF9;    m_key[9] = 8'h35;    m_key[10] = 8'h1D;    m_key[11] = 8'h69;    m_key[12] = 8'h97;    m_key[13] = 8'h6B;    m_key[14] = 8'hAF;    m_key[15] = 8'hA1;    m_key[16] = 8'h7F;    m_key[17] = 8'hD7;    m_key[18] = 8'h31;    m_key[19] = 8'h17;    m_key[20] = 8'hE1;    m_key[21] = 8'hEB;    m_key[22] = 8'h25;    m_key[23] = 8'hC5;
    m_iv[0] = 8'hF0;    m_iv[1] = 8'hDF;    m_iv[2] = 8'hB4;    m_iv[3] = 8'hA5;    m_iv[4] = 8'hD8;    m_iv[5] = 8'hA0;    m_iv[6] = 8'h64;    m_iv[7] = 8'hDF;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h81; m_exp[0] = 8'h77;    m_in[1] = 8'h64; m_exp[1] = 8'h96;    m_in[2] = 8'h96; m_exp[2] = 8'h3E;    m_in[3] = 8'hDA; m_exp[3] = 8'h78;
    m_in[4] = 8'h08; m_exp[4] = 8'hA4;    m_in[5] = 8'h7A; m_exp[5] = 8'h47;    m_in[6] = 8'h3E; m_exp[6] = 8'hBC;    m_in[7] = 8'hBE; m_exp[7] = 8'hAD;
    m_in[8] = 8'hCC; m_exp[8] = 8'h52;    m_in[9] = 8'h67; m_exp[9] = 8'h99;    m_in[10] = 8'h6A; m_exp[10] = 8'hDF;    m_in[11] = 8'hAA; m_exp[11] = 8'h93;
    m_in[12] = 8'h2C; m_exp[12] = 8'h68;    m_in[13] = 8'h5D; m_exp[13] = 8'h21;    m_in[14] = 8'h8C; m_exp[14] = 8'h91;    m_in[15] = 8'hE1; m_exp[15] = 8'h26;
    m_in[16] = 8'hB3; m_exp[16] = 8'hAB;    m_in[17] = 8'hC6; m_exp[17] = 8'hF3;    m_in[18] = 8'hAC; m_exp[18] = 8'hDF;    m_in[19] = 8'hBC; m_exp[19] = 8'h75;
    m_in[20] = 8'h5F; m_exp[20] = 8'h8F;    m_in[21] = 8'h16; m_exp[21] = 8'h96;    m_in[22] = 8'h70; m_exp[22] = 8'hBF;    m_in[23] = 8'hA9; m_exp[23] = 8'h5F;
    m_in[24] = 8'h82; m_exp[24] = 8'h69;    m_in[25] = 8'h1B; m_exp[25] = 8'h98;    m_in[26] = 8'hC7; m_exp[26] = 8'hEB;    m_in[27] = 8'h29; m_exp[27] = 8'hAE;
    m_in[28] = 8'h85; m_exp[28] = 8'hB3;    m_in[29] = 8'hD7; m_exp[29] = 8'h11;    m_in[30] = 8'h64; m_exp[30] = 8'hCF;    m_in[31] = 8'h5E; m_exp[31] = 8'h6A;
    m_in[32] = 8'h7D; m_exp[32] = 8'h67;    m_in[33] = 8'hBB; m_exp[33] = 8'hD9;    m_in[34] = 8'h07; m_exp[34] = 8'h03;    m_in[35] = 8'h78; m_exp[35] = 8'h6A;
    m_in[36] = 8'h0B; m_exp[36] = 8'hE6;    m_in[37] = 8'h4E; m_exp[37] = 8'hB8;    m_in[38] = 8'hB4; m_exp[38] = 8'hBE;    m_in[39] = 8'hD9; m_exp[39] = 8'hB2;
    m_in[40] = 8'hFB; m_exp[40] = 8'hC9;    m_in[41] = 8'h9D; m_exp[41] = 8'h06;    m_in[42] = 8'h97; m_exp[42] = 8'h11;    m_in[43] = 8'h94; m_exp[43] = 8'h69;
    m_in[44] = 8'h64; m_exp[44] = 8'h49;    m_in[45] = 8'hA5; m_exp[45] = 8'hFE;    m_in[46] = 8'h2B; m_exp[46] = 8'h08;    m_in[47] = 8'h2B; m_exp[47] = 8'h67;
    m_in[48] = 8'h80; m_exp[48] = 8'h64;    m_in[49] = 8'h3A; m_exp[49] = 8'hA0;    m_in[50] = 8'hFB; m_exp[50] = 8'h05;    m_in[51] = 8'h03; m_exp[51] = 8'h1D;
    m_in[52] = 8'hC5; m_exp[52] = 8'hB3;    m_in[53] = 8'h33; m_exp[53] = 8'h1C;    m_in[54] = 8'h8A; m_exp[54] = 8'h26;    m_in[55] = 8'hEB; m_exp[55] = 8'h14;
    m_in[56] = 8'hDC; m_exp[56] = 8'h6A;    m_in[57] = 8'h8C; m_exp[57] = 8'h32;    m_in[58] = 8'h3B; m_exp[58] = 8'h48;    m_in[59] = 8'h67; m_exp[59] = 8'h21;
    m_in[60] = 8'h83; m_exp[60] = 8'hD0;    m_in[61] = 8'h58; m_exp[61] = 8'h6A;    m_in[62] = 8'hF3; m_exp[62] = 8'hD2;    m_in[63] = 8'hD8; m_exp[63] = 8'hD2;
    m_in[64] = 8'h93; m_exp[64] = 8'h7A;    m_in[65] = 8'h5A; m_exp[65] = 8'hD4;    m_in[66] = 8'h75; m_exp[66] = 8'hDA;    m_in[67] = 8'hE8; m_exp[67] = 8'hCB;
    m_in[68] = 8'h44; m_exp[68] = 8'h55;    m_in[69] = 8'hA8; m_exp[69] = 8'hB2;    m_in[70] = 8'h8C; m_exp[70] = 8'h98;    m_in[71] = 8'h9B; m_exp[71] = 8'h7A;

    run_msg("c0_ko0_m0_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'hBB;    m_key[1] = 8'hB9;    m_key[2] = 8'hF9;    m_key[3] = 8'h7F;    m_key[4] = 8'hF5;    m_key[5] = 8'h05;    m_key[6] = 8'h93;    m_key[7] = 8'h85;    m_key[8] = 8'h63;    m_key[9] = 8'h39;    m_key[10] = 8'h7B;    m_key[11] = 8'hC7;    m_key[12] = 8'h01;    m_key[13] = 8'h77;    m_key[14] = 8'h27;    m_key[15] = 8'h41;    m_key[16] = 8'hDB;    m_key[17] = 8'h61;    m_key[18] = 8'h05;    m_key[19] = 8'h87;    m_key[20] = 8'hC9;    m_key[21] = 8'h9D;    m_key[22] = 8'hA1;    m_key[23] = 8'h1B;
    m_iv[0] = 8'hF4;    m_iv[1] = 8'h63;    m_iv[2] = 8'hB3;    m_iv[3] = 8'h37;    m_iv[4] = 8'hD2;    m_iv[5] = 8'h0B;    m_iv[6] = 8'h5D;    m_iv[7] = 8'h59;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hE2; m_exp[0] = 8'hD0;    m_in[1] = 8'hF0; m_exp[1] = 8'hD6;    m_in[2] = 8'hBD; m_exp[2] = 8'hCA;    m_in[3] = 8'h83; m_exp[3] = 8'h7C;
    m_in[4] = 8'hCF; m_exp[4] = 8'h5C;    m_in[5] = 8'h21; m_exp[5] = 8'hF1;    m_in[6] = 8'h84; m_exp[6] = 8'hB8;    m_in[7] = 8'hC7; m_exp[7] = 8'hF2;
    m_in[8] = 8'h8F; m_exp[8] = 8'h83;    m_in[9] = 8'h34; m_exp[9] = 8'h35;    m_in[10] = 8'h6D; m_exp[10] = 8'h51;    m_in[11] = 8'hF3; m_exp[11] = 8'h34;
    m_in[12] = 8'h0E; m_exp[12] = 8'h8D;    m_in[13] = 8'h7B; m_exp[13] = 8'h62;    m_in[14] = 8'hDE; m_exp[14] = 8'h9E;    m_in[15] = 8'h5D; m_exp[15] = 8'h90;

    run_msg("c0_ko0_m0_d1_n16");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 64; m_flags = 5'h00;
    m_key[0] = 8'hF1;    m_key[1] = 8'hE7;    m_key[2] = 8'h43;    m_key[3] = 8'hF5;    m_key[4] = 8'h33;    m_key[5] = 8'h29;    m_key[6] = 8'hAD;    m_key[7] = 8'h09;    m_key[8] = 8'h69;    m_key[9] = 8'hD5;    m_key[10] = 8'h95;    m_key[11] = 8'hDD;    m_key[12] = 8'h81;    m_key[13] = 8'h35;    m_key[14] = 8'h5D;    m_key[15] = 8'h53;    m_key[16] = 8'hD1;    m_key[17] = 8'h37;    m_key[18] = 8'hCD;    m_key[19] = 8'hFF;    m_key[20] = 8'h7D;    m_key[21] = 8'h25;    m_key[22] = 8'h0D;    m_key[23] = 8'h49;
    m_iv[0] = 8'h6A;    m_iv[1] = 8'h17;    m_iv[2] = 8'hB9;    m_iv[3] = 8'hAF;    m_iv[4] = 8'h5B;    m_iv[5] = 8'h56;    m_iv[6] = 8'h96;    m_iv[7] = 8'h43;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h58; m_exp[0] = 8'h65;    m_in[1] = 8'h00; m_exp[1] = 8'hF0;    m_in[2] = 8'h89; m_exp[2] = 8'h52;    m_in[3] = 8'h8A; m_exp[3] = 8'h7B;
    m_in[4] = 8'h9F; m_exp[4] = 8'h92;    m_in[5] = 8'hC9; m_exp[5] = 8'h11;    m_in[6] = 8'h9C; m_exp[6] = 8'h65;    m_in[7] = 8'h54; m_exp[7] = 8'h45;
    m_in[8] = 8'h75; m_exp[8] = 8'h15;    m_in[9] = 8'h99; m_exp[9] = 8'hC3;    m_in[10] = 8'h07; m_exp[10] = 8'hF0;    m_in[11] = 8'hCD; m_exp[11] = 8'h85;
    m_in[12] = 8'h3A; m_exp[12] = 8'h55;    m_in[13] = 8'hA2; m_exp[13] = 8'h7A;    m_in[14] = 8'h2D; m_exp[14] = 8'h68;    m_in[15] = 8'h8C; m_exp[15] = 8'hE2;
    m_in[16] = 8'h95; m_exp[16] = 8'h0B;    m_in[17] = 8'h2E; m_exp[17] = 8'h65;    m_in[18] = 8'hDC; m_exp[18] = 8'h73;    m_in[19] = 8'h17; m_exp[19] = 8'h93;
    m_in[20] = 8'hCC; m_exp[20] = 8'h67;    m_in[21] = 8'h8D; m_exp[21] = 8'hB6;    m_in[22] = 8'hCC; m_exp[22] = 8'h51;    m_in[23] = 8'hD9; m_exp[23] = 8'hF1;
    m_in[24] = 8'hD1; m_exp[24] = 8'h73;    m_in[25] = 8'hEE; m_exp[25] = 8'hD2;    m_in[26] = 8'h41; m_exp[26] = 8'h54;    m_in[27] = 8'h08; m_exp[27] = 8'hE8;
    m_in[28] = 8'hD7; m_exp[28] = 8'h8A;    m_in[29] = 8'hF1; m_exp[29] = 8'hB6;    m_in[30] = 8'hAC; m_exp[30] = 8'h76;    m_in[31] = 8'h12; m_exp[31] = 8'hA5;
    m_in[32] = 8'h15; m_exp[32] = 8'h59;    m_in[33] = 8'hDE; m_exp[33] = 8'h6F;    m_in[34] = 8'h04; m_exp[34] = 8'hB7;    m_in[35] = 8'h73; m_exp[35] = 8'h34;
    m_in[36] = 8'h03; m_exp[36] = 8'h78;    m_in[37] = 8'hC1; m_exp[37] = 8'h54;    m_in[38] = 8'hC1; m_exp[38] = 8'h18;    m_in[39] = 8'h47; m_exp[39] = 8'hF9;
    m_in[40] = 8'h3F; m_exp[40] = 8'h04;    m_in[41] = 8'h44; m_exp[41] = 8'h05;    m_in[42] = 8'h1C; m_exp[42] = 8'h63;    m_in[43] = 8'hCC; m_exp[43] = 8'h6D;
    m_in[44] = 8'h9F; m_exp[44] = 8'hCB;    m_in[45] = 8'h2F; m_exp[45] = 8'h9B;    m_in[46] = 8'h58; m_exp[46] = 8'h1E;    m_in[47] = 8'h4A; m_exp[47] = 8'h86;
    m_in[48] = 8'h11; m_exp[48] = 8'hFA;    m_in[49] = 8'h2A; m_exp[49] = 8'hB1;    m_in[50] = 8'h28; m_exp[50] = 8'h60;    m_in[51] = 8'h41; m_exp[51] = 8'hBB;
    m_in[52] = 8'h87; m_exp[52] = 8'h33;    m_in[53] = 8'hF3; m_exp[53] = 8'h00;    m_in[54] = 8'h2B; m_exp[54] = 8'h7C;    m_in[55] = 8'hA8; m_exp[55] = 8'h19;
    m_in[56] = 8'h45; m_exp[56] = 8'h29;    m_in[57] = 8'hA5; m_exp[57] = 8'h3C;    m_in[58] = 8'hB6; m_exp[58] = 8'h91;    m_in[59] = 8'h4B; m_exp[59] = 8'h4B;
    m_in[60] = 8'h74; m_exp[60] = 8'h4A;    m_in[61] = 8'hB3; m_exp[61] = 8'hB3;    m_in[62] = 8'h52; m_exp[62] = 8'h8E;    m_in[63] = 8'h7F; m_exp[63] = 8'hE6;

    run_msg("c0_ko0_m1_d0_n64");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 64; m_flags = 5'h00;
    m_key[0] = 8'h1D;    m_key[1] = 8'h3B;    m_key[2] = 8'h99;    m_key[3] = 8'h3F;    m_key[4] = 8'h79;    m_key[5] = 8'h49;    m_key[6] = 8'h0F;    m_key[7] = 8'hAB;    m_key[8] = 8'h4F;    m_key[9] = 8'hDF;    m_key[10] = 8'h8F;    m_key[11] = 8'h1B;    m_key[12] = 8'h07;    m_key[13] = 8'h0D;    m_key[14] = 8'hEB;    m_key[15] = 8'h63;    m_key[16] = 8'h57;    m_key[17] = 8'hE5;    m_key[18] = 8'h4B;    m_key[19] = 8'hCD;    m_key[20] = 8'h63;    m_key[21] = 8'hF5;    m_key[22] = 8'h69;    m_key[23] = 8'h0D;
    m_iv[0] = 8'hCB;    m_iv[1] = 8'hD3;    m_iv[2] = 8'hF5;    m_iv[3] = 8'hE0;    m_iv[4] = 8'h6B;    m_iv[5] = 8'hC1;    m_iv[6] = 8'h53;    m_iv[7] = 8'h85;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h30; m_exp[0] = 8'h6B;    m_in[1] = 8'h42; m_exp[1] = 8'h03;    m_in[2] = 8'h1B; m_exp[2] = 8'hD8;    m_in[3] = 8'h40; m_exp[3] = 8'h0D;
    m_in[4] = 8'hE6; m_exp[4] = 8'h98;    m_in[5] = 8'hBA; m_exp[5] = 8'hF2;    m_in[6] = 8'h82; m_exp[6] = 8'hE9;    m_in[7] = 8'hFA; m_exp[7] = 8'h81;
    m_in[8] = 8'h35; m_exp[8] = 8'h2F;    m_in[9] = 8'hF7; m_exp[9] = 8'h9F;    m_in[10] = 8'h9B; m_exp[10] = 8'hC3;    m_in[11] = 8'h6E; m_exp[11] = 8'h35;
    m_in[12] = 8'hD1; m_exp[12] = 8'h75;    m_in[13] = 8'hF9; m_exp[13] = 8'h92;    m_in[14] = 8'h05; m_exp[14] = 8'h63;    m_in[15] = 8'h39; m_exp[15] = 8'h13;
    m_in[16] = 8'h04; m_exp[16] = 8'hC0;    m_in[17] = 8'h65; m_exp[17] = 8'h36;    m_in[18] = 8'h25; m_exp[18] = 8'h99;    m_in[19] = 8'h09; m_exp[19] = 8'hE2;
    m_in[20] = 8'hB8; m_exp[20] = 8'h67;    m_in[21] = 8'hF5; m_exp[21] = 8'hC8;    m_in[22] = 8'h29; m_exp[22] = 8'h47;    m_in[23] = 8'h72; m_exp[23] = 8'h75;
    m_in[24] = 8'hB4; m_exp[24] = 8'hC1;    m_in[25] = 8'h81; m_exp[25] = 8'h9B;    m_in[26] = 8'hAD; m_exp[26] = 8'h29;    m_in[27] = 8'h6D; m_exp[27] = 8'hFC;
    m_in[28] = 8'h8B; m_exp[28] = 8'hB1;    m_in[29] = 8'hD5; m_exp[29] = 8'h50;    m_in[30] = 8'h38; m_exp[30] = 8'hB7;    m_in[31] = 8'hFA; m_exp[31] = 8'h78;
    m_in[32] = 8'hF9; m_exp[32] = 8'h5E;    m_in[33] = 8'hA1; m_exp[33] = 8'h6B;    m_in[34] = 8'hCC; m_exp[34] = 8'h49;    m_in[35] = 8'hB1; m_exp[35] = 8'h57;
    m_in[36] = 8'h84; m_exp[36] = 8'h65;    m_in[37] = 8'h73; m_exp[37] = 8'h29;    m_in[38] = 8'h39; m_exp[38] = 8'h78;    m_in[39] = 8'h86; m_exp[39] = 8'hD8;
    m_in[40] = 8'hA6; m_exp[40] = 8'h42;    m_in[41] = 8'h07; m_exp[41] = 8'h3F;    m_in[42] = 8'h65; m_exp[42] = 8'hA5;    m_in[43] = 8'hAC; m_exp[43] = 8'h19;
    m_in[44] = 8'h93; m_exp[44] = 8'h8A;    m_in[45] = 8'hCD; m_exp[45] = 8'h6C;    m_in[46] = 8'h52; m_exp[46] = 8'hD0;    m_in[47] = 8'hA8; m_exp[47] = 8'h4F;
    m_in[48] = 8'hA1; m_exp[48] = 8'hFC;    m_in[49] = 8'h6D; m_exp[49] = 8'h30;    m_in[50] = 8'h0F; m_exp[50] = 8'h3A;    m_in[51] = 8'hBC; m_exp[51] = 8'h6B;
    m_in[52] = 8'h4C; m_exp[52] = 8'h60;    m_in[53] = 8'h20; m_exp[53] = 8'h1E;    m_in[54] = 8'hF7; m_exp[54] = 8'h22;    m_in[55] = 8'h36; m_exp[55] = 8'h6F;
    m_in[56] = 8'hE0; m_exp[56] = 8'h4E;    m_in[57] = 8'h0C; m_exp[57] = 8'h3D;    m_in[58] = 8'h4E; m_exp[58] = 8'h33;    m_in[59] = 8'h12; m_exp[59] = 8'h64;
    m_in[60] = 8'hDB; m_exp[60] = 8'hCE;    m_in[61] = 8'h13; m_exp[61] = 8'h6F;    m_in[62] = 8'h4F; m_exp[62] = 8'h81;    m_in[63] = 8'hEA; m_exp[63] = 8'hE8;

    run_msg("c0_ko0_m1_d0_n64");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'h6B;    m_key[1] = 8'h8B;    m_key[2] = 8'h43;    m_key[3] = 8'hEF;    m_key[4] = 8'h29;    m_key[5] = 8'h81;    m_key[6] = 8'h47;    m_key[7] = 8'h91;    m_key[8] = 8'h41;    m_key[9] = 8'h9B;    m_key[10] = 8'h8B;    m_key[11] = 8'h79;    m_key[12] = 8'h91;    m_key[13] = 8'h9F;    m_key[14] = 8'hF5;    m_key[15] = 8'h97;    m_key[16] = 8'h03;    m_key[17] = 8'h2B;    m_key[18] = 8'hC3;    m_key[19] = 8'h21;    m_key[20] = 8'h21;    m_key[21] = 8'h61;    m_key[22] = 8'h51;    m_key[23] = 8'h23;
    m_iv[0] = 8'hE0;    m_iv[1] = 8'hF3;    m_iv[2] = 8'hA7;    m_iv[3] = 8'hEF;    m_iv[4] = 8'h8F;    m_iv[5] = 8'h8B;    m_iv[6] = 8'h2B;    m_iv[7] = 8'h83;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hD9; m_exp[0] = 8'hE9;    m_in[1] = 8'h09; m_exp[1] = 8'hAB;    m_in[2] = 8'h97; m_exp[2] = 8'hA4;    m_in[3] = 8'hD1; m_exp[3] = 8'h2B;
    m_in[4] = 8'h37; m_exp[4] = 8'h75;    m_in[5] = 8'hF6; m_exp[5] = 8'hE5;    m_in[6] = 8'hE6; m_exp[6] = 8'h9D;    m_in[7] = 8'h91; m_exp[7] = 8'hE1;
    m_in[8] = 8'h75; m_exp[8] = 8'hD5;    m_in[9] = 8'h2B; m_exp[9] = 8'h59;    m_in[10] = 8'hD3; m_exp[10] = 8'h38;    m_in[11] = 8'hDE; m_exp[11] = 8'h52;
    m_in[12] = 8'hDE; m_exp[12] = 8'hB8;    m_in[13] = 8'hF9; m_exp[13] = 8'h67;    m_in[14] = 8'hC7; m_exp[14] = 8'h08;    m_in[15] = 8'hB4; m_exp[15] = 8'h20;
    m_in[16] = 8'h9F; m_exp[16] = 8'h30;    m_in[17] = 8'h82; m_exp[17] = 8'h0E;    m_in[18] = 8'h09; m_exp[18] = 8'h10;    m_in[19] = 8'h60; m_exp[19] = 8'h89;
    m_in[20] = 8'h33; m_exp[20] = 8'h2E;    m_in[21] = 8'h58; m_exp[21] = 8'h21;    m_in[22] = 8'h19; m_exp[22] = 8'h01;    m_in[23] = 8'h34; m_exp[23] = 8'h25;

    run_msg("c0_ko0_m1_d1_n24");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'hAD;    m_key[1] = 8'h95;    m_key[2] = 8'h4B;    m_key[3] = 8'hB5;    m_key[4] = 8'h93;    m_key[5] = 8'hC9;    m_key[6] = 8'h35;    m_key[7] = 8'h7D;    m_key[8] = 8'h6F;    m_key[9] = 8'hD5;    m_key[10] = 8'hD1;    m_key[11] = 8'hBF;    m_key[12] = 8'hE5;    m_key[13] = 8'h85;    m_key[14] = 8'h55;    m_key[15] = 8'h2F;    m_key[16] = 8'h31;    m_key[17] = 8'hB1;    m_key[18] = 8'hC3;    m_key[19] = 8'h7F;    m_key[20] = 8'h97;    m_key[21] = 8'h67;    m_key[22] = 8'h99;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h1A;    m_iv[1] = 8'hBB;    m_iv[2] = 8'h8B;    m_iv[3] = 8'hA3;    m_iv[4] = 8'h7E;    m_iv[5] = 8'h0A;    m_iv[6] = 8'hB2;    m_iv[7] = 8'hED;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hF0; m_exp[0] = 8'h97;    m_in[1] = 8'hAA; m_exp[1] = 8'h00;    m_in[2] = 8'h63; m_exp[2] = 8'hCC;    m_in[3] = 8'h4B; m_exp[3] = 8'hB1;
    m_in[4] = 8'h81; m_exp[4] = 8'hF8;    m_in[5] = 8'h7F; m_exp[5] = 8'h34;    m_in[6] = 8'h04; m_exp[6] = 8'h58;    m_in[7] = 8'h53; m_exp[7] = 8'h00;
    m_in[8] = 8'h9C; m_exp[8] = 8'h2A;    m_in[9] = 8'hDF; m_exp[9] = 8'hD7;    m_in[10] = 8'h66; m_exp[10] = 8'h95;    m_in[11] = 8'hE6; m_exp[11] = 8'hA5;
    m_in[12] = 8'h48; m_exp[12] = 8'h16;    m_in[13] = 8'h04; m_exp[13] = 8'hB6;    m_in[14] = 8'h28; m_exp[14] = 8'hDA;    m_in[15] = 8'h33; m_exp[15] = 8'h15;
    m_in[16] = 8'hDB; m_exp[16] = 8'h41;    m_in[17] = 8'h53; m_exp[17] = 8'h50;    m_in[18] = 8'hCF; m_exp[18] = 8'hE2;    m_in[19] = 8'hFC; m_exp[19] = 8'h99;
    m_in[20] = 8'h90; m_exp[20] = 8'hAE;    m_in[21] = 8'hC8; m_exp[21] = 8'hA6;    m_in[22] = 8'h22; m_exp[22] = 8'h6A;    m_in[23] = 8'h56; m_exp[23] = 8'hEB;
    m_in[24] = 8'h6D; m_exp[24] = 8'h0C;    m_in[25] = 8'h36; m_exp[25] = 8'h94;    m_in[26] = 8'h44; m_exp[26] = 8'hD1;    m_in[27] = 8'hAC; m_exp[27] = 8'hF9;
    m_in[28] = 8'h18; m_exp[28] = 8'h06;    m_in[29] = 8'hD6; m_exp[29] = 8'h66;    m_in[30] = 8'h61; m_exp[30] = 8'hA5;    m_in[31] = 8'hEE; m_exp[31] = 8'h45;
    m_in[32] = 8'h8C; m_exp[32] = 8'h49;    m_in[33] = 8'h58; m_exp[33] = 8'h3A;    m_in[34] = 8'hEA; m_exp[34] = 8'h51;    m_in[35] = 8'hE1; m_exp[35] = 8'hF9;
    m_in[36] = 8'hD6; m_exp[36] = 8'h68;    m_in[37] = 8'hAF; m_exp[37] = 8'h39;    m_in[38] = 8'h88; m_exp[38] = 8'hF1;    m_in[39] = 8'h7C; m_exp[39] = 8'h3A;
    m_in[40] = 8'hC4; m_exp[40] = 8'hF5;    m_in[41] = 8'hFC; m_exp[41] = 8'h9C;    m_in[42] = 8'h88; m_exp[42] = 8'h65;    m_in[43] = 8'h3C; m_exp[43] = 8'hDD;
    m_in[44] = 8'h10; m_exp[44] = 8'hB9;    m_in[45] = 8'hB9; m_exp[45] = 8'h82;    m_in[46] = 8'h0A; m_exp[46] = 8'h7F;    m_in[47] = 8'h15; m_exp[47] = 8'hAE;
    m_in[48] = 8'h22; m_exp[48] = 8'hD3;    m_in[49] = 8'h2B; m_exp[49] = 8'hBF;    m_in[50] = 8'h2A; m_exp[50] = 8'h39;    m_in[51] = 8'hE9; m_exp[51] = 8'h82;
    m_in[52] = 8'h89; m_exp[52] = 8'hFD;    m_in[53] = 8'h36; m_exp[53] = 8'h7A;    m_in[54] = 8'h44; m_exp[54] = 8'h36;    m_in[55] = 8'hC2; m_exp[55] = 8'h7B;
    m_in[56] = 8'h55; m_exp[56] = 8'hC9;    m_in[57] = 8'h99; m_exp[57] = 8'h6F;    m_in[58] = 8'h81; m_exp[58] = 8'h71;    m_in[59] = 8'hD7; m_exp[59] = 8'h82;
    m_in[60] = 8'h41; m_exp[60] = 8'h9A;    m_in[61] = 8'h5E; m_exp[61] = 8'h9B;    m_in[62] = 8'h56; m_exp[62] = 8'hF8;    m_in[63] = 8'h57; m_exp[63] = 8'hAB;
    m_in[64] = 8'h1D; m_exp[64] = 8'hB1;    m_in[65] = 8'h4A; m_exp[65] = 8'h26;    m_in[66] = 8'h3C; m_exp[66] = 8'hE1;    m_in[67] = 8'hDE; m_exp[67] = 8'h7B;
    m_in[68] = 8'hF1; m_exp[68] = 8'h4F;    m_in[69] = 8'h9A; m_exp[69] = 8'h79;    m_in[70] = 8'hC7; m_exp[70] = 8'h71;    m_in[71] = 8'hF4; m_exp[71] = 8'hAE;

    run_msg("c0_ko0_m1_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h95;    m_key[1] = 8'h79;    m_key[2] = 8'h11;    m_key[3] = 8'hD9;    m_key[4] = 8'h23;    m_key[5] = 8'hA7;    m_key[6] = 8'h09;    m_key[7] = 8'hBF;    m_key[8] = 8'hC5;    m_key[9] = 8'h2F;    m_key[10] = 8'h4F;    m_key[11] = 8'hBF;    m_key[12] = 8'h8D;    m_key[13] = 8'h19;    m_key[14] = 8'h83;    m_key[15] = 8'h1F;    m_key[16] = 8'h53;    m_key[17] = 8'h1B;    m_key[18] = 8'h19;    m_key[19] = 8'hA9;    m_key[20] = 8'h1B;    m_key[21] = 8'hB1;    m_key[22] = 8'hC5;    m_key[23] = 8'h2F;
    m_iv[0] = 8'h68;    m_iv[1] = 8'h16;    m_iv[2] = 8'hDE;    m_iv[3] = 8'h06;    m_iv[4] = 8'h12;    m_iv[5] = 8'hBC;    m_iv[6] = 8'hCD;    m_iv[7] = 8'hCB;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h61; m_exp[0] = 8'hB4;    m_in[1] = 8'hDD; m_exp[1] = 8'h45;    m_in[2] = 8'hFD; m_exp[2] = 8'hF4;    m_in[3] = 8'hC9; m_exp[3] = 8'hCD;
    m_in[4] = 8'h25; m_exp[4] = 8'hB4;    m_in[5] = 8'hD4; m_exp[5] = 8'hE1;    m_in[6] = 8'h20; m_exp[6] = 8'hA3;    m_in[7] = 8'h57; m_exp[7] = 8'h23;
    m_in[8] = 8'h1D; m_exp[8] = 8'h9E;    m_in[9] = 8'h9D; m_exp[9] = 8'h0D;    m_in[10] = 8'h96; m_exp[10] = 8'hE2;    m_in[11] = 8'hC8; m_exp[11] = 8'h3B;
    m_in[12] = 8'hED; m_exp[12] = 8'hDC;    m_in[13] = 8'h60; m_exp[13] = 8'h9E;    m_in[14] = 8'h13; m_exp[14] = 8'h0C;    m_in[15] = 8'h92; m_exp[15] = 8'hC2;
    m_in[16] = 8'h8C; m_exp[16] = 8'hDD;    m_in[17] = 8'h39; m_exp[17] = 8'h9B;    m_in[18] = 8'h90; m_exp[18] = 8'h61;    m_in[19] = 8'h14; m_exp[19] = 8'hC2;
    m_in[20] = 8'hF3; m_exp[20] = 8'h5C;    m_in[21] = 8'h44; m_exp[21] = 8'hAD;    m_in[22] = 8'h5D; m_exp[22] = 8'h52;    m_in[23] = 8'hE4; m_exp[23] = 8'h0B;
    m_in[24] = 8'h4B; m_exp[24] = 8'hCC;    m_in[25] = 8'h90; m_exp[25] = 8'h14;    m_in[26] = 8'h88; m_exp[26] = 8'h1E;    m_in[27] = 8'hEC; m_exp[27] = 8'h1E;
    m_in[28] = 8'h1D; m_exp[28] = 8'h41;    m_in[29] = 8'h75; m_exp[29] = 8'hD8;    m_in[30] = 8'hE5; m_exp[30] = 8'hF7;    m_in[31] = 8'h46; m_exp[31] = 8'h20;
    m_in[32] = 8'h1B; m_exp[32] = 8'h93;    m_in[33] = 8'hC9; m_exp[33] = 8'h61;    m_in[34] = 8'h0B; m_exp[34] = 8'hE8;    m_in[35] = 8'hD3; m_exp[35] = 8'h77;
    m_in[36] = 8'h4B; m_exp[36] = 8'hB0;    m_in[37] = 8'h03; m_exp[37] = 8'h52;    m_in[38] = 8'h9D; m_exp[38] = 8'hC0;    m_in[39] = 8'hAB; m_exp[39] = 8'h8B;
    m_in[40] = 8'h03; m_exp[40] = 8'h8B;    m_in[41] = 8'h17; m_exp[41] = 8'h93;    m_in[42] = 8'h69; m_exp[42] = 8'h5F;    m_in[43] = 8'h1D; m_exp[43] = 8'h70;
    m_in[44] = 8'hD3; m_exp[44] = 8'hC4;    m_in[45] = 8'hE2; m_exp[45] = 8'h0F;    m_in[46] = 8'hCA; m_exp[46] = 8'h9B;    m_in[47] = 8'h0A; m_exp[47] = 8'hF6;
    m_in[48] = 8'h30; m_exp[48] = 8'h23;    m_in[49] = 8'h3D; m_exp[49] = 8'hFA;    m_in[50] = 8'hC9; m_exp[50] = 8'hED;    m_in[51] = 8'hFC; m_exp[51] = 8'h6E;
    m_in[52] = 8'h96; m_exp[52] = 8'h89;    m_in[53] = 8'h6B; m_exp[53] = 8'h97;    m_in[54] = 8'h29; m_exp[54] = 8'h90;    m_in[55] = 8'h1D; m_exp[55] = 8'h9E;
    m_in[56] = 8'h73; m_exp[56] = 8'h2E;    m_in[57] = 8'h2A; m_exp[57] = 8'h42;    m_in[58] = 8'hAE; m_exp[58] = 8'hE9;    m_in[59] = 8'h3D; m_exp[59] = 8'h33;
    m_in[60] = 8'h28; m_exp[60] = 8'hE2;    m_in[61] = 8'hBE; m_exp[61] = 8'h63;    m_in[62] = 8'hD8; m_exp[62] = 8'hB3;    m_in[63] = 8'h1A; m_exp[63] = 8'hA5;
    m_in[64] = 8'h6F; m_exp[64] = 8'hAD;    m_in[65] = 8'hE9; m_exp[65] = 8'hF8;    m_in[66] = 8'hF6; m_exp[66] = 8'h11;    m_in[67] = 8'h60; m_exp[67] = 8'h19;
    m_in[68] = 8'hCE; m_exp[68] = 8'h25;    m_in[69] = 8'hF8; m_exp[69] = 8'h9B;    m_in[70] = 8'h8A; m_exp[70] = 8'hB9;    m_in[71] = 8'hE8; m_exp[71] = 8'h0A;

    run_msg("c0_ko0_m4_d0_n72");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 40; m_flags = 5'h00;
    m_key[0] = 8'h4B;    m_key[1] = 8'h45;    m_key[2] = 8'h21;    m_key[3] = 8'h23;    m_key[4] = 8'hD1;    m_key[5] = 8'h7F;    m_key[6] = 8'h65;    m_key[7] = 8'h95;    m_key[8] = 8'h41;    m_key[9] = 8'hDF;    m_key[10] = 8'h7D;    m_key[11] = 8'h9B;    m_key[12] = 8'h8D;    m_key[13] = 8'hDB;    m_key[14] = 8'h81;    m_key[15] = 8'hA3;    m_key[16] = 8'h7B;    m_key[17] = 8'h1D;    m_key[18] = 8'h55;    m_key[19] = 8'h6D;    m_key[20] = 8'hB7;    m_key[21] = 8'h2D;    m_key[22] = 8'h23;    m_key[23] = 8'h8F;
    m_iv[0] = 8'h19;    m_iv[1] = 8'hA2;    m_iv[2] = 8'h10;    m_iv[3] = 8'h5C;    m_iv[4] = 8'h35;    m_iv[5] = 8'h26;    m_iv[6] = 8'h3B;    m_iv[7] = 8'h45;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hA6; m_exp[0] = 8'hC1;    m_in[1] = 8'h51; m_exp[1] = 8'hCE;    m_in[2] = 8'h0A; m_exp[2] = 8'hEA;    m_in[3] = 8'h06; m_exp[3] = 8'h3A;
    m_in[4] = 8'h02; m_exp[4] = 8'hCE;    m_in[5] = 8'hC9; m_exp[5] = 8'h77;    m_in[6] = 8'hFB; m_exp[6] = 8'h07;    m_in[7] = 8'hEC; m_exp[7] = 8'h8D;
    m_in[8] = 8'h4B; m_exp[8] = 8'h24;    m_in[9] = 8'hB9; m_exp[9] = 8'h76;    m_in[10] = 8'h98; m_exp[10] = 8'h7A;    m_in[11] = 8'h51; m_exp[11] = 8'h2A;
    m_in[12] = 8'h73; m_exp[12] = 8'hBC;    m_in[13] = 8'h64; m_exp[13] = 8'h1C;    m_in[14] = 8'h50; m_exp[14] = 8'hFB;    m_in[15] = 8'h66; m_exp[15] = 8'h3A;
    m_in[16] = 8'h10; m_exp[16] = 8'h8D;    m_in[17] = 8'h10; m_exp[17] = 8'h30;    m_in[18] = 8'hE9; m_exp[18] = 8'hBE;    m_in[19] = 8'h51; m_exp[19] = 8'hE7;
    m_in[20] = 8'hF8; m_exp[20] = 8'hBC;    m_in[21] = 8'h99; m_exp[21] = 8'hE6;    m_in[22] = 8'hF8; m_exp[22] = 8'hA7;    m_in[23] = 8'h74; m_exp[23] = 8'h1B;
    m_in[24] = 8'h1C; m_exp[24] = 8'h39;    m_in[25] = 8'h40; m_exp[25] = 8'h76;    m_in[26] = 8'h37; m_exp[26] = 8'h88;    m_in[27] = 8'hC8; m_exp[27] = 8'hA8;
    m_in[28] = 8'h9E; m_exp[28] = 8'h78;    m_in[29] = 8'hC7; m_exp[29] = 8'h2D;    m_in[30] = 8'hFA; m_exp[30] = 8'h9A;    m_in[31] = 8'hE4; m_exp[31] = 8'h86;
    m_in[32] = 8'h8A; m_exp[32] = 8'hFE;    m_in[33] = 8'hDE; m_exp[33] = 8'hED;    m_in[34] = 8'hB0; m_exp[34] = 8'hD4;    m_in[35] = 8'h78; m_exp[35] = 8'h6C;
    m_in[36] = 8'hA9; m_exp[36] = 8'h12;    m_in[37] = 8'h5B; m_exp[37] = 8'hAE;    m_in[38] = 8'h42; m_exp[38] = 8'hF2;    m_in[39] = 8'h2E; m_exp[39] = 8'h7B;

    run_msg("c0_ko0_m4_d0_n40");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 1; m_keynew = 1; m_len = 64; m_flags = 5'h00;
    m_key[0] = 8'h33;    m_key[1] = 8'hFF;    m_key[2] = 8'hD1;    m_key[3] = 8'h3D;    m_key[4] = 8'h4F;    m_key[5] = 8'hAD;    m_key[6] = 8'h99;    m_key[7] = 8'hD7;    m_key[8] = 8'h5D;    m_key[9] = 8'h47;    m_key[10] = 8'h57;    m_key[11] = 8'h7B;    m_key[12] = 8'h3F;    m_key[13] = 8'h13;    m_key[14] = 8'hD7;    m_key[15] = 8'h8F;    m_key[16] = 8'hD1;    m_key[17] = 8'hEB;    m_key[18] = 8'h05;    m_key[19] = 8'h19;    m_key[20] = 8'h15;    m_key[21] = 8'hD5;    m_key[22] = 8'h95;    m_key[23] = 8'h4F;
    m_iv[0] = 8'h16;    m_iv[1] = 8'hE3;    m_iv[2] = 8'hE3;    m_iv[3] = 8'h80;    m_iv[4] = 8'h7B;    m_iv[5] = 8'hBE;    m_iv[6] = 8'h93;    m_iv[7] = 8'h81;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hC0; m_exp[0] = 8'h97;    m_in[1] = 8'h72; m_exp[1] = 8'h0C;    m_in[2] = 8'h17; m_exp[2] = 8'hDB;    m_in[3] = 8'hA6; m_exp[3] = 8'h6F;
    m_in[4] = 8'h93; m_exp[4] = 8'h52;    m_in[5] = 8'hA4; m_exp[5] = 8'h5E;    m_in[6] = 8'h56; m_exp[6] = 8'hA9;    m_in[7] = 8'hF0; m_exp[7] = 8'hF9;
    m_in[8] = 8'h3A; m_exp[8] = 8'h16;    m_in[9] = 8'h63; m_exp[9] = 8'h56;    m_in[10] = 8'hF7; m_exp[10] = 8'hCF;    m_in[11] = 8'h4E; m_exp[11] = 8'h74;
    m_in[12] = 8'h0A; m_exp[12] = 8'h73;    m_in[13] = 8'h53; m_exp[13] = 8'hB9;    m_in[14] = 8'h2F; m_exp[14] = 8'h8B;    m_in[15] = 8'h51; m_exp[15] = 8'h98;
    m_in[16] = 8'hCA; m_exp[16] = 8'hA8;    m_in[17] = 8'hD8; m_exp[17] = 8'h2E;    m_in[18] = 8'h94; m_exp[18] = 8'hCA;    m_in[19] = 8'hE4; m_exp[19] = 8'h9B;
    m_in[20] = 8'hEB; m_exp[20] = 8'h96;    m_in[21] = 8'h4D; m_exp[21] = 8'h03;    m_in[22] = 8'h3E; m_exp[22] = 8'hE7;    m_in[23] = 8'h55; m_exp[23] = 8'h09;
    m_in[24] = 8'h19; m_exp[24] = 8'hCE;    m_in[25] = 8'h8B; m_exp[25] = 8'h41;    m_in[26] = 8'h9C; m_exp[26] = 8'hDD;    m_in[27] = 8'h94; m_exp[27] = 8'h64;
    m_in[28] = 8'hCE; m_exp[28] = 8'h55;    m_in[29] = 8'h98; m_exp[29] = 8'h4A;    m_in[30] = 8'h17; m_exp[30] = 8'hB2;    m_in[31] = 8'h3E; m_exp[31] = 8'h6C;
    m_in[32] = 8'h38; m_exp[32] = 8'hAA;    m_in[33] = 8'h05; m_exp[33] = 8'h26;    m_in[34] = 8'hCE; m_exp[34] = 8'h21;    m_in[35] = 8'h3E; m_exp[35] = 8'hD7;
    m_in[36] = 8'h66; m_exp[36] = 8'h90;    m_in[37] = 8'h12; m_exp[37] = 8'hDC;    m_in[38] = 8'h44; m_exp[38] = 8'h05;    m_in[39] = 8'h8D; m_exp[39] = 8'hBB;
    m_in[40] = 8'hDE; m_exp[40] = 8'h46;    m_in[41] = 8'h12; m_exp[41] = 8'h3F;    m_in[42] = 8'hBA; m_exp[42] = 8'h47;    m_in[43] = 8'h13; m_exp[43] = 8'h63;
    m_in[44] = 8'h05; m_exp[44] = 8'hC5;    m_in[45] = 8'hA2; m_exp[45] = 8'h8C;    m_in[46] = 8'h02; m_exp[46] = 8'hBF;    m_in[47] = 8'h4A; m_exp[47] = 8'h14;
    m_in[48] = 8'hC0; m_exp[48] = 8'hBE;    m_in[49] = 8'hCA; m_exp[49] = 8'h35;    m_in[50] = 8'h5B; m_exp[50] = 8'h62;    m_in[51] = 8'h7E; m_exp[51] = 8'h21;
    m_in[52] = 8'h78; m_exp[52] = 8'hE3;    m_in[53] = 8'hDC; m_exp[53] = 8'h0C;    m_in[54] = 8'hDB; m_exp[54] = 8'hA3;    m_in[55] = 8'h27; m_exp[55] = 8'h5D;
    m_in[56] = 8'h19; m_exp[56] = 8'h5A;    m_in[57] = 8'h80; m_exp[57] = 8'hFA;    m_in[58] = 8'hC7; m_exp[58] = 8'hF0;    m_in[59] = 8'hCB; m_exp[59] = 8'h82;
    m_in[60] = 8'h53; m_exp[60] = 8'hC9;    m_in[61] = 8'h13; m_exp[61] = 8'h53;    m_in[62] = 8'h82; m_exp[62] = 8'h40;    m_in[63] = 8'hF3; m_exp[63] = 8'hA1;

    run_msg("c0_ko0_m4_d1_n64");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 1; m_keynew = 1; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'h2D;    m_key[1] = 8'h59;    m_key[2] = 8'h99;    m_key[3] = 8'h59;    m_key[4] = 8'hAB;    m_key[5] = 8'h4D;    m_key[6] = 8'hA9;    m_key[7] = 8'h23;    m_key[8] = 8'hC7;    m_key[9] = 8'hB5;    m_key[10] = 8'hA1;    m_key[11] = 8'hC7;    m_key[12] = 8'h2D;    m_key[13] = 8'hF9;    m_key[14] = 8'h11;    m_key[15] = 8'hB9;    m_key[16] = 8'hFD;    m_key[17] = 8'h23;    m_key[18] = 8'h23;    m_key[19] = 8'hD3;    m_key[20] = 8'h27;    m_key[21] = 8'h49;    m_key[22] = 8'hC1;    m_key[23] = 8'hB1;
    m_iv[0] = 8'hD2;    m_iv[1] = 8'h51;    m_iv[2] = 8'h1C;    m_iv[3] = 8'h38;    m_iv[4] = 8'h5D;    m_iv[5] = 8'h94;    m_iv[6] = 8'h66;    m_iv[7] = 8'h58;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h51; m_exp[0] = 8'h2C;    m_in[1] = 8'h4E; m_exp[1] = 8'hE0;    m_in[2] = 8'h1B; m_exp[2] = 8'hBC;    m_in[3] = 8'hB5; m_exp[3] = 8'hE8;
    m_in[4] = 8'h83; m_exp[4] = 8'h0B;    m_in[5] = 8'hD5; m_exp[5] = 8'h14;    m_in[6] = 8'hEB; m_exp[6] = 8'h07;    m_in[7] = 8'h9A; m_exp[7] = 8'hEB;
    m_in[8] = 8'h4B; m_exp[8] = 8'hD6;    m_in[9] = 8'h20; m_exp[9] = 8'hFE;    m_in[10] = 8'hE4; m_exp[10] = 8'h46;    m_in[11] = 8'h34; m_exp[11] = 8'hD9;
    m_in[12] = 8'h24; m_exp[12] = 8'hAD;    m_in[13] = 8'h8B; m_exp[13] = 8'h30;    m_in[14] = 8'hE9; m_exp[14] = 8'h7D;    m_in[15] = 8'hB8; m_exp[15] = 8'hF7;

    run_msg("c0_ko0_m4_d1_n16");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 8; m_flags = 5'h00;
    m_key[0] = 8'hE7;    m_key[1] = 8'h31;    m_key[2] = 8'hCB;    m_key[3] = 8'h29;    m_key[4] = 8'hD3;    m_key[5] = 8'h2F;    m_key[6] = 8'h03;    m_key[7] = 8'hF3;    m_key[8] = 8'hCD;    m_key[9] = 8'hC9;    m_key[10] = 8'h87;    m_key[11] = 8'h67;    m_key[12] = 8'h9F;    m_key[13] = 8'h9F;    m_key[14] = 8'h81;    m_key[15] = 8'hD1;    m_key[16] = 8'hE9;    m_key[17] = 8'h3B;    m_key[18] = 8'h3B;    m_key[19] = 8'hB1;    m_key[20] = 8'hAD;    m_key[21] = 8'h15;    m_key[22] = 8'h31;    m_key[23] = 8'h77;
    m_iv[0] = 8'hD7;    m_iv[1] = 8'h39;    m_iv[2] = 8'h54;    m_iv[3] = 8'h3B;    m_iv[4] = 8'h8D;    m_iv[5] = 8'h8E;    m_iv[6] = 8'h3B;    m_iv[7] = 8'h13;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hF1; m_exp[0] = 8'h7B;    m_in[1] = 8'hBF; m_exp[1] = 8'h1E;    m_in[2] = 8'hFC; m_exp[2] = 8'h67;    m_in[3] = 8'hB0; m_exp[3] = 8'h35;
    m_in[4] = 8'h34; m_exp[4] = 8'h95;    m_in[5] = 8'h2D; m_exp[5] = 8'hD3;    m_in[6] = 8'h4C; m_exp[6] = 8'h93;    m_in[7] = 8'h6E; m_exp[7] = 8'hF4;

    run_msg("c1_ko0_m0_d0_n8");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'h29;    m_key[1] = 8'h6B;    m_key[2] = 8'hEF;    m_key[3] = 8'h29;    m_key[4] = 8'h89;    m_key[5] = 8'h99;    m_key[6] = 8'h19;    m_key[7] = 8'hA7;    m_key[8] = 8'hB7;    m_key[9] = 8'hFF;    m_key[10] = 8'hBD;    m_key[11] = 8'h3B;    m_key[12] = 8'h0D;    m_key[13] = 8'h6F;    m_key[14] = 8'h59;    m_key[15] = 8'h73;    m_key[16] = 8'hAB;    m_key[17] = 8'hF3;    m_key[18] = 8'h8D;    m_key[19] = 8'h2F;    m_key[20] = 8'hDD;    m_key[21] = 8'hB3;    m_key[22] = 8'h85;    m_key[23] = 8'hF9;
    m_iv[0] = 8'h40;    m_iv[1] = 8'hA9;    m_iv[2] = 8'h80;    m_iv[3] = 8'hBD;    m_iv[4] = 8'h3F;    m_iv[5] = 8'h4E;    m_iv[6] = 8'hD9;    m_iv[7] = 8'h5A;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hC7; m_exp[0] = 8'h8C;    m_in[1] = 8'h10; m_exp[1] = 8'hAC;    m_in[2] = 8'hAE; m_exp[2] = 8'h07;    m_in[3] = 8'hF6; m_exp[3] = 8'hCE;
    m_in[4] = 8'h72; m_exp[4] = 8'h1E;    m_in[5] = 8'hCE; m_exp[5] = 8'h33;    m_in[6] = 8'h6E; m_exp[6] = 8'h59;    m_in[7] = 8'h8C; m_exp[7] = 8'h65;
    m_in[8] = 8'h40; m_exp[8] = 8'h4D;    m_in[9] = 8'h8A; m_exp[9] = 8'h7E;    m_in[10] = 8'h70; m_exp[10] = 8'h3B;    m_in[11] = 8'hD9; m_exp[11] = 8'h14;
    m_in[12] = 8'h89; m_exp[12] = 8'hEE;    m_in[13] = 8'h74; m_exp[13] = 8'hBB;    m_in[14] = 8'h02; m_exp[14] = 8'hBC;    m_in[15] = 8'h65; m_exp[15] = 8'hAD;
    m_in[16] = 8'hD6; m_exp[16] = 8'h93;    m_in[17] = 8'h56; m_exp[17] = 8'h7C;    m_in[18] = 8'h2B; m_exp[18] = 8'h84;    m_in[19] = 8'h42; m_exp[19] = 8'hAA;
    m_in[20] = 8'h7C; m_exp[20] = 8'h04;    m_in[21] = 8'h06; m_exp[21] = 8'hB5;    m_in[22] = 8'hCB; m_exp[22] = 8'hF8;    m_in[23] = 8'hA5; m_exp[23] = 8'h40;

    run_msg("c1_ko0_m0_d0_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 40; m_flags = 5'h00;
    m_key[0] = 8'h0F;    m_key[1] = 8'hF5;    m_key[2] = 8'h4F;    m_key[3] = 8'h65;    m_key[4] = 8'h05;    m_key[5] = 8'hD7;    m_key[6] = 8'h59;    m_key[7] = 8'h89;    m_key[8] = 8'h5B;    m_key[9] = 8'hDD;    m_key[10] = 8'h93;    m_key[11] = 8'hD1;    m_key[12] = 8'hB1;    m_key[13] = 8'h13;    m_key[14] = 8'h79;    m_key[15] = 8'hA3;    m_key[16] = 8'h23;    m_key[17] = 8'h67;    m_key[18] = 8'h97;    m_key[19] = 8'h77;    m_key[20] = 8'h95;    m_key[21] = 8'h7F;    m_key[22] = 8'h81;    m_key[23] = 8'h43;
    m_iv[0] = 8'h20;    m_iv[1] = 8'h08;    m_iv[2] = 8'h74;    m_iv[3] = 8'h97;    m_iv[4] = 8'h97;    m_iv[5] = 8'hF2;    m_iv[6] = 8'hA7;    m_iv[7] = 8'h02;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h23; m_exp[0] = 8'h66;    m_in[1] = 8'h42; m_exp[1] = 8'h97;    m_in[2] = 8'hFB; m_exp[2] = 8'hD9;    m_in[3] = 8'hD4; m_exp[3] = 8'h2E;
    m_in[4] = 8'h46; m_exp[4] = 8'h7F;    m_in[5] = 8'h65; m_exp[5] = 8'h70;    m_in[6] = 8'h90; m_exp[6] = 8'h1B;    m_in[7] = 8'h66; m_exp[7] = 8'h9B;
    m_in[8] = 8'h2C; m_exp[8] = 8'hF7;    m_in[9] = 8'h9C; m_exp[9] = 8'hA0;    m_in[10] = 8'h16; m_exp[10] = 8'h32;    m_in[11] = 8'h3B; m_exp[11] = 8'h23;
    m_in[12] = 8'h7C; m_exp[12] = 8'hF5;    m_in[13] = 8'h01; m_exp[13] = 8'h75;    m_in[14] = 8'h2D; m_exp[14] = 8'h6C;    m_in[15] = 8'h87; m_exp[15] = 8'h1E;
    m_in[16] = 8'h51; m_exp[16] = 8'hF4;    m_in[17] = 8'h80; m_exp[17] = 8'hA3;    m_in[18] = 8'hE4; m_exp[18] = 8'h5B;    m_in[19] = 8'hA6; m_exp[19] = 8'hCE;
    m_in[20] = 8'hEB; m_exp[20] = 8'hBA;    m_in[21] = 8'h70; m_exp[21] = 8'h38;    m_in[22] = 8'hEE; m_exp[22] = 8'h68;    m_in[23] = 8'hAF; m_exp[23] = 8'h5D;
    m_in[24] = 8'hA3; m_exp[24] = 8'hC3;    m_in[25] = 8'hBB; m_exp[25] = 8'h20;    m_in[26] = 8'h39; m_exp[26] = 8'h14;    m_in[27] = 8'h3D; m_exp[27] = 8'h87;
    m_in[28] = 8'h50; m_exp[28] = 8'hC5;    m_in[29] = 8'h7E; m_exp[29] = 8'hEE;    m_in[30] = 8'hAF; m_exp[30] = 8'h82;    m_in[31] = 8'h7A; m_exp[31] = 8'hBA;
    m_in[32] = 8'hF4; m_exp[32] = 8'h46;    m_in[33] = 8'h39; m_exp[33] = 8'hFB;    m_in[34] = 8'hB6; m_exp[34] = 8'h66;    m_in[35] = 8'h69; m_exp[35] = 8'h42;
    m_in[36] = 8'h56; m_exp[36] = 8'h0F;    m_in[37] = 8'h8F; m_exp[37] = 8'h6C;    m_in[38] = 8'h9C; m_exp[38] = 8'h8F;    m_in[39] = 8'hE8; m_exp[39] = 8'h8A;

    run_msg("c1_ko0_m0_d1_n40");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 64; m_flags = 5'h00;
    m_key[0] = 8'hEB;    m_key[1] = 8'hEF;    m_key[2] = 8'hD1;    m_key[3] = 8'h9B;    m_key[4] = 8'hBB;    m_key[5] = 8'h6D;    m_key[6] = 8'hAD;    m_key[7] = 8'h4B;    m_key[8] = 8'h47;    m_key[9] = 8'h75;    m_key[10] = 8'h2B;    m_key[11] = 8'h5D;    m_key[12] = 8'hA7;    m_key[13] = 8'h45;    m_key[14] = 8'hBB;    m_key[15] = 8'h6D;    m_key[16] = 8'hA5;    m_key[17] = 8'h7B;    m_key[18] = 8'h77;    m_key[19] = 8'h01;    m_key[20] = 8'hF9;    m_key[21] = 8'hED;    m_key[22] = 8'h2D;    m_key[23] = 8'h35;
    m_iv[0] = 8'h0C;    m_iv[1] = 8'h56;    m_iv[2] = 8'hA9;    m_iv[3] = 8'h2D;    m_iv[4] = 8'h38;    m_iv[5] = 8'h2F;    m_iv[6] = 8'h21;    m_iv[7] = 8'hE4;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hEB; m_exp[0] = 8'h4B;    m_in[1] = 8'h12; m_exp[1] = 8'h0B;    m_in[2] = 8'hC3; m_exp[2] = 8'hFE;    m_in[3] = 8'h82; m_exp[3] = 8'hFA;
    m_in[4] = 8'hA5; m_exp[4] = 8'h6F;    m_in[5] = 8'hE0; m_exp[5] = 8'h0F;    m_in[6] = 8'h5E; m_exp[6] = 8'h10;    m_in[7] = 8'h28; m_exp[7] = 8'h5A;
    m_in[8] = 8'h82; m_exp[8] = 8'hB7;    m_in[9] = 8'hC4; m_exp[9] = 8'h92;    m_in[10] = 8'hCA; m_exp[10] = 8'h21;    m_in[11] = 8'hE2; m_exp[11] = 8'h22;
    m_in[12] = 8'h34; m_exp[12] = 8'hCD;    m_in[13] = 8'h4F; m_exp[13] = 8'h0C;    m_in[14] = 8'h4C; m_exp[14] = 8'h14;    m_in[15] = 8'hB1; m_exp[15] = 8'h92;
    m_in[16] = 8'h4C; m_exp[16] = 8'hBC;    m_in[17] = 8'hD9; m_exp[17] = 8'h67;    m_in[18] = 8'h8D; m_exp[18] = 8'hD1;    m_in[19] = 8'h5F; m_exp[19] = 8'hD5;
    m_in[20] = 8'h2A; m_exp[20] = 8'h2A;    m_in[21] = 8'hB3; m_exp[21] = 8'h42;    m_in[22] = 8'hB3; m_exp[22] = 8'h90;    m_in[23] = 8'hBC; m_exp[23] = 8'h0C;
    m_in[24] = 8'h76; m_exp[24] = 8'hEB;    m_in[25] = 8'h98; m_exp[25] = 8'hA5;    m_in[26] = 8'h15; m_exp[26] = 8'hBA;    m_in[27] = 8'hDB; m_exp[27] = 8'h98;
    m_in[28] = 8'h1F; m_exp[28] = 8'h26;    m_in[29] = 8'hE5; m_exp[29] = 8'h8C;    m_in[30] = 8'h9B; m_exp[30] = 8'hCF;    m_in[31] = 8'hF5; m_exp[31] = 8'h66;
    m_in[32] = 8'h83; m_exp[32] = 8'h7E;    m_in[33] = 8'h92; m_exp[33] = 8'hB3;    m_in[34] = 8'h60; m_exp[34] = 8'h41;    m_in[35] = 8'h2D; m_exp[35] = 8'h3C;
    m_in[36] = 8'h27; m_exp[36] = 8'h46;    m_in[37] = 8'h40; m_exp[37] = 8'h13;    m_in[38] = 8'h6D; m_exp[38] = 8'h8D;    m_in[39] = 8'h37; m_exp[39] = 8'h01;
    m_in[40] = 8'hF1; m_exp[40] = 8'h92;    m_in[41] = 8'h91; m_exp[41] = 8'h4D;    m_in[42] = 8'hB8; m_exp[42] = 8'h90;    m_in[43] = 8'hC1; m_exp[43] = 8'hF7;
    m_in[44] = 8'hC8; m_exp[44] = 8'h09;    m_in[45] = 8'h0D; m_exp[45] = 8'h17;    m_in[46] = 8'h7E; m_exp[46] = 8'hCB;    m_in[47] = 8'hAE; m_exp[47] = 8'h93;
    m_in[48] = 8'h64; m_exp[48] = 8'hAE;    m_in[49] = 8'hB7; m_exp[49] = 8'h6E;    m_in[50] = 8'hA3; m_exp[50] = 8'h0F;    m_in[51] = 8'h59; m_exp[51] = 8'hC4;
    m_in[52] = 8'h62; m_exp[52] = 8'h0D;    m_in[53] = 8'h83; m_exp[53] = 8'hDF;    m_in[54] = 8'hD8; m_exp[54] = 8'hCE;    m_in[55] = 8'h2A; m_exp[55] = 8'h92;
    m_in[56] = 8'h8B; m_exp[56] = 8'hBE;    m_in[57] = 8'hBA; m_exp[57] = 8'h22;    m_in[58] = 8'hFE; m_exp[58] = 8'h51;    m_in[59] = 8'h0A; m_exp[59] = 8'h2D;
    m_in[60] = 8'h86; m_exp[60] = 8'h9D;    m_in[61] = 8'hFB; m_exp[61] = 8'h58;    m_in[62] = 8'h17; m_exp[62] = 8'hCE;    m_in[63] = 8'hCE; m_exp[63] = 8'hC5;

    run_msg("c1_ko0_m0_d1_n64");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'h45;    m_key[1] = 8'h7D;    m_key[2] = 8'h99;    m_key[3] = 8'h9D;    m_key[4] = 8'h19;    m_key[5] = 8'hDF;    m_key[6] = 8'h2D;    m_key[7] = 8'hED;    m_key[8] = 8'hE9;    m_key[9] = 8'hB1;    m_key[10] = 8'h61;    m_key[11] = 8'hF5;    m_key[12] = 8'hBD;    m_key[13] = 8'hA5;    m_key[14] = 8'hF9;    m_key[15] = 8'h7B;    m_key[16] = 8'hF5;    m_key[17] = 8'h9D;    m_key[18] = 8'hC9;    m_key[19] = 8'h87;    m_key[20] = 8'h15;    m_key[21] = 8'h6F;    m_key[22] = 8'hAB;    m_key[23] = 8'h79;
    m_iv[0] = 8'h23;    m_iv[1] = 8'h9D;    m_iv[2] = 8'hC5;    m_iv[3] = 8'h99;    m_iv[4] = 8'hF9;    m_iv[5] = 8'h8D;    m_iv[6] = 8'hDC;    m_iv[7] = 8'h84;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hF8; m_exp[0] = 8'h7E;    m_in[1] = 8'hC6; m_exp[1] = 8'hE3;    m_in[2] = 8'h9D; m_exp[2] = 8'h69;    m_in[3] = 8'hD7; m_exp[3] = 8'h0D;
    m_in[4] = 8'hF7; m_exp[4] = 8'hAC;    m_in[5] = 8'hA8; m_exp[5] = 8'h44;    m_in[6] = 8'hAF; m_exp[6] = 8'hCA;    m_in[7] = 8'hB3; m_exp[7] = 8'hFA;
    m_in[8] = 8'h14; m_exp[8] = 8'hB1;    m_in[9] = 8'h71; m_exp[9] = 8'h5A;    m_in[10] = 8'hD9; m_exp[10] = 8'h8D;    m_in[11] = 8'hEC; m_exp[11] = 8'hD7;
    m_in[12] = 8'h3D; m_exp[12] = 8'h79;    m_in[13] = 8'hF8; m_exp[13] = 8'hBF;    m_in[14] = 8'hD9; m_exp[14] = 8'h2E;    m_in[15] = 8'h61; m_exp[15] = 8'h3A;
    m_in[16] = 8'hF0; m_exp[16] = 8'h8D;    m_in[17] = 8'hCD; m_exp[17] = 8'h9A;    m_in[18] = 8'hE7; m_exp[18] = 8'h9C;    m_in[19] = 8'h6E; m_exp[19] = 8'h01;
    m_in[20] = 8'h65; m_exp[20] = 8'hC8;    m_in[21] = 8'h2A; m_exp[21] = 8'h16;    m_in[22] = 8'hE8; m_exp[22] = 8'h0A;    m_in[23] = 8'h53; m_exp[23] = 8'h14;

    run_msg("c1_ko0_m1_d0_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h21;    m_key[1] = 8'h57;    m_key[2] = 8'h2B;    m_key[3] = 8'hEB;    m_key[4] = 8'h71;    m_key[5] = 8'h29;    m_key[6] = 8'h39;    m_key[7] = 8'h15;    m_key[8] = 8'hE9;    m_key[9] = 8'hAD;    m_key[10] = 8'hAB;    m_key[11] = 8'hFF;    m_key[12] = 8'h9F;    m_key[13] = 8'h55;    m_key[14] = 8'hC5;    m_key[15] = 8'hFD;    m_key[16] = 8'hF5;    m_key[17] = 8'h9D;    m_key[18] = 8'hD1;    m_key[19] = 8'h01;    m_key[20] = 8'h7D;    m_key[21] = 8'hEB;    m_key[22] = 8'h5F;    m_key[23] = 8'hB5;
    m_iv[0] = 8'h1E;    m_iv[1] = 8'h83;    m_iv[2] = 8'h05;    m_iv[3] = 8'h96;    m_iv[4] = 8'h36;    m_iv[5] = 8'h46;    m_iv[6] = 8'h9F;    m_iv[7] = 8'hAB;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h6E; m_exp[0] = 8'h3D;    m_in[1] = 8'h99; m_exp[1] = 8'h9E;    m_in[2] = 8'h88; m_exp[2] = 8'h38;    m_in[3] = 8'h68; m_exp[3] = 8'h9D;
    m_in[4] = 8'hE8; m_exp[4] = 8'hB6;    m_in[5] = 8'h1E; m_exp[5] = 8'hD8;    m_in[6] = 8'hA9; m_exp[6] = 8'h89;    m_in[7] = 8'h4B; m_exp[7] = 8'hD0;
    m_in[8] = 8'h47; m_exp[8] = 8'h7A;    m_in[9] = 8'h3F; m_exp[9] = 8'hDA;    m_in[10] = 8'h60; m_exp[10] = 8'h6A;    m_in[11] = 8'hBF; m_exp[11] = 8'h93;
    m_in[12] = 8'h8F; m_exp[12] = 8'h22;    m_in[13] = 8'h01; m_exp[13] = 8'h69;    m_in[14] = 8'hF5; m_exp[14] = 8'h0E;    m_in[15] = 8'h30; m_exp[15] = 8'h14;
    m_in[16] = 8'h87; m_exp[16] = 8'h20;    m_in[17] = 8'h70; m_exp[17] = 8'hB5;    m_in[18] = 8'h94; m_exp[18] = 8'h5A;    m_in[19] = 8'h05; m_exp[19] = 8'h9B;
    m_in[20] = 8'h07; m_exp[20] = 8'h53;    m_in[21] = 8'hA0; m_exp[21] = 8'hAA;    m_in[22] = 8'hF9; m_exp[22] = 8'h36;    m_in[23] = 8'h9B; m_exp[23] = 8'h70;
    m_in[24] = 8'h3E; m_exp[24] = 8'h86;    m_in[25] = 8'hD5; m_exp[25] = 8'hE5;    m_in[26] = 8'h42; m_exp[26] = 8'hA4;    m_in[27] = 8'h34; m_exp[27] = 8'hB1;
    m_in[28] = 8'h2C; m_exp[28] = 8'h06;    m_in[29] = 8'h48; m_exp[29] = 8'h0D;    m_in[30] = 8'h25; m_exp[30] = 8'h6B;    m_in[31] = 8'h8A; m_exp[31] = 8'h36;
    m_in[32] = 8'h33; m_exp[32] = 8'hE0;    m_in[33] = 8'h45; m_exp[33] = 8'h43;    m_in[34] = 8'h4F; m_exp[34] = 8'hDA;    m_in[35] = 8'h95; m_exp[35] = 8'h82;
    m_in[36] = 8'hC1; m_exp[36] = 8'hAA;    m_in[37] = 8'h40; m_exp[37] = 8'h45;    m_in[38] = 8'hD5; m_exp[38] = 8'h62;    m_in[39] = 8'hAE; m_exp[39] = 8'hB6;
    m_in[40] = 8'h72; m_exp[40] = 8'hDE;    m_in[41] = 8'hCA; m_exp[41] = 8'h79;    m_in[42] = 8'hDC; m_exp[42] = 8'hEF;    m_in[43] = 8'hCF; m_exp[43] = 8'h25;
    m_in[44] = 8'hDA; m_exp[44] = 8'hB8;    m_in[45] = 8'hF9; m_exp[45] = 8'h3D;    m_in[46] = 8'h2B; m_exp[46] = 8'h64;    m_in[47] = 8'h8B; m_exp[47] = 8'hDC;
    m_in[48] = 8'h5B; m_exp[48] = 8'h89;    m_in[49] = 8'h7D; m_exp[49] = 8'h8E;    m_in[50] = 8'h6B; m_exp[50] = 8'h55;    m_in[51] = 8'hDB; m_exp[51] = 8'h46;
    m_in[52] = 8'h1F; m_exp[52] = 8'hAF;    m_in[53] = 8'hC4; m_exp[53] = 8'hB0;    m_in[54] = 8'h35; m_exp[54] = 8'h41;    m_in[55] = 8'h92; m_exp[55] = 8'h63;
    m_in[56] = 8'hE1; m_exp[56] = 8'hE1;    m_in[57] = 8'h62; m_exp[57] = 8'hBB;    m_in[58] = 8'h34; m_exp[58] = 8'h93;    m_in[59] = 8'h48; m_exp[59] = 8'h3F;
    m_in[60] = 8'hCF; m_exp[60] = 8'hB0;    m_in[61] = 8'h1B; m_exp[61] = 8'h64;    m_in[62] = 8'hE7; m_exp[62] = 8'h40;    m_in[63] = 8'hCE; m_exp[63] = 8'h77;
    m_in[64] = 8'h06; m_exp[64] = 8'hCA;    m_in[65] = 8'h1E; m_exp[65] = 8'h6F;    m_in[66] = 8'h91; m_exp[66] = 8'h69;    m_in[67] = 8'hBF; m_exp[67] = 8'hCA;
    m_in[68] = 8'h03; m_exp[68] = 8'hA6;    m_in[69] = 8'h8B; m_exp[69] = 8'h31;    m_in[70] = 8'h4B; m_exp[70] = 8'h4C;    m_in[71] = 8'hF7; m_exp[71] = 8'h9B;

    run_msg("c1_ko0_m1_d0_n72");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'hA7;    m_key[1] = 8'h3F;    m_key[2] = 8'h0D;    m_key[3] = 8'h33;    m_key[4] = 8'hF9;    m_key[5] = 8'h39;    m_key[6] = 8'h97;    m_key[7] = 8'hB1;    m_key[8] = 8'h13;    m_key[9] = 8'h3F;    m_key[10] = 8'h3B;    m_key[11] = 8'h0B;    m_key[12] = 8'h23;    m_key[13] = 8'hF7;    m_key[14] = 8'hD3;    m_key[15] = 8'h43;    m_key[16] = 8'h5F;    m_key[17] = 8'hAD;    m_key[18] = 8'h97;    m_key[19] = 8'h1B;    m_key[20] = 8'h81;    m_key[21] = 8'h19;    m_key[22] = 8'h59;    m_key[23] = 8'h45;
    m_iv[0] = 8'hCE;    m_iv[1] = 8'h33;    m_iv[2] = 8'hDD;    m_iv[3] = 8'h70;    m_iv[4] = 8'h92;    m_iv[5] = 8'h94;    m_iv[6] = 8'h7D;    m_iv[7] = 8'h94;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h4F; m_exp[0] = 8'h5A;    m_in[1] = 8'h6F; m_exp[1] = 8'hFF;    m_in[2] = 8'h80; m_exp[2] = 8'h65;    m_in[3] = 8'hAD; m_exp[3] = 8'h03;
    m_in[4] = 8'h5B; m_exp[4] = 8'hCD;    m_in[5] = 8'hC2; m_exp[5] = 8'hAE;    m_in[6] = 8'h87; m_exp[6] = 8'h8B;    m_in[7] = 8'h52; m_exp[7] = 8'h86;
    m_in[8] = 8'h00; m_exp[8] = 8'h7C;    m_in[9] = 8'h1F; m_exp[9] = 8'h7D;    m_in[10] = 8'h71; m_exp[10] = 8'hD7;    m_in[11] = 8'hB7; m_exp[11] = 8'h37;
    m_in[12] = 8'h73; m_exp[12] = 8'h48;    m_in[13] = 8'h59; m_exp[13] = 8'h77;    m_in[14] = 8'h4E; m_exp[14] = 8'h4C;    m_in[15] = 8'h8A; m_exp[15] = 8'h55;
    m_in[16] = 8'h66; m_exp[16] = 8'hB1;    m_in[17] = 8'h56; m_exp[17] = 8'hB3;    m_in[18] = 8'hC8; m_exp[18] = 8'hFF;    m_in[19] = 8'hBB; m_exp[19] = 8'h5A;
    m_in[20] = 8'hAE; m_exp[20] = 8'h03;    m_in[21] = 8'h92; m_exp[21] = 8'hBB;    m_in[22] = 8'h7E; m_exp[22] = 8'h39;    m_in[23] = 8'h1C; m_exp[23] = 8'h72;
    m_in[24] = 8'hA5; m_exp[24] = 8'h96;    m_in[25] = 8'hEA; m_exp[25] = 8'h14;    m_in[26] = 8'h60; m_exp[26] = 8'h89;    m_in[27] = 8'h61; m_exp[27] = 8'h34;
    m_in[28] = 8'h34; m_exp[28] = 8'hA8;    m_in[29] = 8'h8E; m_exp[29] = 8'h3E;    m_in[30] = 8'h00; m_exp[30] = 8'h41;    m_in[31] = 8'hFE; m_exp[31] = 8'h43;
    m_in[32] = 8'h47; m_exp[32] = 8'hE6;    m_in[33] = 8'hA2; m_exp[33] = 8'h81;    m_in[34] = 8'h99; m_exp[34] = 8'hC6;    m_in[35] = 8'hB8; m_exp[35] = 8'h40;
    m_in[36] = 8'hE1; m_exp[36] = 8'h74;    m_in[37] = 8'hBD; m_exp[37] = 8'hC6;    m_in[38] = 8'hD4; m_exp[38] = 8'h43;    m_in[39] = 8'hBA; m_exp[39] = 8'h9F;
    m_in[40] = 8'h82; m_exp[40] = 8'h0C;    m_in[41] = 8'h32; m_exp[41] = 8'h99;    m_in[42] = 8'hFC; m_exp[42] = 8'hFC;    m_in[43] = 8'hEC; m_exp[43] = 8'h37;
    m_in[44] = 8'h76; m_exp[44] = 8'hBE;    m_in[45] = 8'h99; m_exp[45] = 8'hF4;    m_in[46] = 8'hD5; m_exp[46] = 8'h54;    m_in[47] = 8'h84; m_exp[47] = 8'hDA;
    m_in[48] = 8'h68; m_exp[48] = 8'h92;    m_in[49] = 8'hEF; m_exp[49] = 8'h89;    m_in[50] = 8'hBE; m_exp[50] = 8'h61;    m_in[51] = 8'hB6; m_exp[51] = 8'hBE;
    m_in[52] = 8'hFC; m_exp[52] = 8'hFD;    m_in[53] = 8'hFC; m_exp[53] = 8'h7E;    m_in[54] = 8'h4E; m_exp[54] = 8'h48;    m_in[55] = 8'hB3; m_exp[55] = 8'hC0;
    m_in[56] = 8'h2B; m_exp[56] = 8'h54;    m_in[57] = 8'h73; m_exp[57] = 8'hBA;    m_in[58] = 8'h9E; m_exp[58] = 8'h0B;    m_in[59] = 8'hAB; m_exp[59] = 8'h95;
    m_in[60] = 8'h87; m_exp[60] = 8'hBB;    m_in[61] = 8'h32; m_exp[61] = 8'h35;    m_in[62] = 8'h5C; m_exp[62] = 8'h47;    m_in[63] = 8'h86; m_exp[63] = 8'h98;
    m_in[64] = 8'h00; m_exp[64] = 8'hDE;    m_in[65] = 8'hAD; m_exp[65] = 8'h96;    m_in[66] = 8'h63; m_exp[66] = 8'hEC;    m_in[67] = 8'h94; m_exp[67] = 8'hB6;
    m_in[68] = 8'h6D; m_exp[68] = 8'hF3;    m_in[69] = 8'hF8; m_exp[69] = 8'h76;    m_in[70] = 8'h67; m_exp[70] = 8'h92;    m_in[71] = 8'h56; m_exp[71] = 8'h80;

    run_msg("c1_ko0_m1_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h9F;    m_key[1] = 8'h23;    m_key[2] = 8'hCF;    m_key[3] = 8'h0B;    m_key[4] = 8'hDD;    m_key[5] = 8'h7B;    m_key[6] = 8'h93;    m_key[7] = 8'h83;    m_key[8] = 8'hF9;    m_key[9] = 8'h77;    m_key[10] = 8'hED;    m_key[11] = 8'hF5;    m_key[12] = 8'h95;    m_key[13] = 8'h9D;    m_key[14] = 8'h13;    m_key[15] = 8'h3D;    m_key[16] = 8'hB3;    m_key[17] = 8'h13;    m_key[18] = 8'hAD;    m_key[19] = 8'h6F;    m_key[20] = 8'hBB;    m_key[21] = 8'hDD;    m_key[22] = 8'h55;    m_key[23] = 8'hA3;
    m_iv[0] = 8'hF7;    m_iv[1] = 8'hAD;    m_iv[2] = 8'hC0;    m_iv[3] = 8'hAE;    m_iv[4] = 8'hE5;    m_iv[5] = 8'hDD;    m_iv[6] = 8'h60;    m_iv[7] = 8'h01;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hBF; m_exp[0] = 8'hED;    m_in[1] = 8'h11; m_exp[1] = 8'h83;    m_in[2] = 8'h7E; m_exp[2] = 8'h46;    m_in[3] = 8'hFC; m_exp[3] = 8'hC2;
    m_in[4] = 8'hBE; m_exp[4] = 8'h8C;    m_in[5] = 8'h3F; m_exp[5] = 8'h60;    m_in[6] = 8'hA3; m_exp[6] = 8'h92;    m_in[7] = 8'hF7; m_exp[7] = 8'h76;
    m_in[8] = 8'hA6; m_exp[8] = 8'h3D;    m_in[9] = 8'h4A; m_exp[9] = 8'hF9;    m_in[10] = 8'hA1; m_exp[10] = 8'h9E;    m_in[11] = 8'h05; m_exp[11] = 8'hB8;
    m_in[12] = 8'h68; m_exp[12] = 8'hF0;    m_in[13] = 8'hB8; m_exp[13] = 8'hA5;    m_in[14] = 8'hA1; m_exp[14] = 8'hD0;    m_in[15] = 8'h27; m_exp[15] = 8'h31;
    m_in[16] = 8'hA2; m_exp[16] = 8'hD9;    m_in[17] = 8'hC7; m_exp[17] = 8'h65;    m_in[18] = 8'hEF; m_exp[18] = 8'h6E;    m_in[19] = 8'h65; m_exp[19] = 8'h9D;
    m_in[20] = 8'hC8; m_exp[20] = 8'h3E;    m_in[21] = 8'h45; m_exp[21] = 8'h05;    m_in[22] = 8'hD8; m_exp[22] = 8'hF2;    m_in[23] = 8'h2D; m_exp[23] = 8'h18;
    m_in[24] = 8'hC4; m_exp[24] = 8'h01;    m_in[25] = 8'h12; m_exp[25] = 8'hF8;    m_in[26] = 8'hD0; m_exp[26] = 8'h3F;    m_in[27] = 8'hC6; m_exp[27] = 8'h03;
    m_in[28] = 8'h9A; m_exp[28] = 8'h32;    m_in[29] = 8'h02; m_exp[29] = 8'hCC;    m_in[30] = 8'h59; m_exp[30] = 8'h32;    m_in[31] = 8'hE9; m_exp[31] = 8'h5C;
    m_in[32] = 8'h43; m_exp[32] = 8'hA1;    m_in[33] = 8'hCC; m_exp[33] = 8'h38;    m_in[34] = 8'hB5; m_exp[34] = 8'h52;    m_in[35] = 8'h69; m_exp[35] = 8'h5B;
    m_in[36] = 8'hDF; m_exp[36] = 8'h03;    m_in[37] = 8'hAF; m_exp[37] = 8'h08;    m_in[38] = 8'h8B; m_exp[38] = 8'hDF;    m_in[39] = 8'h4D; m_exp[39] = 8'hDB;
    m_in[40] = 8'h26; m_exp[40] = 8'h5C;    m_in[41] = 8'h76; m_exp[41] = 8'h54;    m_in[42] = 8'hD5; m_exp[42] = 8'h61;    m_in[43] = 8'h42; m_exp[43] = 8'hB6;
    m_in[44] = 8'h7C; m_exp[44] = 8'h97;    m_in[45] = 8'h2B; m_exp[45] = 8'h8D;    m_in[46] = 8'h77; m_exp[46] = 8'h61;    m_in[47] = 8'h82; m_exp[47] = 8'h6F;
    m_in[48] = 8'h0B; m_exp[48] = 8'h65;    m_in[49] = 8'h45; m_exp[49] = 8'hD1;    m_in[50] = 8'h82; m_exp[50] = 8'hD3;    m_in[51] = 8'h19; m_exp[51] = 8'h91;
    m_in[52] = 8'hBE; m_exp[52] = 8'h02;    m_in[53] = 8'h97; m_exp[53] = 8'h12;    m_in[54] = 8'h6C; m_exp[54] = 8'h50;    m_in[55] = 8'h11; m_exp[55] = 8'h9F;
    m_in[56] = 8'h5A; m_exp[56] = 8'hBB;    m_in[57] = 8'h11; m_exp[57] = 8'hCC;    m_in[58] = 8'hA8; m_exp[58] = 8'hD8;    m_in[59] = 8'h71; m_exp[59] = 8'hAB;
    m_in[60] = 8'h05; m_exp[60] = 8'hED;    m_in[61] = 8'h2A; m_exp[61] = 8'h78;    m_in[62] = 8'h81; m_exp[62] = 8'hBE;    m_in[63] = 8'hB5; m_exp[63] = 8'hB3;
    m_in[64] = 8'hF2; m_exp[64] = 8'h8C;    m_in[65] = 8'h29; m_exp[65] = 8'h5F;    m_in[66] = 8'hB0; m_exp[66] = 8'h23;    m_in[67] = 8'h17; m_exp[67] = 8'h08;
    m_in[68] = 8'h66; m_exp[68] = 8'h18;    m_in[69] = 8'hA2; m_exp[69] = 8'h17;    m_in[70] = 8'hB0; m_exp[70] = 8'hD7;    m_in[71] = 8'h46; m_exp[71] = 8'h70;

    run_msg("c1_ko0_m1_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 64; m_flags = 5'h00;
    m_key[0] = 8'h87;    m_key[1] = 8'h31;    m_key[2] = 8'h17;    m_key[3] = 8'hF1;    m_key[4] = 8'h35;    m_key[5] = 8'h79;    m_key[6] = 8'hC7;    m_key[7] = 8'h7F;    m_key[8] = 8'h3D;    m_key[9] = 8'hBB;    m_key[10] = 8'h57;    m_key[11] = 8'h15;    m_key[12] = 8'h35;    m_key[13] = 8'h2D;    m_key[14] = 8'h5F;    m_key[15] = 8'h81;    m_key[16] = 8'h55;    m_key[17] = 8'h7D;    m_key[18] = 8'h73;    m_key[19] = 8'h8D;    m_key[20] = 8'hE3;    m_key[21] = 8'hD3;    m_key[22] = 8'h8D;    m_key[23] = 8'hA9;
    m_iv[0] = 8'h11;    m_iv[1] = 8'h8C;    m_iv[2] = 8'hC4;    m_iv[3] = 8'h3E;    m_iv[4] = 8'h13;    m_iv[5] = 8'h2B;    m_iv[6] = 8'hA6;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hB2; m_exp[0] = 8'hA5;    m_in[1] = 8'hD4; m_exp[1] = 8'h57;    m_in[2] = 8'hE9; m_exp[2] = 8'h24;    m_in[3] = 8'h85; m_exp[3] = 8'hBE;
    m_in[4] = 8'hA8; m_exp[4] = 8'h0B;    m_in[5] = 8'h5E; m_exp[5] = 8'h19;    m_in[6] = 8'h77; m_exp[6] = 8'hAD;    m_in[7] = 8'h82; m_exp[7] = 8'h92;
    m_in[8] = 8'h8E; m_exp[8] = 8'h96;    m_in[9] = 8'hBC; m_exp[9] = 8'h26;    m_in[10] = 8'h0C; m_exp[10] = 8'h5F;    m_in[11] = 8'h2B; m_exp[11] = 8'h39;
    m_in[12] = 8'h4C; m_exp[12] = 8'h3E;    m_in[13] = 8'hA7; m_exp[13] = 8'h3B;    m_in[14] = 8'hBC; m_exp[14] = 8'h8B;    m_in[15] = 8'hB6; m_exp[15] = 8'h48;
    m_in[16] = 8'hFF; m_exp[16] = 8'h51;    m_in[17] = 8'hD0; m_exp[17] = 8'hB3;    m_in[18] = 8'h8E; m_exp[18] = 8'hF5;    m_in[19] = 8'h45; m_exp[19] = 8'hFB;
    m_in[20] = 8'h5B; m_exp[20] = 8'h09;    m_in[21] = 8'h9C; m_exp[21] = 8'h95;    m_in[22] = 8'hBD; m_exp[22] = 8'h97;    m_in[23] = 8'h3B; m_exp[23] = 8'h9A;
    m_in[24] = 8'h64; m_exp[24] = 8'hDE;    m_in[25] = 8'h8F; m_exp[25] = 8'h44;    m_in[26] = 8'h66; m_exp[26] = 8'hF0;    m_in[27] = 8'h2C; m_exp[27] = 8'h26;
    m_in[28] = 8'h7B; m_exp[28] = 8'h89;    m_in[29] = 8'hCA; m_exp[29] = 8'h90;    m_in[30] = 8'h42; m_exp[30] = 8'h30;    m_in[31] = 8'hDD; m_exp[31] = 8'hBD;
    m_in[32] = 8'h9C; m_exp[32] = 8'hA0;    m_in[33] = 8'h54; m_exp[33] = 8'h50;    m_in[34] = 8'hB7; m_exp[34] = 8'h5D;    m_in[35] = 8'h38; m_exp[35] = 8'hB2;
    m_in[36] = 8'h42; m_exp[36] = 8'h73;    m_in[37] = 8'hF6; m_exp[37] = 8'h53;    m_in[38] = 8'h9C; m_exp[38] = 8'hF0;    m_in[39] = 8'hB4; m_exp[39] = 8'h6A;
    m_in[40] = 8'h3E; m_exp[40] = 8'hB1;    m_in[41] = 8'hD8; m_exp[41] = 8'h53;    m_in[42] = 8'hA9; m_exp[42] = 8'hC9;    m_in[43] = 8'h07; m_exp[43] = 8'h1B;
    m_in[44] = 8'hDA; m_exp[44] = 8'h71;    m_in[45] = 8'hE6; m_exp[45] = 8'h09;    m_in[46] = 8'hDE; m_exp[46] = 8'hAA;    m_in[47] = 8'h9F; m_exp[47] = 8'h42;
    m_in[48] = 8'h67; m_exp[48] = 8'hAB;    m_in[49] = 8'h51; m_exp[49] = 8'h4B;    m_in[50] = 8'hED; m_exp[50] = 8'h56;    m_in[51] = 8'h6E; m_exp[51] = 8'hDB;
    m_in[52] = 8'hEE; m_exp[52] = 8'h24;    m_in[53] = 8'hC2; m_exp[53] = 8'h7B;    m_in[54] = 8'h3F; m_exp[54] = 8'hD8;    m_in[55] = 8'hC9; m_exp[55] = 8'h58;
    m_in[56] = 8'h44; m_exp[56] = 8'h54;    m_in[57] = 8'h30; m_exp[57] = 8'h62;    m_in[58] = 8'h12; m_exp[58] = 8'h09;    m_in[59] = 8'hA0; m_exp[59] = 8'h66;
    m_in[60] = 8'hBB; m_exp[60] = 8'hB8;    m_in[61] = 8'h2A; m_exp[61] = 8'hB7;    m_in[62] = 8'hDE; m_exp[62] = 8'h14;    m_in[63] = 8'hF9; m_exp[63] = 8'h6A;

    run_msg("c1_ko0_m4_d0_n64");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'h71;    m_key[1] = 8'h8F;    m_key[2] = 8'h3B;    m_key[3] = 8'hAF;    m_key[4] = 8'h95;    m_key[5] = 8'h43;    m_key[6] = 8'hF3;    m_key[7] = 8'h63;    m_key[8] = 8'hE9;    m_key[9] = 8'hC3;    m_key[10] = 8'hDF;    m_key[11] = 8'hEF;    m_key[12] = 8'h95;    m_key[13] = 8'hD9;    m_key[14] = 8'hCD;    m_key[15] = 8'h47;    m_key[16] = 8'hBB;    m_key[17] = 8'h6F;    m_key[18] = 8'h73;    m_key[19] = 8'h6D;    m_key[20] = 8'hEF;    m_key[21] = 8'hD5;    m_key[22] = 8'hB1;    m_key[23] = 8'hF1;
    m_iv[0] = 8'h9B;    m_iv[1] = 8'h33;    m_iv[2] = 8'hD9;    m_iv[3] = 8'h47;    m_iv[4] = 8'h72;    m_iv[5] = 8'h0A;    m_iv[6] = 8'hB3;    m_iv[7] = 8'h05;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h43; m_exp[0] = 8'hD5;    m_in[1] = 8'h75; m_exp[1] = 8'h97;    m_in[2] = 8'h86; m_exp[2] = 8'hD0;    m_in[3] = 8'h29; m_exp[3] = 8'h6E;
    m_in[4] = 8'h23; m_exp[4] = 8'h70;    m_in[5] = 8'hC7; m_exp[5] = 8'h44;    m_in[6] = 8'h23; m_exp[6] = 8'h9F;    m_in[7] = 8'hE4; m_exp[7] = 8'h4A;
    m_in[8] = 8'hB7; m_exp[8] = 8'h28;    m_in[9] = 8'h70; m_exp[9] = 8'h4A;    m_in[10] = 8'h5C; m_exp[10] = 8'h10;    m_in[11] = 8'h4F; m_exp[11] = 8'hC4;
    m_in[12] = 8'hC0; m_exp[12] = 8'h68;    m_in[13] = 8'h66; m_exp[13] = 8'h7A;    m_in[14] = 8'h3D; m_exp[14] = 8'h1C;    m_in[15] = 8'h1D; m_exp[15] = 8'h32;
    m_in[16] = 8'hB7; m_exp[16] = 8'h95;    m_in[17] = 8'h34; m_exp[17] = 8'h01;    m_in[18] = 8'hB7; m_exp[18] = 8'h13;    m_in[19] = 8'hAE; m_exp[19] = 8'h62;
    m_in[20] = 8'h4E; m_exp[20] = 8'h54;    m_in[21] = 8'h11; m_exp[21] = 8'h1B;    m_in[22] = 8'h1B; m_exp[22] = 8'hA7;    m_in[23] = 8'h3A; m_exp[23] = 8'hD9;

    run_msg("c1_ko0_m4_d0_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 1; m_keynew = 1; m_len = 40; m_flags = 5'h00;
    m_key[0] = 8'hED;    m_key[1] = 8'hB9;    m_key[2] = 8'h25;    m_key[3] = 8'hD9;    m_key[4] = 8'h7F;    m_key[5] = 8'h0B;    m_key[6] = 8'h67;    m_key[7] = 8'h23;    m_key[8] = 8'hF5;    m_key[9] = 8'h8F;    m_key[10] = 8'hE7;    m_key[11] = 8'hD3;    m_key[12] = 8'h19;    m_key[13] = 8'h97;    m_key[14] = 8'hE9;    m_key[15] = 8'hF3;    m_key[16] = 8'h0B;    m_key[17] = 8'h83;    m_key[18] = 8'hDB;    m_key[19] = 8'h51;    m_key[20] = 8'h2F;    m_key[21] = 8'hCF;    m_key[22] = 8'h97;    m_key[23] = 8'h17;
    m_iv[0] = 8'hCF;    m_iv[1] = 8'h39;    m_iv[2] = 8'hEF;    m_iv[3] = 8'hD7;    m_iv[4] = 8'h18;    m_iv[5] = 8'hF6;    m_iv[6] = 8'hA6;    m_iv[7] = 8'h44;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h05; m_exp[0] = 8'h4F;    m_in[1] = 8'hE3; m_exp[1] = 8'h57;    m_in[2] = 8'hC0; m_exp[2] = 8'h1A;    m_in[3] = 8'h37; m_exp[3] = 8'hBF;
    m_in[4] = 8'hAE; m_exp[4] = 8'h1A;    m_in[5] = 8'h08; m_exp[5] = 8'hF4;    m_in[6] = 8'h7E; m_exp[6] = 8'hD9;    m_in[7] = 8'hB4; m_exp[7] = 8'hEE;
    m_in[8] = 8'h87; m_exp[8] = 8'hF1;    m_in[9] = 8'hD0; m_exp[9] = 8'h11;    m_in[10] = 8'hB9; m_exp[10] = 8'h0D;    m_in[11] = 8'hF6; m_exp[11] = 8'hA4;
    m_in[12] = 8'hE3; m_exp[12] = 8'hDC;    m_in[13] = 8'h9C; m_exp[13] = 8'h7B;    m_in[14] = 8'h71; m_exp[14] = 8'h77;    m_in[15] = 8'h57; m_exp[15] = 8'h01;
    m_in[16] = 8'hA9; m_exp[16] = 8'h28;    m_in[17] = 8'hD6; m_exp[17] = 8'h24;    m_in[18] = 8'h46; m_exp[18] = 8'hF9;    m_in[19] = 8'h1E; m_exp[19] = 8'hD3;
    m_in[20] = 8'h9C; m_exp[20] = 8'h41;    m_in[21] = 8'hB1; m_exp[21] = 8'h11;    m_in[22] = 8'h2C; m_exp[22] = 8'h29;    m_in[23] = 8'h18; m_exp[23] = 8'h85;
    m_in[24] = 8'h38; m_exp[24] = 8'h9C;    m_in[25] = 8'h66; m_exp[25] = 8'h51;    m_in[26] = 8'h3B; m_exp[26] = 8'hC8;    m_in[27] = 8'h7E; m_exp[27] = 8'hE7;
    m_in[28] = 8'h73; m_exp[28] = 8'hFF;    m_in[29] = 8'h60; m_exp[29] = 8'hF9;    m_in[30] = 8'hC0; m_exp[30] = 8'h51;    m_in[31] = 8'h2B; m_exp[31] = 8'h57;
    m_in[32] = 8'hF9; m_exp[32] = 8'h75;    m_in[33] = 8'h3B; m_exp[33] = 8'hED;    m_in[34] = 8'h3C; m_exp[34] = 8'h9D;    m_in[35] = 8'hD1; m_exp[35] = 8'h11;
    m_in[36] = 8'h48; m_exp[36] = 8'hF6;    m_in[37] = 8'h76; m_exp[37] = 8'h03;    m_in[38] = 8'h8C; m_exp[38] = 8'hF4;    m_in[39] = 8'h94; m_exp[39] = 8'hCA;

    run_msg("c1_ko0_m4_d1_n40");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 1; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'h37;    m_key[1] = 8'h3F;    m_key[2] = 8'h89;    m_key[3] = 8'hC3;    m_key[4] = 8'h63;    m_key[5] = 8'hBD;    m_key[6] = 8'h67;    m_key[7] = 8'h01;    m_key[8] = 8'hB7;    m_key[9] = 8'h05;    m_key[10] = 8'hFB;    m_key[11] = 8'hF3;    m_key[12] = 8'h73;    m_key[13] = 8'hA3;    m_key[14] = 8'h69;    m_key[15] = 8'h91;    m_key[16] = 8'h55;    m_key[17] = 8'h83;    m_key[18] = 8'h91;    m_key[19] = 8'h9F;    m_key[20] = 8'h43;    m_key[21] = 8'h05;    m_key[22] = 8'h17;    m_key[23] = 8'h69;
    m_iv[0] = 8'h97;    m_iv[1] = 8'hF7;    m_iv[2] = 8'h63;    m_iv[3] = 8'h4B;    m_iv[4] = 8'h1C;    m_iv[5] = 8'h66;    m_iv[6] = 8'hEE;    m_iv[7] = 8'hD2;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hE8; m_exp[0] = 8'hEB;    m_in[1] = 8'h36; m_exp[1] = 8'h5E;    m_in[2] = 8'hFE; m_exp[2] = 8'hF9;    m_in[3] = 8'h14; m_exp[3] = 8'h7E;
    m_in[4] = 8'h0B; m_exp[4] = 8'hA8;    m_in[5] = 8'h03; m_exp[5] = 8'hDF;    m_in[6] = 8'hCC; m_exp[6] = 8'h27;    m_in[7] = 8'h01; m_exp[7] = 8'h3C;
    m_in[8] = 8'hDB; m_exp[8] = 8'h3E;    m_in[9] = 8'h7A; m_exp[9] = 8'hA4;    m_in[10] = 8'h51; m_exp[10] = 8'h35;    m_in[11] = 8'hE3; m_exp[11] = 8'hDE;
    m_in[12] = 8'h62; m_exp[12] = 8'h19;    m_in[13] = 8'hD9; m_exp[13] = 8'hE1;    m_in[14] = 8'h94; m_exp[14] = 8'hD9;    m_in[15] = 8'h49; m_exp[15] = 8'hF8;
    m_in[16] = 8'hEB; m_exp[16] = 8'h78;    m_in[17] = 8'h32; m_exp[17] = 8'h96;    m_in[18] = 8'h66; m_exp[18] = 8'h65;    m_in[19] = 8'h28; m_exp[19] = 8'hF9;
    m_in[20] = 8'hE1; m_exp[20] = 8'h92;    m_in[21] = 8'hD3; m_exp[21] = 8'h73;    m_in[22] = 8'hC2; m_exp[22] = 8'hF5;    m_in[23] = 8'hA5; m_exp[23] = 8'h7E;

    run_msg("c1_ko0_m4_d1_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h10;
    m_key[0] = 8'h63;    m_key[1] = 8'h25;    m_key[2] = 8'h3F;    m_key[3] = 8'h53;    m_key[4] = 8'h03;    m_key[5] = 8'hE3;    m_key[6] = 8'hE7;    m_key[7] = 8'hC5;    m_key[8] = 8'hE1;    m_key[9] = 8'h55;    m_key[10] = 8'hAF;    m_key[11] = 8'h1D;    m_key[12] = 8'h25;    m_key[13] = 8'h2B;    m_key[14] = 8'h67;    m_key[15] = 8'hD9;    m_key[16] = 8'h8B;    m_key[17] = 8'hE7;    m_key[18] = 8'h3B;    m_key[19] = 8'hB1;    m_key[20] = 8'hAB;    m_key[21] = 8'h31;    m_key[22] = 8'h11;    m_key[23] = 8'h57;
    m_iv[0] = 8'h90;    m_iv[1] = 8'h93;    m_iv[2] = 8'h11;    m_iv[3] = 8'hED;    m_iv[4] = 8'h0E;    m_iv[5] = 8'h9F;    m_iv[6] = 8'h65;    m_iv[7] = 8'h4F;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h61; m_exp[0] = 8'h76;    m_in[1] = 8'h41; m_exp[1] = 8'hA4;    m_in[2] = 8'h21; m_exp[2] = 8'h8B;    m_in[3] = 8'h14; m_exp[3] = 8'h1C;
    m_in[4] = 8'h76; m_exp[4] = 8'hED;    m_in[5] = 8'hA6; m_exp[5] = 8'hAA;    m_in[6] = 8'hD7; m_exp[6] = 8'h91;    m_in[7] = 8'h4D; m_exp[7] = 8'hF0;
    m_in[8] = 8'hE7; m_exp[8] = 8'h2D;    m_in[9] = 8'h03; m_exp[9] = 8'hEA;    m_in[10] = 8'h09; m_exp[10] = 8'h25;    m_in[11] = 8'h89; m_exp[11] = 8'h52;
    m_in[12] = 8'h0F; m_exp[12] = 8'hE7;    m_in[13] = 8'h86; m_exp[13] = 8'h68;    m_in[14] = 8'hD7; m_exp[14] = 8'h18;    m_in[15] = 8'h21; m_exp[15] = 8'hD1;

    run_msg("c1_ko1_m0_d0_n16");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 8; m_flags = 5'h10;
    m_key[0] = 8'hEF;    m_key[1] = 8'hF3;    m_key[2] = 8'h09;    m_key[3] = 8'h45;    m_key[4] = 8'h0B;    m_key[5] = 8'hF5;    m_key[6] = 8'hE9;    m_key[7] = 8'hD3;    m_key[8] = 8'hC7;    m_key[9] = 8'hE3;    m_key[10] = 8'h19;    m_key[11] = 8'h47;    m_key[12] = 8'h47;    m_key[13] = 8'h0B;    m_key[14] = 8'h03;    m_key[15] = 8'hED;    m_key[16] = 8'h6F;    m_key[17] = 8'hB9;    m_key[18] = 8'hF9;    m_key[19] = 8'h5F;    m_key[20] = 8'h1F;    m_key[21] = 8'h11;    m_key[22] = 8'h55;    m_key[23] = 8'h3B;
    m_iv[0] = 8'h30;    m_iv[1] = 8'hAB;    m_iv[2] = 8'h1C;    m_iv[3] = 8'h2E;    m_iv[4] = 8'h17;    m_iv[5] = 8'h4E;    m_iv[6] = 8'h3F;    m_iv[7] = 8'h4B;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h07; m_exp[0] = 8'h56;    m_in[1] = 8'h7F; m_exp[1] = 8'hFD;    m_in[2] = 8'hA3; m_exp[2] = 8'h4D;    m_in[3] = 8'h21; m_exp[3] = 8'h99;
    m_in[4] = 8'hBE; m_exp[4] = 8'hDD;    m_in[5] = 8'h47; m_exp[5] = 8'h5E;    m_in[6] = 8'hAF; m_exp[6] = 8'h99;    m_in[7] = 8'hD1; m_exp[7] = 8'h67;

    run_msg("c1_ko1_m0_d0_n8");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'h63;    m_key[1] = 8'hC3;    m_key[2] = 8'h81;    m_key[3] = 8'h7D;    m_key[4] = 8'h73;    m_key[5] = 8'h91;    m_key[6] = 8'h4D;    m_key[7] = 8'h19;    m_key[8] = 8'hA1;    m_key[9] = 8'h8D;    m_key[10] = 8'h59;    m_key[11] = 8'hB9;    m_key[12] = 8'h55;    m_key[13] = 8'h6F;    m_key[14] = 8'h19;    m_key[15] = 8'h7B;    m_key[16] = 8'hF9;    m_key[17] = 8'h37;    m_key[18] = 8'h5D;    m_key[19] = 8'h93;    m_key[20] = 8'h45;    m_key[21] = 8'h99;    m_key[22] = 8'hE3;    m_key[23] = 8'hAF;
    m_iv[0] = 8'hA4;    m_iv[1] = 8'h40;    m_iv[2] = 8'h1D;    m_iv[3] = 8'hAB;    m_iv[4] = 8'h42;    m_iv[5] = 8'h85;    m_iv[6] = 8'h0D;    m_iv[7] = 8'hA8;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hA2; m_exp[0] = 8'h4C;    m_in[1] = 8'h3E; m_exp[1] = 8'hF9;    m_in[2] = 8'h3E; m_exp[2] = 8'h0D;    m_in[3] = 8'h0F; m_exp[3] = 8'hC2;
    m_in[4] = 8'h96; m_exp[4] = 8'h60;    m_in[5] = 8'hEF; m_exp[5] = 8'h3F;    m_in[6] = 8'hC9; m_exp[6] = 8'h2E;    m_in[7] = 8'h97; m_exp[7] = 8'h3F;
    m_in[8] = 8'h2C; m_exp[8] = 8'h10;    m_in[9] = 8'h59; m_exp[9] = 8'h39;    m_in[10] = 8'h6D; m_exp[10] = 8'h7B;    m_in[11] = 8'h9A; m_exp[11] = 8'h2B;
    m_in[12] = 8'hB2; m_exp[12] = 8'hCD;    m_in[13] = 8'h8F; m_exp[13] = 8'hA8;    m_in[14] = 8'hA3; m_exp[14] = 8'h50;    m_in[15] = 8'h85; m_exp[15] = 8'hD9;

    run_msg("c1_ko1_m0_d1_n16");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h0F;    m_key[1] = 8'h91;    m_key[2] = 8'hE5;    m_key[3] = 8'h9D;    m_key[4] = 8'hF9;    m_key[5] = 8'h19;    m_key[6] = 8'hB7;    m_key[7] = 8'h51;    m_key[8] = 8'h5B;    m_key[9] = 8'h6D;    m_key[10] = 8'h1F;    m_key[11] = 8'hFD;    m_key[12] = 8'hE7;    m_key[13] = 8'hB1;    m_key[14] = 8'h29;    m_key[15] = 8'hFD;    m_key[16] = 8'h69;    m_key[17] = 8'hA3;    m_key[18] = 8'h6F;    m_key[19] = 8'h9B;    m_key[20] = 8'h8D;    m_key[21] = 8'h03;    m_key[22] = 8'h55;    m_key[23] = 8'hBF;
    m_iv[0] = 8'h33;    m_iv[1] = 8'h09;    m_iv[2] = 8'hCD;    m_iv[3] = 8'hB1;    m_iv[4] = 8'h89;    m_iv[5] = 8'hC0;    m_iv[6] = 8'h8E;    m_iv[7] = 8'h1C;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hB6; m_exp[0] = 8'h91;    m_in[1] = 8'hE1; m_exp[1] = 8'hF3;    m_in[2] = 8'h89; m_exp[2] = 8'h6E;    m_in[3] = 8'h6C; m_exp[3] = 8'h64;
    m_in[4] = 8'hEB; m_exp[4] = 8'hB2;    m_in[5] = 8'hA9; m_exp[5] = 8'h72;    m_in[6] = 8'h11; m_exp[6] = 8'h20;    m_in[7] = 8'hB6; m_exp[7] = 8'hCC;
    m_in[8] = 8'h44; m_exp[8] = 8'h4E;    m_in[9] = 8'hBE; m_exp[9] = 8'hAA;    m_in[10] = 8'h9C; m_exp[10] = 8'h53;    m_in[11] = 8'hB8; m_exp[11] = 8'h92;
    m_in[12] = 8'hF8; m_exp[12] = 8'h58;    m_in[13] = 8'hC0; m_exp[13] = 8'h7A;    m_in[14] = 8'h12; m_exp[14] = 8'h1B;    m_in[15] = 8'h40; m_exp[15] = 8'hE0;
    m_in[16] = 8'h2D; m_exp[16] = 8'h3C;    m_in[17] = 8'hF9; m_exp[17] = 8'h51;    m_in[18] = 8'h18; m_exp[18] = 8'h0F;    m_in[19] = 8'h26; m_exp[19] = 8'h1E;
    m_in[20] = 8'h0F; m_exp[20] = 8'hFA;    m_in[21] = 8'hEB; m_exp[21] = 8'hBA;    m_in[22] = 8'h34; m_exp[22] = 8'h2A;    m_in[23] = 8'hDA; m_exp[23] = 8'h9D;
    m_in[24] = 8'h6D; m_exp[24] = 8'hC4;    m_in[25] = 8'hDA; m_exp[25] = 8'h12;    m_in[26] = 8'h0B; m_exp[26] = 8'hCE;    m_in[27] = 8'h0D; m_exp[27] = 8'h4E;
    m_in[28] = 8'hA3; m_exp[28] = 8'hC3;    m_in[29] = 8'h17; m_exp[29] = 8'h43;    m_in[30] = 8'hE9; m_exp[30] = 8'h5F;    m_in[31] = 8'hD0; m_exp[31] = 8'hA3;
    m_in[32] = 8'h83; m_exp[32] = 8'h0A;    m_in[33] = 8'h78; m_exp[33] = 8'h78;    m_in[34] = 8'h80; m_exp[34] = 8'h40;    m_in[35] = 8'h5E; m_exp[35] = 8'h48;
    m_in[36] = 8'h19; m_exp[36] = 8'h86;    m_in[37] = 8'hFC; m_exp[37] = 8'h3D;    m_in[38] = 8'h50; m_exp[38] = 8'hB2;    m_in[39] = 8'h0A; m_exp[39] = 8'hC7;
    m_in[40] = 8'h20; m_exp[40] = 8'h02;    m_in[41] = 8'h88; m_exp[41] = 8'h87;    m_in[42] = 8'h08; m_exp[42] = 8'h63;    m_in[43] = 8'h71; m_exp[43] = 8'h57;
    m_in[44] = 8'hAA; m_exp[44] = 8'hF6;    m_in[45] = 8'h20; m_exp[45] = 8'h96;    m_in[46] = 8'hE5; m_exp[46] = 8'hEE;    m_in[47] = 8'h65; m_exp[47] = 8'h3A;
    m_in[48] = 8'hC3; m_exp[48] = 8'h06;    m_in[49] = 8'hB5; m_exp[49] = 8'hA5;    m_in[50] = 8'hE6; m_exp[50] = 8'hD4;    m_in[51] = 8'hE1; m_exp[51] = 8'h32;
    m_in[52] = 8'h72; m_exp[52] = 8'hC0;    m_in[53] = 8'h06; m_exp[53] = 8'hFC;    m_in[54] = 8'hBC; m_exp[54] = 8'hEA;    m_in[55] = 8'h86; m_exp[55] = 8'h4B;
    m_in[56] = 8'h45; m_exp[56] = 8'h5C;    m_in[57] = 8'h17; m_exp[57] = 8'hDB;    m_in[58] = 8'h40; m_exp[58] = 8'hFC;    m_in[59] = 8'hCC; m_exp[59] = 8'h64;
    m_in[60] = 8'h53; m_exp[60] = 8'hF7;    m_in[61] = 8'h15; m_exp[61] = 8'hD6;    m_in[62] = 8'h4D; m_exp[62] = 8'h11;    m_in[63] = 8'h08; m_exp[63] = 8'hFF;
    m_in[64] = 8'hDC; m_exp[64] = 8'hD3;    m_in[65] = 8'h62; m_exp[65] = 8'h70;    m_in[66] = 8'h0E; m_exp[66] = 8'hD6;    m_in[67] = 8'hBB; m_exp[67] = 8'hDD;
    m_in[68] = 8'h42; m_exp[68] = 8'h6E;    m_in[69] = 8'h50; m_exp[69] = 8'hD8;    m_in[70] = 8'hBC; m_exp[70] = 8'h0B;    m_in[71] = 8'h21; m_exp[71] = 8'h06;

    run_msg("c1_ko1_m0_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 24; m_flags = 5'h10;
    m_key[0] = 8'h1D;    m_key[1] = 8'hFD;    m_key[2] = 8'hA1;    m_key[3] = 8'h0D;    m_key[4] = 8'hCF;    m_key[5] = 8'h93;    m_key[6] = 8'h45;    m_key[7] = 8'hCB;    m_key[8] = 8'hAD;    m_key[9] = 8'h83;    m_key[10] = 8'hC3;    m_key[11] = 8'hFB;    m_key[12] = 8'hDB;    m_key[13] = 8'h19;    m_key[14] = 8'hA1;    m_key[15] = 8'hBB;    m_key[16] = 8'h19;    m_key[17] = 8'h15;    m_key[18] = 8'h37;    m_key[19] = 8'h23;    m_key[20] = 8'h4D;    m_key[21] = 8'hC3;    m_key[22] = 8'h33;    m_key[23] = 8'hA7;
    m_iv[0] = 8'hD7;    m_iv[1] = 8'h65;    m_iv[2] = 8'h19;    m_iv[3] = 8'h4F;    m_iv[4] = 8'h6C;    m_iv[5] = 8'hC1;    m_iv[6] = 8'hAE;    m_iv[7] = 8'hAF;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h3E; m_exp[0] = 8'h9A;    m_in[1] = 8'h80; m_exp[1] = 8'h51;    m_in[2] = 8'h8E; m_exp[2] = 8'h44;    m_in[3] = 8'h34; m_exp[3] = 8'hD9;
    m_in[4] = 8'h54; m_exp[4] = 8'h4D;    m_in[5] = 8'hEC; m_exp[5] = 8'hD5;    m_in[6] = 8'h56; m_exp[6] = 8'h0B;    m_in[7] = 8'h82; m_exp[7] = 8'h4A;
    m_in[8] = 8'hC8; m_exp[8] = 8'hB7;    m_in[9] = 8'h64; m_exp[9] = 8'h66;    m_in[10] = 8'hF4; m_exp[10] = 8'hC9;    m_in[11] = 8'hE5; m_exp[11] = 8'h17;
    m_in[12] = 8'h95; m_exp[12] = 8'h77;    m_in[13] = 8'h7B; m_exp[13] = 8'hE1;    m_in[14] = 8'h1A; m_exp[14] = 8'hF7;    m_in[15] = 8'h21; m_exp[15] = 8'h0D;
    m_in[16] = 8'hA7; m_exp[16] = 8'h51;    m_in[17] = 8'hD0; m_exp[17] = 8'h50;    m_in[18] = 8'h72; m_exp[18] = 8'hB3;    m_in[19] = 8'h86; m_exp[19] = 8'h87;
    m_in[20] = 8'hFC; m_exp[20] = 8'hD7;    m_in[21] = 8'h8F; m_exp[21] = 8'hEF;    m_in[22] = 8'hB8; m_exp[22] = 8'hD5;    m_in[23] = 8'hD8; m_exp[23] = 8'h15;

    run_msg("c1_ko1_m1_d0_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 40; m_flags = 5'h10;
    m_key[0] = 8'h95;    m_key[1] = 8'hD5;    m_key[2] = 8'h3F;    m_key[3] = 8'hDF;    m_key[4] = 8'hD5;    m_key[5] = 8'hB5;    m_key[6] = 8'h8B;    m_key[7] = 8'hD1;    m_key[8] = 8'h85;    m_key[9] = 8'h23;    m_key[10] = 8'hE1;    m_key[11] = 8'h65;    m_key[12] = 8'hB3;    m_key[13] = 8'h87;    m_key[14] = 8'h7F;    m_key[15] = 8'h0F;    m_key[16] = 8'h07;    m_key[17] = 8'hBF;    m_key[18] = 8'hAB;    m_key[19] = 8'hEB;    m_key[20] = 8'h89;    m_key[21] = 8'h1F;    m_key[22] = 8'h53;    m_key[23] = 8'hCB;
    m_iv[0] = 8'hFA;    m_iv[1] = 8'hD3;    m_iv[2] = 8'h2C;    m_iv[3] = 8'hAF;    m_iv[4] = 8'hE5;    m_iv[5] = 8'h95;    m_iv[6] = 8'hE3;    m_iv[7] = 8'hCB;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hD4; m_exp[0] = 8'h80;    m_in[1] = 8'hFD; m_exp[1] = 8'h18;    m_in[2] = 8'h4A; m_exp[2] = 8'h77;    m_in[3] = 8'hBE; m_exp[3] = 8'h4D;
    m_in[4] = 8'h28; m_exp[4] = 8'h62;    m_in[5] = 8'h33; m_exp[5] = 8'h46;    m_in[6] = 8'h5E; m_exp[6] = 8'h6C;    m_in[7] = 8'h63; m_exp[7] = 8'hE5;
    m_in[8] = 8'h85; m_exp[8] = 8'h07;    m_in[9] = 8'h53; m_exp[9] = 8'h2E;    m_in[10] = 8'h18; m_exp[10] = 8'hA9;    m_in[11] = 8'h68; m_exp[11] = 8'hDA;
    m_in[12] = 8'h58; m_exp[12] = 8'hB2;    m_in[13] = 8'h20; m_exp[13] = 8'h6C;    m_in[14] = 8'h93; m_exp[14] = 8'hDB;    m_in[15] = 8'h10; m_exp[15] = 8'h33;
    m_in[16] = 8'h0B; m_exp[16] = 8'h26;    m_in[17] = 8'h4C; m_exp[17] = 8'h26;    m_in[18] = 8'hD0; m_exp[18] = 8'hAF;    m_in[19] = 8'hCC; m_exp[19] = 8'h47;
    m_in[20] = 8'hA6; m_exp[20] = 8'h24;    m_in[21] = 8'h88; m_exp[21] = 8'h82;    m_in[22] = 8'h50; m_exp[22] = 8'h84;    m_in[23] = 8'h6A; m_exp[23] = 8'h00;
    m_in[24] = 8'h4C; m_exp[24] = 8'h0F;    m_in[25] = 8'h51; m_exp[25] = 8'hCB;    m_in[26] = 8'h5A; m_exp[26] = 8'h51;    m_in[27] = 8'h45; m_exp[27] = 8'h3D;
    m_in[28] = 8'h53; m_exp[28] = 8'hD4;    m_in[29] = 8'hBF; m_exp[29] = 8'h3D;    m_in[30] = 8'hBF; m_exp[30] = 8'h91;    m_in[31] = 8'h85; m_exp[31] = 8'hA4;
    m_in[32] = 8'h80; m_exp[32] = 8'h1C;    m_in[33] = 8'h02; m_exp[33] = 8'hD7;    m_in[34] = 8'h86; m_exp[34] = 8'hCF;    m_in[35] = 8'h1F; m_exp[35] = 8'h86;
    m_in[36] = 8'h26; m_exp[36] = 8'hC5;    m_in[37] = 8'h51; m_exp[37] = 8'h4A;    m_in[38] = 8'hEA; m_exp[38] = 8'h31;    m_in[39] = 8'hBA; m_exp[39] = 8'h11;

    run_msg("c1_ko1_m1_d0_n40");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'h11;    m_key[1] = 8'h9F;    m_key[2] = 8'hE7;    m_key[3] = 8'h9F;    m_key[4] = 8'h93;    m_key[5] = 8'hB7;    m_key[6] = 8'h57;    m_key[7] = 8'h31;    m_key[8] = 8'hFB;    m_key[9] = 8'hBB;    m_key[10] = 8'hB7;    m_key[11] = 8'hB5;    m_key[12] = 8'h73;    m_key[13] = 8'hAB;    m_key[14] = 8'h11;    m_key[15] = 8'h07;    m_key[16] = 8'h7B;    m_key[17] = 8'hCD;    m_key[18] = 8'h7B;    m_key[19] = 8'h45;    m_key[20] = 8'h47;    m_key[21] = 8'h95;    m_key[22] = 8'hAB;    m_key[23] = 8'h91;
    m_iv[0] = 8'hE9;    m_iv[1] = 8'hB2;    m_iv[2] = 8'hD0;    m_iv[3] = 8'h6A;    m_iv[4] = 8'h74;    m_iv[5] = 8'h42;    m_iv[6] = 8'hA8;    m_iv[7] = 8'hCC;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h5D; m_exp[0] = 8'h63;    m_in[1] = 8'hED; m_exp[1] = 8'h58;    m_in[2] = 8'hBD; m_exp[2] = 8'h5B;    m_in[3] = 8'hF8; m_exp[3] = 8'h9B;
    m_in[4] = 8'h61; m_exp[4] = 8'h76;    m_in[5] = 8'hD0; m_exp[5] = 8'h82;    m_in[6] = 8'hE3; m_exp[6] = 8'hFD;    m_in[7] = 8'hEC; m_exp[7] = 8'hB5;
    m_in[8] = 8'h14; m_exp[8] = 8'h9E;    m_in[9] = 8'hEC; m_exp[9] = 8'hCB;    m_in[10] = 8'h94; m_exp[10] = 8'hF3;    m_in[11] = 8'hCD; m_exp[11] = 8'h07;
    m_in[12] = 8'h0E; m_exp[12] = 8'h2E;    m_in[13] = 8'h22; m_exp[13] = 8'h2E;    m_in[14] = 8'h0C; m_exp[14] = 8'h68;    m_in[15] = 8'h86; m_exp[15] = 8'h1D;
    m_in[16] = 8'h7D; m_exp[16] = 8'h28;    m_in[17] = 8'h93; m_exp[17] = 8'hD0;    m_in[18] = 8'hDA; m_exp[18] = 8'hE6;    m_in[19] = 8'hFE; m_exp[19] = 8'h03;
    m_in[20] = 8'h40; m_exp[20] = 8'hDE;    m_in[21] = 8'hC8; m_exp[21] = 8'h6B;    m_in[22] = 8'h3E; m_exp[22] = 8'h06;    m_in[23] = 8'hB3; m_exp[23] = 8'h0D;

    run_msg("c1_ko1_m1_d1_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 24; m_flags = 5'h00;
    m_key[0] = 8'hBF;    m_key[1] = 8'h25;    m_key[2] = 8'h65;    m_key[3] = 8'h25;    m_key[4] = 8'h93;    m_key[5] = 8'hE3;    m_key[6] = 8'h81;    m_key[7] = 8'h13;    m_key[8] = 8'h5D;    m_key[9] = 8'h91;    m_key[10] = 8'h5D;    m_key[11] = 8'h23;    m_key[12] = 8'h57;    m_key[13] = 8'hB1;    m_key[14] = 8'hB1;    m_key[15] = 8'h33;    m_key[16] = 8'hF1;    m_key[17] = 8'h3B;    m_key[18] = 8'h77;    m_key[19] = 8'h19;    m_key[20] = 8'hFD;    m_key[21] = 8'h99;    m_key[22] = 8'h3D;    m_key[23] = 8'hF5;
    m_iv[0] = 8'hA4;    m_iv[1] = 8'hBC;    m_iv[2] = 8'h79;    m_iv[3] = 8'h77;    m_iv[4] = 8'hCC;    m_iv[5] = 8'h02;    m_iv[6] = 8'h53;    m_iv[7] = 8'h64;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h5E; m_exp[0] = 8'hB2;    m_in[1] = 8'h67; m_exp[1] = 8'hF5;    m_in[2] = 8'h4E; m_exp[2] = 8'h18;    m_in[3] = 8'h76; m_exp[3] = 8'h2E;
    m_in[4] = 8'h99; m_exp[4] = 8'h83;    m_in[5] = 8'hFA; m_exp[5] = 8'h85;    m_in[6] = 8'h57; m_exp[6] = 8'h7D;    m_in[7] = 8'h88; m_exp[7] = 8'h9D;
    m_in[8] = 8'h81; m_exp[8] = 8'hF2;    m_in[9] = 8'h2A; m_exp[9] = 8'hD4;    m_in[10] = 8'h07; m_exp[10] = 8'hF7;    m_in[11] = 8'h25; m_exp[11] = 8'h48;
    m_in[12] = 8'h40; m_exp[12] = 8'h6F;    m_in[13] = 8'hAF; m_exp[13] = 8'h39;    m_in[14] = 8'h38; m_exp[14] = 8'hF8;    m_in[15] = 8'h90; m_exp[15] = 8'h3C;
    m_in[16] = 8'h22; m_exp[16] = 8'h68;    m_in[17] = 8'hE8; m_exp[17] = 8'h85;    m_in[18] = 8'h1C; m_exp[18] = 8'h3C;    m_in[19] = 8'h2F; m_exp[19] = 8'h26;
    m_in[20] = 8'hC4; m_exp[20] = 8'hED;    m_in[21] = 8'h69; m_exp[21] = 8'h24;    m_in[22] = 8'hF0; m_exp[22] = 8'hE3;    m_in[23] = 8'hBA; m_exp[23] = 8'hFC;

    run_msg("c1_ko1_m1_d1_n24");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 64; m_flags = 5'h10;
    m_key[0] = 8'h19;    m_key[1] = 8'h67;    m_key[2] = 8'hA3;    m_key[3] = 8'hBB;    m_key[4] = 8'hCF;    m_key[5] = 8'hCD;    m_key[6] = 8'h69;    m_key[7] = 8'h03;    m_key[8] = 8'h8B;    m_key[9] = 8'hB3;    m_key[10] = 8'h83;    m_key[11] = 8'h5B;    m_key[12] = 8'hFB;    m_key[13] = 8'h85;    m_key[14] = 8'h45;    m_key[15] = 8'h9D;    m_key[16] = 8'h45;    m_key[17] = 8'h07;    m_key[18] = 8'hD5;    m_key[19] = 8'h7F;    m_key[20] = 8'hAF;    m_key[21] = 8'h6B;    m_key[22] = 8'hC9;    m_key[23] = 8'h9B;
    m_iv[0] = 8'h1B;    m_iv[1] = 8'h60;    m_iv[2] = 8'h43;    m_iv[3] = 8'h36;    m_iv[4] = 8'h34;    m_iv[5] = 8'h4F;    m_iv[6] = 8'hEF;    m_iv[7] = 8'hE1;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h42; m_exp[0] = 8'h61;    m_in[1] = 8'h11; m_exp[1] = 8'h34;    m_in[2] = 8'hA1; m_exp[2] = 8'h20;    m_in[3] = 8'h92; m_exp[3] = 8'hA3;
    m_in[4] = 8'h86; m_exp[4] = 8'hD7;    m_in[5] = 8'hA4; m_exp[5] = 8'hE0;    m_in[6] = 8'h14; m_exp[6] = 8'hF2;    m_in[7] = 8'hDA; m_exp[7] = 8'hE5;
    m_in[8] = 8'h12; m_exp[8] = 8'h2D;    m_in[9] = 8'hCB; m_exp[9] = 8'h08;    m_in[10] = 8'hD9; m_exp[10] = 8'h66;    m_in[11] = 8'h37; m_exp[11] = 8'hEB;
    m_in[12] = 8'hA4; m_exp[12] = 8'h50;    m_in[13] = 8'hD6; m_exp[13] = 8'h16;    m_in[14] = 8'h2C; m_exp[14] = 8'h51;    m_in[15] = 8'h82; m_exp[15] = 8'h75;
    m_in[16] = 8'hDC; m_exp[16] = 8'hE9;    m_in[17] = 8'h6E; m_exp[17] = 8'hB8;    m_in[18] = 8'h05; m_exp[18] = 8'h4E;    m_in[19] = 8'h97; m_exp[19] = 8'hE9;
    m_in[20] = 8'h5E; m_exp[20] = 8'hEE;    m_in[21] = 8'hE6; m_exp[21] = 8'hE5;    m_in[22] = 8'hD8; m_exp[22] = 8'h14;    m_in[23] = 8'h7C; m_exp[23] = 8'hF9;
    m_in[24] = 8'hB5; m_exp[24] = 8'h9D;    m_in[25] = 8'hCE; m_exp[25] = 8'hB8;    m_in[26] = 8'h48; m_exp[26] = 8'h53;    m_in[27] = 8'h38; m_exp[27] = 8'h9C;
    m_in[28] = 8'hE4; m_exp[28] = 8'hD4;    m_in[29] = 8'h33; m_exp[29] = 8'h62;    m_in[30] = 8'h99; m_exp[30] = 8'hA8;    m_in[31] = 8'h7E; m_exp[31] = 8'h0F;
    m_in[32] = 8'hDD; m_exp[32] = 8'hBF;    m_in[33] = 8'hE6; m_exp[33] = 8'hDC;    m_in[34] = 8'hE4; m_exp[34] = 8'h23;    m_in[35] = 8'h3C; m_exp[35] = 8'h3C;
    m_in[36] = 8'h6C; m_exp[36] = 8'h79;    m_in[37] = 8'h73; m_exp[37] = 8'hFD;    m_in[38] = 8'hAC; m_exp[38] = 8'hFD;    m_in[39] = 8'h5D; m_exp[39] = 8'hDC;
    m_in[40] = 8'h8B; m_exp[40] = 8'h7C;    m_in[41] = 8'hE9; m_exp[41] = 8'h1A;    m_in[42] = 8'hF1; m_exp[42] = 8'h8F;    m_in[43] = 8'h30; m_exp[43] = 8'h8B;
    m_in[44] = 8'hCC; m_exp[44] = 8'hA8;    m_in[45] = 8'h7B; m_exp[45] = 8'hA3;    m_in[46] = 8'hB9; m_exp[46] = 8'hC9;    m_in[47] = 8'h12; m_exp[47] = 8'h5E;
    m_in[48] = 8'hD0; m_exp[48] = 8'hEB;    m_in[49] = 8'hD7; m_exp[49] = 8'hFC;    m_in[50] = 8'hFF; m_exp[50] = 8'h7F;    m_in[51] = 8'hF9; m_exp[51] = 8'h8C;
    m_in[52] = 8'h41; m_exp[52] = 8'h57;    m_in[53] = 8'h68; m_exp[53] = 8'h9D;    m_in[54] = 8'h33; m_exp[54] = 8'hD2;    m_in[55] = 8'h02; m_exp[55] = 8'h0D;
    m_in[56] = 8'hBF; m_exp[56] = 8'h1A;    m_in[57] = 8'h88; m_exp[57] = 8'hC7;    m_in[58] = 8'hC5; m_exp[58] = 8'hF2;    m_in[59] = 8'h61; m_exp[59] = 8'hDB;
    m_in[60] = 8'h83; m_exp[60] = 8'h5D;    m_in[61] = 8'hE0; m_exp[61] = 8'h0F;    m_in[62] = 8'h7C; m_exp[62] = 8'h91;    m_in[63] = 8'h13; m_exp[63] = 8'h4C;

    run_msg("c1_ko1_m4_d0_n64");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 8; m_flags = 5'h10;
    m_key[0] = 8'h9D;    m_key[1] = 8'hA7;    m_key[2] = 8'hFD;    m_key[3] = 8'hF3;    m_key[4] = 8'h67;    m_key[5] = 8'h5B;    m_key[6] = 8'hB5;    m_key[7] = 8'hB3;    m_key[8] = 8'h83;    m_key[9] = 8'h93;    m_key[10] = 8'hD7;    m_key[11] = 8'h79;    m_key[12] = 8'hE1;    m_key[13] = 8'hF9;    m_key[14] = 8'h6D;    m_key[15] = 8'h03;    m_key[16] = 8'h95;    m_key[17] = 8'h0B;    m_key[18] = 8'h3B;    m_key[19] = 8'hEB;    m_key[20] = 8'hCB;    m_key[21] = 8'hD5;    m_key[22] = 8'hDB;    m_key[23] = 8'h31;
    m_iv[0] = 8'h6C;    m_iv[1] = 8'hF3;    m_iv[2] = 8'hEE;    m_iv[3] = 8'hEA;    m_iv[4] = 8'h0A;    m_iv[5] = 8'h45;    m_iv[6] = 8'h3E;    m_iv[7] = 8'h8C;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h5A; m_exp[0] = 8'h3B;    m_in[1] = 8'hD9; m_exp[1] = 8'h70;    m_in[2] = 8'hFC; m_exp[2] = 8'h45;    m_in[3] = 8'h75; m_exp[3] = 8'hB6;
    m_in[4] = 8'h01; m_exp[4] = 8'h9A;    m_in[5] = 8'h30; m_exp[5] = 8'hB9;    m_in[6] = 8'hF5; m_exp[6] = 8'h7D;    m_in[7] = 8'h4C; m_exp[7] = 8'h78;

    run_msg("c1_ko1_m4_d0_n8");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 4; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h01;    m_key[1] = 8'h69;    m_key[2] = 8'hE9;    m_key[3] = 8'h69;    m_key[4] = 8'hA5;    m_key[5] = 8'h5F;    m_key[6] = 8'h41;    m_key[7] = 8'h9D;    m_key[8] = 8'h1F;    m_key[9] = 8'hBB;    m_key[10] = 8'h3F;    m_key[11] = 8'hF7;    m_key[12] = 8'h8B;    m_key[13] = 8'h71;    m_key[14] = 8'h11;    m_key[15] = 8'h3F;    m_key[16] = 8'h4D;    m_key[17] = 8'h7B;    m_key[18] = 8'hB5;    m_key[19] = 8'h6D;    m_key[20] = 8'hD3;    m_key[21] = 8'h65;    m_key[22] = 8'hBD;    m_key[23] = 8'hD7;
    m_iv[0] = 8'hE3;    m_iv[1] = 8'h1E;    m_iv[2] = 8'hF8;    m_iv[3] = 8'hFB;    m_iv[4] = 8'h7E;    m_iv[5] = 8'h72;    m_iv[6] = 8'h5A;    m_iv[7] = 8'h5E;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hBF; m_exp[0] = 8'h82;    m_in[1] = 8'h50; m_exp[1] = 8'h44;    m_in[2] = 8'hF8; m_exp[2] = 8'hDF;    m_in[3] = 8'hC6; m_exp[3] = 8'hE7;
    m_in[4] = 8'h8B; m_exp[4] = 8'h90;    m_in[5] = 8'hA5; m_exp[5] = 8'h0D;    m_in[6] = 8'h92; m_exp[6] = 8'hEF;    m_in[7] = 8'hFE; m_exp[7] = 8'hBF;
    m_in[8] = 8'h8D; m_exp[8] = 8'h24;    m_in[9] = 8'h48; m_exp[9] = 8'h06;    m_in[10] = 8'h86; m_exp[10] = 8'h17;    m_in[11] = 8'h69; m_exp[11] = 8'hC6;
    m_in[12] = 8'h8A; m_exp[12] = 8'h72;    m_in[13] = 8'hF0; m_exp[13] = 8'h37;    m_in[14] = 8'hD1; m_exp[14] = 8'h8D;    m_in[15] = 8'hED; m_exp[15] = 8'h98;
    m_in[16] = 8'hF4; m_exp[16] = 8'h95;    m_in[17] = 8'h84; m_exp[17] = 8'h0A;    m_in[18] = 8'h68; m_exp[18] = 8'h96;    m_in[19] = 8'h9A; m_exp[19] = 8'h18;
    m_in[20] = 8'hA1; m_exp[20] = 8'h47;    m_in[21] = 8'h94; m_exp[21] = 8'h0C;    m_in[22] = 8'h4E; m_exp[22] = 8'hCF;    m_in[23] = 8'h73; m_exp[23] = 8'h61;
    m_in[24] = 8'h4D; m_exp[24] = 8'hBC;    m_in[25] = 8'h21; m_exp[25] = 8'h5B;    m_in[26] = 8'h81; m_exp[26] = 8'hFD;    m_in[27] = 8'h71; m_exp[27] = 8'h16;
    m_in[28] = 8'h96; m_exp[28] = 8'h37;    m_in[29] = 8'h23; m_exp[29] = 8'hB5;    m_in[30] = 8'h8C; m_exp[30] = 8'h25;    m_in[31] = 8'hC5; m_exp[31] = 8'hAF;
    m_in[32] = 8'hFA; m_exp[32] = 8'h97;    m_in[33] = 8'hF9; m_exp[33] = 8'hE7;    m_in[34] = 8'h29; m_exp[34] = 8'hAB;    m_in[35] = 8'h40; m_exp[35] = 8'h23;
    m_in[36] = 8'hA2; m_exp[36] = 8'h64;    m_in[37] = 8'h02; m_exp[37] = 8'h8A;    m_in[38] = 8'hFE; m_exp[38] = 8'h8E;    m_in[39] = 8'h6C; m_exp[39] = 8'hE6;
    m_in[40] = 8'hBC; m_exp[40] = 8'h85;    m_in[41] = 8'hA9; m_exp[41] = 8'hAF;    m_in[42] = 8'h90; m_exp[42] = 8'h02;    m_in[43] = 8'h09; m_exp[43] = 8'h8E;
    m_in[44] = 8'h5E; m_exp[44] = 8'h27;    m_in[45] = 8'h6B; m_exp[45] = 8'h99;    m_in[46] = 8'h66; m_exp[46] = 8'hCA;    m_in[47] = 8'h48; m_exp[47] = 8'hC0;
    m_in[48] = 8'hEF; m_exp[48] = 8'h89;    m_in[49] = 8'hA8; m_exp[49] = 8'h28;    m_in[50] = 8'hE5; m_exp[50] = 8'hD8;    m_in[51] = 8'hC0; m_exp[51] = 8'h9B;
    m_in[52] = 8'hAB; m_exp[52] = 8'h4F;    m_in[53] = 8'h04; m_exp[53] = 8'hBD;    m_in[54] = 8'hE6; m_exp[54] = 8'hB4;    m_in[55] = 8'h17; m_exp[55] = 8'h5A;
    m_in[56] = 8'hEC; m_exp[56] = 8'hEC;    m_in[57] = 8'h17; m_exp[57] = 8'h92;    m_in[58] = 8'hD8; m_exp[58] = 8'h36;    m_in[59] = 8'h01; m_exp[59] = 8'h0B;
    m_in[60] = 8'h62; m_exp[60] = 8'hA0;    m_in[61] = 8'h44; m_exp[61] = 8'h3A;    m_in[62] = 8'h76; m_exp[62] = 8'h7D;    m_in[63] = 8'h45; m_exp[63] = 8'h37;
    m_in[64] = 8'hCB; m_exp[64] = 8'hB9;    m_in[65] = 8'hC8; m_exp[65] = 8'hC5;    m_in[66] = 8'h5F; m_exp[66] = 8'h50;    m_in[67] = 8'hA2; m_exp[67] = 8'hC0;
    m_in[68] = 8'hBF; m_exp[68] = 8'hC0;    m_in[69] = 8'hDA; m_exp[69] = 8'h34;    m_in[70] = 8'h7B; m_exp[70] = 8'h62;    m_in[71] = 8'hC4; m_exp[71] = 8'hFF;

    run_msg("c1_ko1_m4_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 1; m_mode = 4; m_dec = 1; m_keynew = 1; m_len = 72; m_flags = 5'h00;
    m_key[0] = 8'h63;    m_key[1] = 8'h73;    m_key[2] = 8'h09;    m_key[3] = 8'h9B;    m_key[4] = 8'h57;    m_key[5] = 8'h27;    m_key[6] = 8'h93;    m_key[7] = 8'h2D;    m_key[8] = 8'hCD;    m_key[9] = 8'hB5;    m_key[10] = 8'h25;    m_key[11] = 8'h5D;    m_key[12] = 8'h75;    m_key[13] = 8'hC7;    m_key[14] = 8'h23;    m_key[15] = 8'h4F;    m_key[16] = 8'h7B;    m_key[17] = 8'hD5;    m_key[18] = 8'h59;    m_key[19] = 8'h01;    m_key[20] = 8'h1D;    m_key[21] = 8'hD3;    m_key[22] = 8'h91;    m_key[23] = 8'h49;
    m_iv[0] = 8'h25;    m_iv[1] = 8'h0A;    m_iv[2] = 8'hBF;    m_iv[3] = 8'h6E;    m_iv[4] = 8'h6A;    m_iv[5] = 8'h4A;    m_iv[6] = 8'h2E;    m_iv[7] = 8'hAD;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h25; m_exp[0] = 8'h94;    m_in[1] = 8'h04; m_exp[1] = 8'hEE;    m_in[2] = 8'hFE; m_exp[2] = 8'hF1;    m_in[3] = 8'h2C; m_exp[3] = 8'hB2;
    m_in[4] = 8'hD0; m_exp[4] = 8'h0F;    m_in[5] = 8'h42; m_exp[5] = 8'h15;    m_in[6] = 8'h5E; m_exp[6] = 8'h5E;    m_in[7] = 8'hDB; m_exp[7] = 8'h03;
    m_in[8] = 8'h20; m_exp[8] = 8'h36;    m_in[9] = 8'h96; m_exp[9] = 8'h84;    m_in[10] = 8'hC9; m_exp[10] = 8'h2C;    m_in[11] = 8'h49; m_exp[11] = 8'h2A;
    m_in[12] = 8'hF3; m_exp[12] = 8'hB4;    m_in[13] = 8'hFF; m_exp[13] = 8'hF6;    m_in[14] = 8'h69; m_exp[14] = 8'hC5;    m_in[15] = 8'h42; m_exp[15] = 8'h49;
    m_in[16] = 8'hF0; m_exp[16] = 8'hD9;    m_in[17] = 8'h83; m_exp[17] = 8'hA5;    m_in[18] = 8'h49; m_exp[18] = 8'h30;    m_in[19] = 8'hBD; m_exp[19] = 8'hB0;
    m_in[20] = 8'h6B; m_exp[20] = 8'h28;    m_in[21] = 8'hB0; m_exp[21] = 8'hBA;    m_in[22] = 8'h46; m_exp[22] = 8'hBE;    m_in[23] = 8'h6E; m_exp[23] = 8'h55;
    m_in[24] = 8'h55; m_exp[24] = 8'hBF;    m_in[25] = 8'hC6; m_exp[25] = 8'hE0;    m_in[26] = 8'hE9; m_exp[26] = 8'h69;    m_in[27] = 8'h7C; m_exp[27] = 8'h12;
    m_in[28] = 8'h37; m_exp[28] = 8'hDC;    m_in[29] = 8'hB7; m_exp[29] = 8'h53;    m_in[30] = 8'hD4; m_exp[30] = 8'hF5;    m_in[31] = 8'h7D; m_exp[31] = 8'hB8;
    m_in[32] = 8'hF3; m_exp[32] = 8'hA6;    m_in[33] = 8'hF8; m_exp[33] = 8'h5F;    m_in[34] = 8'h66; m_exp[34] = 8'h97;    m_in[35] = 8'hB7; m_exp[35] = 8'hE0;
    m_in[36] = 8'h6C; m_exp[36] = 8'h4E;    m_in[37] = 8'h17; m_exp[37] = 8'h92;    m_in[38] = 8'h10; m_exp[38] = 8'hDE;    m_in[39] = 8'h21; m_exp[39] = 8'h4F;
    m_in[40] = 8'h34; m_exp[40] = 8'h65;    m_in[41] = 8'hF7; m_exp[41] = 8'h9A;    m_in[42] = 8'h26; m_exp[42] = 8'hA0;    m_in[43] = 8'h3A; m_exp[43] = 8'h51;
    m_in[44] = 8'hBA; m_exp[44] = 8'hD3;    m_in[45] = 8'h06; m_exp[45] = 8'h62;    m_in[46] = 8'h1A; m_exp[46] = 8'hF6;    m_in[47] = 8'h40; m_exp[47] = 8'h42;
    m_in[48] = 8'h27; m_exp[48] = 8'h3A;    m_in[49] = 8'h7A; m_exp[49] = 8'h94;    m_in[50] = 8'hC6; m_exp[50] = 8'hBD;    m_in[51] = 8'hF3; m_exp[51] = 8'hFE;
    m_in[52] = 8'h19; m_exp[52] = 8'h36;    m_in[53] = 8'h66; m_exp[53] = 8'h71;    m_in[54] = 8'hA6; m_exp[54] = 8'hA9;    m_in[55] = 8'hB9; m_exp[55] = 8'hF0;
    m_in[56] = 8'h2F; m_exp[56] = 8'hE7;    m_in[57] = 8'hD5; m_exp[57] = 8'h61;    m_in[58] = 8'h00; m_exp[58] = 8'hC8;    m_in[59] = 8'h16; m_exp[59] = 8'h60;
    m_in[60] = 8'h6D; m_exp[60] = 8'h06;    m_in[61] = 8'h9C; m_exp[61] = 8'h98;    m_in[62] = 8'hF4; m_exp[62] = 8'hA1;    m_in[63] = 8'hFE; m_exp[63] = 8'h63;
    m_in[64] = 8'h0D; m_exp[64] = 8'h42;    m_in[65] = 8'h8C; m_exp[65] = 8'h4E;    m_in[66] = 8'h37; m_exp[66] = 8'h25;    m_in[67] = 8'h88; m_exp[67] = 8'h3E;
    m_in[68] = 8'h6C; m_exp[68] = 8'h92;    m_in[69] = 8'h58; m_exp[69] = 8'h88;    m_in[70] = 8'h0C; m_exp[70] = 8'h72;    m_in[71] = 8'hF2; m_exp[71] = 8'hC7;

    run_msg("c1_ko1_m4_d1_n72");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 5; m_flags = 5'h00;
    m_key[0] = 8'hF9;    m_key[1] = 8'h37;    m_key[2] = 8'hA7;    m_key[3] = 8'hD7;    m_key[4] = 8'hA7;    m_key[5] = 8'hCF;    m_key[6] = 8'h97;    m_key[7] = 8'h41;    m_key[8] = 8'h1B;    m_key[9] = 8'h69;    m_key[10] = 8'h57;    m_key[11] = 8'hD5;    m_key[12] = 8'hED;    m_key[13] = 8'h11;    m_key[14] = 8'hE7;    m_key[15] = 8'hB9;    m_key[16] = 8'h8D;    m_key[17] = 8'h87;    m_key[18] = 8'h85;    m_key[19] = 8'h0F;    m_key[20] = 8'hBD;    m_key[21] = 8'h09;    m_key[22] = 8'h8F;    m_key[23] = 8'hD9;
    m_iv[0] = 8'h6B;    m_iv[1] = 8'h6C;    m_iv[2] = 8'hD2;    m_iv[3] = 8'h3A;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h10;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hD5; m_exp[0] = 8'h06;    m_in[1] = 8'hAB; m_exp[1] = 8'hF5;    m_in[2] = 8'hBD; m_exp[2] = 8'hCD;    m_in[3] = 8'h1E; m_exp[3] = 8'h1F;
    m_in[4] = 8'hFE; m_exp[4] = 8'h62;
    run_msg("ctr_part_c0_n5");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 13; m_flags = 5'h00;
    m_key[0] = 8'hAF;    m_key[1] = 8'h3F;    m_key[2] = 8'hF5;    m_key[3] = 8'h5D;    m_key[4] = 8'h43;    m_key[5] = 8'hED;    m_key[6] = 8'hF3;    m_key[7] = 8'hB9;    m_key[8] = 8'h2D;    m_key[9] = 8'hD5;    m_key[10] = 8'hAD;    m_key[11] = 8'h99;    m_key[12] = 8'h47;    m_key[13] = 8'h5D;    m_key[14] = 8'h61;    m_key[15] = 8'hB1;    m_key[16] = 8'hCF;    m_key[17] = 8'h1D;    m_key[18] = 8'h61;    m_key[19] = 8'h53;    m_key[20] = 8'h7B;    m_key[21] = 8'hCF;    m_key[22] = 8'h77;    m_key[23] = 8'h83;
    m_iv[0] = 8'hB4;    m_iv[1] = 8'h44;    m_iv[2] = 8'h09;    m_iv[3] = 8'h0F;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h10;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hDB; m_exp[0] = 8'h95;    m_in[1] = 8'h0C; m_exp[1] = 8'hAC;    m_in[2] = 8'hC9; m_exp[2] = 8'hC4;    m_in[3] = 8'h36; m_exp[3] = 8'hF8;
    m_in[4] = 8'hAD; m_exp[4] = 8'h93;    m_in[5] = 8'hA4; m_exp[5] = 8'h5D;    m_in[6] = 8'h16; m_exp[6] = 8'h2E;    m_in[7] = 8'hDD; m_exp[7] = 8'h79;
    m_in[8] = 8'h63; m_exp[8] = 8'h31;    m_in[9] = 8'h1F; m_exp[9] = 8'h3E;    m_in[10] = 8'hAB; m_exp[10] = 8'hFF;    m_in[11] = 8'h72; m_exp[11] = 8'h35;
    m_in[12] = 8'h4B; m_exp[12] = 8'h50;
    run_msg("ctr_part_c0_n13");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 20; m_flags = 5'h00;
    m_key[0] = 8'h83;    m_key[1] = 8'h01;    m_key[2] = 8'h63;    m_key[3] = 8'hED;    m_key[4] = 8'hAF;    m_key[5] = 8'h95;    m_key[6] = 8'hE3;    m_key[7] = 8'h87;    m_key[8] = 8'hE7;    m_key[9] = 8'hB3;    m_key[10] = 8'h37;    m_key[11] = 8'h35;    m_key[12] = 8'h7F;    m_key[13] = 8'h7B;    m_key[14] = 8'h65;    m_key[15] = 8'h83;    m_key[16] = 8'h1D;    m_key[17] = 8'hBD;    m_key[18] = 8'h77;    m_key[19] = 8'hAD;    m_key[20] = 8'h65;    m_key[21] = 8'hA1;    m_key[22] = 8'h11;    m_key[23] = 8'h77;
    m_iv[0] = 8'hDA;    m_iv[1] = 8'h97;    m_iv[2] = 8'hA9;    m_iv[3] = 8'h17;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h10;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h7A; m_exp[0] = 8'h97;    m_in[1] = 8'h1B; m_exp[1] = 8'h63;    m_in[2] = 8'h26; m_exp[2] = 8'h34;    m_in[3] = 8'h62; m_exp[3] = 8'h14;
    m_in[4] = 8'h9D; m_exp[4] = 8'hDB;    m_in[5] = 8'hE7; m_exp[5] = 8'h10;    m_in[6] = 8'hB3; m_exp[6] = 8'hF5;    m_in[7] = 8'h33; m_exp[7] = 8'hFF;
    m_in[8] = 8'h2A; m_exp[8] = 8'h0A;    m_in[9] = 8'h85; m_exp[9] = 8'h30;    m_in[10] = 8'h41; m_exp[10] = 8'h62;    m_in[11] = 8'h6A; m_exp[11] = 8'hD8;
    m_in[12] = 8'hBE; m_exp[12] = 8'hA5;    m_in[13] = 8'hE3; m_exp[13] = 8'hAE;    m_in[14] = 8'hEF; m_exp[14] = 8'h3E;    m_in[15] = 8'hFD; m_exp[15] = 8'hA0;
    m_in[16] = 8'h89; m_exp[16] = 8'h47;    m_in[17] = 8'h49; m_exp[17] = 8'hB6;    m_in[18] = 8'hDE; m_exp[18] = 8'hC1;    m_in[19] = 8'h7E; m_exp[19] = 8'h23;

    run_msg("ctr_part_c0_n20");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 5; m_flags = 5'h00;
    m_key[0] = 8'hE5;    m_key[1] = 8'h1F;    m_key[2] = 8'h0F;    m_key[3] = 8'hBB;    m_key[4] = 8'hA3;    m_key[5] = 8'h37;    m_key[6] = 8'hB1;    m_key[7] = 8'h97;    m_key[8] = 8'h8B;    m_key[9] = 8'h77;    m_key[10] = 8'hBB;    m_key[11] = 8'hB1;    m_key[12] = 8'hCF;    m_key[13] = 8'h69;    m_key[14] = 8'h6F;    m_key[15] = 8'h8F;    m_key[16] = 8'h37;    m_key[17] = 8'hF1;    m_key[18] = 8'hA9;    m_key[19] = 8'hED;    m_key[20] = 8'hE9;    m_key[21] = 8'hBD;    m_key[22] = 8'h01;    m_key[23] = 8'hA9;
    m_iv[0] = 8'hC2;    m_iv[1] = 8'h79;    m_iv[2] = 8'h3A;    m_iv[3] = 8'hB2;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h10;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h9F; m_exp[0] = 8'hCA;    m_in[1] = 8'h56; m_exp[1] = 8'h5C;    m_in[2] = 8'hDC; m_exp[2] = 8'hC2;    m_in[3] = 8'h7C; m_exp[3] = 8'hD4;
    m_in[4] = 8'h1A; m_exp[4] = 8'h00;
    run_msg("ctr_part_c1_n5");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 13; m_flags = 5'h00;
    m_key[0] = 8'hC1;    m_key[1] = 8'hFD;    m_key[2] = 8'h9F;    m_key[3] = 8'h01;    m_key[4] = 8'h03;    m_key[5] = 8'h31;    m_key[6] = 8'h1D;    m_key[7] = 8'hEB;    m_key[8] = 8'hBB;    m_key[9] = 8'hB3;    m_key[10] = 8'h41;    m_key[11] = 8'h93;    m_key[12] = 8'hFD;    m_key[13] = 8'h2D;    m_key[14] = 8'hF1;    m_key[15] = 8'hA3;    m_key[16] = 8'h59;    m_key[17] = 8'hCD;    m_key[18] = 8'h09;    m_key[19] = 8'h1B;    m_key[20] = 8'hA9;    m_key[21] = 8'h43;    m_key[22] = 8'hA9;    m_key[23] = 8'h23;
    m_iv[0] = 8'hE2;    m_iv[1] = 8'h99;    m_iv[2] = 8'hD7;    m_iv[3] = 8'h5E;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h10;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hF7; m_exp[0] = 8'h57;    m_in[1] = 8'hB5; m_exp[1] = 8'hD1;    m_in[2] = 8'h44; m_exp[2] = 8'hAC;    m_in[3] = 8'h0E; m_exp[3] = 8'hCC;
    m_in[4] = 8'h8A; m_exp[4] = 8'h67;    m_in[5] = 8'hA0; m_exp[5] = 8'h27;    m_in[6] = 8'h70; m_exp[6] = 8'h4C;    m_in[7] = 8'h4C; m_exp[7] = 8'h8D;
    m_in[8] = 8'hC2; m_exp[8] = 8'h74;    m_in[9] = 8'hE7; m_exp[9] = 8'hFE;    m_in[10] = 8'hD7; m_exp[10] = 8'h49;    m_in[11] = 8'h19; m_exp[11] = 8'h0E;
    m_in[12] = 8'h3A; m_exp[12] = 8'hCD;
    run_msg("ctr_part_c1_n13");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 20; m_flags = 5'h00;
    m_key[0] = 8'h47;    m_key[1] = 8'h49;    m_key[2] = 8'hDF;    m_key[3] = 8'hA5;    m_key[4] = 8'h83;    m_key[5] = 8'h0D;    m_key[6] = 8'h31;    m_key[7] = 8'h1B;    m_key[8] = 8'hB5;    m_key[9] = 8'hCD;    m_key[10] = 8'h8F;    m_key[11] = 8'h8F;    m_key[12] = 8'h45;    m_key[13] = 8'h35;    m_key[14] = 8'hD9;    m_key[15] = 8'h4F;    m_key[16] = 8'h69;    m_key[17] = 8'h61;    m_key[18] = 8'h71;    m_key[19] = 8'h63;    m_key[20] = 8'h3F;    m_key[21] = 8'h11;    m_key[22] = 8'hC1;    m_key[23] = 8'h21;
    m_iv[0] = 8'h21;    m_iv[1] = 8'h54;    m_iv[2] = 8'hE3;    m_iv[3] = 8'h54;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h10;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h41; m_exp[0] = 8'hCB;    m_in[1] = 8'h31; m_exp[1] = 8'hD0;    m_in[2] = 8'h68; m_exp[2] = 8'h99;    m_in[3] = 8'h8F; m_exp[3] = 8'h86;
    m_in[4] = 8'hA1; m_exp[4] = 8'hE3;    m_in[5] = 8'h99; m_exp[5] = 8'hEB;    m_in[6] = 8'hE7; m_exp[6] = 8'hEB;    m_in[7] = 8'hF5; m_exp[7] = 8'h0B;
    m_in[8] = 8'h0E; m_exp[8] = 8'h46;    m_in[9] = 8'h88; m_exp[9] = 8'h1E;    m_in[10] = 8'hD5; m_exp[10] = 8'h10;    m_in[11] = 8'h9B; m_exp[11] = 8'h2D;
    m_in[12] = 8'h82; m_exp[12] = 8'h08;    m_in[13] = 8'h26; m_exp[13] = 8'hDE;    m_in[14] = 8'hF2; m_exp[14] = 8'h08;    m_in[15] = 8'h69; m_exp[15] = 8'hAC;
    m_in[16] = 8'h45; m_exp[16] = 8'hEA;    m_in[17] = 8'h47; m_exp[17] = 8'hA1;    m_in[18] = 8'h7A; m_exp[18] = 8'h1F;    m_in[19] = 8'hB2; m_exp[19] = 8'hBE;

    run_msg("ctr_part_c1_n20");
  end
  begin
    m_kind = 0; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h01;
    m_key[0] = 8'hE0;    m_key[1] = 8'h1F;    m_key[2] = 8'hFE;    m_key[3] = 8'h01;    m_key[4] = 8'hF1;    m_key[5] = 8'h0E;    m_key[6] = 8'hFE;    m_key[7] = 8'h01;    m_key[8] = 8'h00;    m_key[9] = 8'h00;    m_key[10] = 8'h00;    m_key[11] = 8'h00;    m_key[12] = 8'h00;    m_key[13] = 8'h00;    m_key[14] = 8'h00;    m_key[15] = 8'h00;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h44; m_exp[0] = 8'h5C;    m_in[1] = 8'h7D; m_exp[1] = 8'hA6;    m_in[2] = 8'h36; m_exp[2] = 8'h9C;    m_in[3] = 8'h7F; m_exp[3] = 8'h7E;
    m_in[4] = 8'h5E; m_exp[4] = 8'h0F;    m_in[5] = 8'h99; m_exp[5] = 8'h7B;    m_in[6] = 8'h78; m_exp[6] = 8'h76;    m_in[7] = 8'h3D; m_exp[7] = 8'hAF;
    m_in[8] = 8'h56; m_exp[8] = 8'h78;    m_in[9] = 8'h2D; m_exp[9] = 8'h40;    m_in[10] = 8'h9B; m_exp[10] = 8'hAF;    m_in[11] = 8'hC2; m_exp[11] = 8'h19;
    m_in[12] = 8'h2E; m_exp[12] = 8'hAD;    m_in[13] = 8'hBD; m_exp[13] = 8'hC2;    m_in[14] = 8'hE1; m_exp[14] = 8'hF0;    m_in[15] = 8'h94; m_exp[15] = 8'h00;

    run_msg("weak_des_k1");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h02;
    m_key[0] = 8'h73;    m_key[1] = 8'h7D;    m_key[2] = 8'h2F;    m_key[3] = 8'hE5;    m_key[4] = 8'hB1;    m_key[5] = 8'hB5;    m_key[6] = 8'h37;    m_key[7] = 8'hF9;    m_key[8] = 8'h1F;    m_key[9] = 8'h01;    m_key[10] = 8'hFE;    m_key[11] = 8'hE0;    m_key[12] = 8'h0E;    m_key[13] = 8'h01;    m_key[14] = 8'hFE;    m_key[15] = 8'hF1;    m_key[16] = 8'h81;    m_key[17] = 8'h03;    m_key[18] = 8'hA3;    m_key[19] = 8'h41;    m_key[20] = 8'h0F;    m_key[21] = 8'hE3;    m_key[22] = 8'hB9;    m_key[23] = 8'h11;
    m_iv[0] = 8'h11;    m_iv[1] = 8'h22;    m_iv[2] = 8'h33;    m_iv[3] = 8'h44;    m_iv[4] = 8'h55;    m_iv[5] = 8'h66;    m_iv[6] = 8'h77;    m_iv[7] = 8'h88;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h44; m_exp[0] = 8'h20;    m_in[1] = 8'h7D; m_exp[1] = 8'h1F;    m_in[2] = 8'h36; m_exp[2] = 8'h69;    m_in[3] = 8'h7F; m_exp[3] = 8'h41;
    m_in[4] = 8'h5E; m_exp[4] = 8'h77;    m_in[5] = 8'h99; m_exp[5] = 8'h0B;    m_in[6] = 8'h78; m_exp[6] = 8'hBD;    m_in[7] = 8'h3D; m_exp[7] = 8'hD9;
    m_in[8] = 8'h56; m_exp[8] = 8'h1A;    m_in[9] = 8'h2D; m_exp[9] = 8'h78;    m_in[10] = 8'h9B; m_exp[10] = 8'h24;    m_in[11] = 8'hC2; m_exp[11] = 8'h9D;
    m_in[12] = 8'h2E; m_exp[12] = 8'h21;    m_in[13] = 8'hBD; m_exp[13] = 8'hCB;    m_in[14] = 8'hE1; m_exp[14] = 8'h12;    m_in[15] = 8'h94; m_exp[15] = 8'hD8;

    run_msg("weak_tdes_k2");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h08;
    m_key[0] = 8'h87;    m_key[1] = 8'h4B;    m_key[2] = 8'h91;    m_key[3] = 8'h33;    m_key[4] = 8'h53;    m_key[5] = 8'h75;    m_key[6] = 8'h2B;    m_key[7] = 8'hD3;    m_key[8] = 8'h87;    m_key[9] = 8'h4B;    m_key[10] = 8'h91;    m_key[11] = 8'h33;    m_key[12] = 8'h53;    m_key[13] = 8'h75;    m_key[14] = 8'h2B;    m_key[15] = 8'hD3;    m_key[16] = 8'h23;    m_key[17] = 8'h93;    m_key[18] = 8'hC7;    m_key[19] = 8'h1F;    m_key[20] = 8'hB1;    m_key[21] = 8'hAB;    m_key[22] = 8'hE1;    m_key[23] = 8'h7D;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h44; m_exp[0] = 8'hAE;    m_in[1] = 8'h7D; m_exp[1] = 8'hC5;    m_in[2] = 8'h36; m_exp[2] = 8'h9A;    m_in[3] = 8'h7F; m_exp[3] = 8'h6C;
    m_in[4] = 8'h5E; m_exp[4] = 8'h93;    m_in[5] = 8'h99; m_exp[5] = 8'h31;    m_in[6] = 8'h78; m_exp[6] = 8'h41;    m_in[7] = 8'h3D; m_exp[7] = 8'h84;
    m_in[8] = 8'h56; m_exp[8] = 8'hA8;    m_in[9] = 8'h2D; m_exp[9] = 8'h25;    m_in[10] = 8'h9B; m_exp[10] = 8'hB3;    m_in[11] = 8'hC2; m_exp[11] = 8'h39;
    m_in[12] = 8'h2E; m_exp[12] = 8'hE2;    m_in[13] = 8'hBD; m_exp[13] = 8'h18;    m_in[14] = 8'hE1; m_exp[14] = 8'hD5;    m_in[15] = 8'h94; m_exp[15] = 8'h3D;

    run_msg("kdeg_tdes_k1k2");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'hC3;    m_key[1] = 8'hEB;    m_key[2] = 8'hA5;    m_key[3] = 8'h81;    m_key[4] = 8'hA5;    m_key[5] = 8'h23;    m_key[6] = 8'hEF;    m_key[7] = 8'hB3;    m_key[8] = 8'hFD;    m_key[9] = 8'h27;    m_key[10] = 8'h77;    m_key[11] = 8'h0B;    m_key[12] = 8'hCF;    m_key[13] = 8'hDD;    m_key[14] = 8'h3B;    m_key[15] = 8'h81;    m_key[16] = 8'h37;    m_key[17] = 8'h93;    m_key[18] = 8'h05;    m_key[19] = 8'h53;    m_key[20] = 8'hE5;    m_key[21] = 8'h39;    m_key[22] = 8'hE7;    m_key[23] = 8'h6D;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h44; m_exp[0] = 8'h76;    m_in[1] = 8'h7D; m_exp[1] = 8'h3D;    m_in[2] = 8'h36; m_exp[2] = 8'hD2;    m_in[3] = 8'h7F; m_exp[3] = 8'h55;
    m_in[4] = 8'h5E; m_exp[4] = 8'h6F;    m_in[5] = 8'h99; m_exp[5] = 8'h8F;    m_in[6] = 8'h78; m_exp[6] = 8'hC9;    m_in[7] = 8'h3D; m_exp[7] = 8'h9F;
    m_in[8] = 8'h56; m_exp[8] = 8'hEC;    m_in[9] = 8'h2D; m_exp[9] = 8'h13;    m_in[10] = 8'h9B; m_exp[10] = 8'hA3;    m_in[11] = 8'hC2; m_exp[11] = 8'h23;
    m_in[12] = 8'h2E; m_exp[12] = 8'h1F;    m_in[13] = 8'hBD; m_exp[13] = 8'h9B;    m_in[14] = 8'hE1; m_exp[14] = 8'hC8;    m_in[15] = 8'h94; m_exp[15] = 8'h46;

    run_msg("clean_tdes_after_flags");
  end
  begin
    m_kind = 1; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 32; m_flags = 5'h00;
    m_key[0] = 8'h2B;    m_key[1] = 8'h7E;    m_key[2] = 8'h15;    m_key[3] = 8'h16;    m_key[4] = 8'h28;    m_key[5] = 8'hAE;    m_key[6] = 8'hD2;    m_key[7] = 8'hA6;    m_key[8] = 8'hAB;    m_key[9] = 8'hF7;    m_key[10] = 8'h15;    m_key[11] = 8'h88;    m_key[12] = 8'h09;    m_key[13] = 8'hCF;    m_key[14] = 8'h4F;    m_key[15] = 8'h3C;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;    m_key[24] = 8'h00;    m_key[25] = 8'h00;    m_key[26] = 8'h00;    m_key[27] = 8'h00;    m_key[28] = 8'h00;    m_key[29] = 8'h00;    m_key[30] = 8'h00;    m_key[31] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h01;    m_iv[2] = 8'h02;    m_iv[3] = 8'h03;    m_iv[4] = 8'h04;    m_iv[5] = 8'h05;    m_iv[6] = 8'h06;    m_iv[7] = 8'h07;    m_iv[8] = 8'h08;    m_iv[9] = 8'h09;    m_iv[10] = 8'h0A;    m_iv[11] = 8'h0B;    m_iv[12] = 8'h0C;    m_iv[13] = 8'h0D;    m_iv[14] = 8'h0E;    m_iv[15] = 8'h0F;
    m_in[0] = 8'h6B; m_exp[0] = 8'h3A;    m_in[1] = 8'hC1; m_exp[1] = 8'hD7;    m_in[2] = 8'hBE; m_exp[2] = 8'h7B;    m_in[3] = 8'hE2; m_exp[3] = 8'hB4;
    m_in[4] = 8'h2E; m_exp[4] = 8'h0D;    m_in[5] = 8'h40; m_exp[5] = 8'h7A;    m_in[6] = 8'h9F; m_exp[6] = 8'h36;    m_in[7] = 8'h96; m_exp[7] = 8'h60;
    m_in[8] = 8'hE9; m_exp[8] = 8'hA8;    m_in[9] = 8'h3D; m_exp[9] = 8'h9E;    m_in[10] = 8'h7E; m_exp[10] = 8'hCA;    m_in[11] = 8'h11; m_exp[11] = 8'hF3;
    m_in[12] = 8'h73; m_exp[12] = 8'h24;    m_in[13] = 8'h93; m_exp[13] = 8'h66;    m_in[14] = 8'h17; m_exp[14] = 8'hEF;    m_in[15] = 8'h2A; m_exp[15] = 8'h97;
    m_in[16] = 8'hAE; m_exp[16] = 8'hF5;    m_in[17] = 8'h2D; m_exp[17] = 8'hD3;    m_in[18] = 8'h8A; m_exp[18] = 8'hD5;    m_in[19] = 8'h57; m_exp[19] = 8'h85;
    m_in[20] = 8'h1E; m_exp[20] = 8'h03;    m_in[21] = 8'h03; m_exp[21] = 8'hB9;    m_in[22] = 8'hAC; m_exp[22] = 8'h69;    m_in[23] = 8'h9C; m_exp[23] = 8'h9D;
    m_in[24] = 8'h9E; m_exp[24] = 8'hE7;    m_in[25] = 8'hB7; m_exp[25] = 8'h85;    m_in[26] = 8'h6F; m_exp[26] = 8'h89;    m_in[27] = 8'hAC; m_exp[27] = 8'h5A;
    m_in[28] = 8'h45; m_exp[28] = 8'h96;    m_in[29] = 8'hAF; m_exp[29] = 8'hFD;    m_in[30] = 8'h8E; m_exp[30] = 8'hBA;    m_in[31] = 8'h51; m_exp[31] = 8'hAF;

    run_msg("aes128_m0_d0");
  end
  begin
    m_kind = 1; m_cipher = 0; m_ko = 0; m_mode = 0; m_dec = 1; m_keynew = 1; m_len = 32; m_flags = 5'h00;
    m_key[0] = 8'h2B;    m_key[1] = 8'h7E;    m_key[2] = 8'h15;    m_key[3] = 8'h16;    m_key[4] = 8'h28;    m_key[5] = 8'hAE;    m_key[6] = 8'hD2;    m_key[7] = 8'hA6;    m_key[8] = 8'hAB;    m_key[9] = 8'hF7;    m_key[10] = 8'h15;    m_key[11] = 8'h88;    m_key[12] = 8'h09;    m_key[13] = 8'hCF;    m_key[14] = 8'h4F;    m_key[15] = 8'h3C;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;    m_key[24] = 8'h00;    m_key[25] = 8'h00;    m_key[26] = 8'h00;    m_key[27] = 8'h00;    m_key[28] = 8'h00;    m_key[29] = 8'h00;    m_key[30] = 8'h00;    m_key[31] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h01;    m_iv[2] = 8'h02;    m_iv[3] = 8'h03;    m_iv[4] = 8'h04;    m_iv[5] = 8'h05;    m_iv[6] = 8'h06;    m_iv[7] = 8'h07;    m_iv[8] = 8'h08;    m_iv[9] = 8'h09;    m_iv[10] = 8'h0A;    m_iv[11] = 8'h0B;    m_iv[12] = 8'h0C;    m_iv[13] = 8'h0D;    m_iv[14] = 8'h0E;    m_iv[15] = 8'h0F;
    m_in[0] = 8'h6B; m_exp[0] = 8'h50;    m_in[1] = 8'hC1; m_exp[1] = 8'h05;    m_in[2] = 8'hBE; m_exp[2] = 8'h94;    m_in[3] = 8'hE2; m_exp[3] = 8'hE2;
    m_in[4] = 8'h2E; m_exp[4] = 8'h0D;    m_in[5] = 8'h40; m_exp[5] = 8'h6D;    m_in[6] = 8'h9F; m_exp[6] = 8'h6C;    m_in[7] = 8'h96; m_exp[7] = 8'h8C;
    m_in[8] = 8'hE9; m_exp[8] = 8'h71;    m_in[9] = 8'h3D; m_exp[9] = 8'h6B;    m_in[10] = 8'h7E; m_exp[10] = 8'h66;    m_in[11] = 8'h11; m_exp[11] = 8'h7C;
    m_in[12] = 8'h73; m_exp[12] = 8'h38;    m_in[13] = 8'h93; m_exp[13] = 8'hF0;    m_in[14] = 8'h17; m_exp[14] = 8'h85;    m_in[15] = 8'h2A; m_exp[15] = 8'hF1;
    m_in[16] = 8'hAE; m_exp[16] = 8'hFD;    m_in[17] = 8'h2D; m_exp[17] = 8'h2D;    m_in[18] = 8'h8A; m_exp[18] = 8'hC2;    m_in[19] = 8'h57; m_exp[19] = 8'h5A;
    m_in[20] = 8'h1E; m_exp[20] = 8'h51;    m_in[21] = 8'h03; m_exp[21] = 8'hCC;    m_in[22] = 8'hAC; m_exp[22] = 8'hF9;    m_in[23] = 8'h9C; m_exp[23] = 8'hF6;
    m_in[24] = 8'h9E; m_exp[24] = 8'h45;    m_in[25] = 8'hB7; m_exp[25] = 8'h83;    m_in[26] = 8'h6F; m_exp[26] = 8'hC1;    m_in[27] = 8'hAC; m_exp[27] = 8'hBA;
    m_in[28] = 8'h45; m_exp[28] = 8'hCE;    m_in[29] = 8'hAF; m_exp[29] = 8'h0A;    m_in[30] = 8'h8E; m_exp[30] = 8'hD1;    m_in[31] = 8'h51; m_exp[31] = 8'hD0;

    run_msg("aes128_m0_d1");
  end
  begin
    m_kind = 1; m_cipher = 0; m_ko = 0; m_mode = 1; m_dec = 0; m_keynew = 1; m_len = 32; m_flags = 5'h00;
    m_key[0] = 8'h2B;    m_key[1] = 8'h7E;    m_key[2] = 8'h15;    m_key[3] = 8'h16;    m_key[4] = 8'h28;    m_key[5] = 8'hAE;    m_key[6] = 8'hD2;    m_key[7] = 8'hA6;    m_key[8] = 8'hAB;    m_key[9] = 8'hF7;    m_key[10] = 8'h15;    m_key[11] = 8'h88;    m_key[12] = 8'h09;    m_key[13] = 8'hCF;    m_key[14] = 8'h4F;    m_key[15] = 8'h3C;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;    m_key[24] = 8'h00;    m_key[25] = 8'h00;    m_key[26] = 8'h00;    m_key[27] = 8'h00;    m_key[28] = 8'h00;    m_key[29] = 8'h00;    m_key[30] = 8'h00;    m_key[31] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h01;    m_iv[2] = 8'h02;    m_iv[3] = 8'h03;    m_iv[4] = 8'h04;    m_iv[5] = 8'h05;    m_iv[6] = 8'h06;    m_iv[7] = 8'h07;    m_iv[8] = 8'h08;    m_iv[9] = 8'h09;    m_iv[10] = 8'h0A;    m_iv[11] = 8'h0B;    m_iv[12] = 8'h0C;    m_iv[13] = 8'h0D;    m_iv[14] = 8'h0E;    m_iv[15] = 8'h0F;
    m_in[0] = 8'h6B; m_exp[0] = 8'h76;    m_in[1] = 8'hC1; m_exp[1] = 8'h49;    m_in[2] = 8'hBE; m_exp[2] = 8'hAB;    m_in[3] = 8'hE2; m_exp[3] = 8'hAC;
    m_in[4] = 8'h2E; m_exp[4] = 8'h81;    m_in[5] = 8'h40; m_exp[5] = 8'h19;    m_in[6] = 8'h9F; m_exp[6] = 8'hB2;    m_in[7] = 8'h96; m_exp[7] = 8'h46;
    m_in[8] = 8'hE9; m_exp[8] = 8'hCE;    m_in[9] = 8'h3D; m_exp[9] = 8'hE9;    m_in[10] = 8'h7E; m_exp[10] = 8'h8E;    m_in[11] = 8'h11; m_exp[11] = 8'h9B;
    m_in[12] = 8'h73; m_exp[12] = 8'h12;    m_in[13] = 8'h93; m_exp[13] = 8'hE9;    m_in[14] = 8'h17; m_exp[14] = 8'h19;    m_in[15] = 8'h2A; m_exp[15] = 8'h7D;
    m_in[16] = 8'hAE; m_exp[16] = 8'h50;    m_in[17] = 8'h2D; m_exp[17] = 8'h86;    m_in[18] = 8'h8A; m_exp[18] = 8'hCB;    m_in[19] = 8'h57; m_exp[19] = 8'h9B;
    m_in[20] = 8'h1E; m_exp[20] = 8'h50;    m_in[21] = 8'h03; m_exp[21] = 8'h72;    m_in[22] = 8'hAC; m_exp[22] = 8'h19;    m_in[23] = 8'h9C; m_exp[23] = 8'hEE;
    m_in[24] = 8'h9E; m_exp[24] = 8'h95;    m_in[25] = 8'hB7; m_exp[25] = 8'hDB;    m_in[26] = 8'h6F; m_exp[26] = 8'h11;    m_in[27] = 8'hAC; m_exp[27] = 8'h3A;
    m_in[28] = 8'h45; m_exp[28] = 8'h91;    m_in[29] = 8'hAF; m_exp[29] = 8'h76;    m_in[30] = 8'h8E; m_exp[30] = 8'h78;    m_in[31] = 8'h51; m_exp[31] = 8'hB2;

    run_msg("aes128_m1_d0");
  end
  begin
    m_kind = 1; m_cipher = 0; m_ko = 0; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 32; m_flags = 5'h00;
    m_key[0] = 8'h2B;    m_key[1] = 8'h7E;    m_key[2] = 8'h15;    m_key[3] = 8'h16;    m_key[4] = 8'h28;    m_key[5] = 8'hAE;    m_key[6] = 8'hD2;    m_key[7] = 8'hA6;    m_key[8] = 8'hAB;    m_key[9] = 8'hF7;    m_key[10] = 8'h15;    m_key[11] = 8'h88;    m_key[12] = 8'h09;    m_key[13] = 8'hCF;    m_key[14] = 8'h4F;    m_key[15] = 8'h3C;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;    m_key[24] = 8'h00;    m_key[25] = 8'h00;    m_key[26] = 8'h00;    m_key[27] = 8'h00;    m_key[28] = 8'h00;    m_key[29] = 8'h00;    m_key[30] = 8'h00;    m_key[31] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h01;    m_iv[2] = 8'h02;    m_iv[3] = 8'h03;    m_iv[4] = 8'h04;    m_iv[5] = 8'h05;    m_iv[6] = 8'h06;    m_iv[7] = 8'h07;    m_iv[8] = 8'h08;    m_iv[9] = 8'h09;    m_iv[10] = 8'h0A;    m_iv[11] = 8'h0B;    m_iv[12] = 8'h0C;    m_iv[13] = 8'h0D;    m_iv[14] = 8'h0E;    m_iv[15] = 8'h0F;
    m_in[0] = 8'h6B; m_exp[0] = 8'h50;    m_in[1] = 8'hC1; m_exp[1] = 8'h04;    m_in[2] = 8'hBE; m_exp[2] = 8'h96;    m_in[3] = 8'hE2; m_exp[3] = 8'hE1;
    m_in[4] = 8'h2E; m_exp[4] = 8'h09;    m_in[5] = 8'h40; m_exp[5] = 8'h68;    m_in[6] = 8'h9F; m_exp[6] = 8'h6A;    m_in[7] = 8'h96; m_exp[7] = 8'h8B;
    m_in[8] = 8'hE9; m_exp[8] = 8'h79;    m_in[9] = 8'h3D; m_exp[9] = 8'h62;    m_in[10] = 8'h7E; m_exp[10] = 8'h6C;    m_in[11] = 8'h11; m_exp[11] = 8'h77;
    m_in[12] = 8'h73; m_exp[12] = 8'h34;    m_in[13] = 8'h93; m_exp[13] = 8'hFD;    m_in[14] = 8'h17; m_exp[14] = 8'h8B;    m_in[15] = 8'h2A; m_exp[15] = 8'hFE;
    m_in[16] = 8'hAE; m_exp[16] = 8'h96;    m_in[17] = 8'h2D; m_exp[17] = 8'hEC;    m_in[18] = 8'h8A; m_exp[18] = 8'h7C;    m_in[19] = 8'h57; m_exp[19] = 8'hB8;
    m_in[20] = 8'h1E; m_exp[20] = 8'h7F;    m_in[21] = 8'h03; m_exp[21] = 8'h8C;    m_in[22] = 8'hAC; m_exp[22] = 8'h66;    m_in[23] = 8'h9C; m_exp[23] = 8'h60;
    m_in[24] = 8'h9E; m_exp[24] = 8'hAC;    m_in[25] = 8'hB7; m_exp[25] = 8'hBE;    m_in[26] = 8'h6F; m_exp[26] = 8'hBF;    m_in[27] = 8'hAC; m_exp[27] = 8'hAB;
    m_in[28] = 8'h45; m_exp[28] = 8'hBD;    m_in[29] = 8'hAF; m_exp[29] = 8'h99;    m_in[30] = 8'h8E; m_exp[30] = 8'hC6;    m_in[31] = 8'h51; m_exp[31] = 8'hFA;

    run_msg("aes128_m1_d1");
  end
  begin
    m_kind = 1; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 32; m_flags = 5'h00;
    m_key[0] = 8'h2B;    m_key[1] = 8'h7E;    m_key[2] = 8'h15;    m_key[3] = 8'h16;    m_key[4] = 8'h28;    m_key[5] = 8'hAE;    m_key[6] = 8'hD2;    m_key[7] = 8'hA6;    m_key[8] = 8'hAB;    m_key[9] = 8'hF7;    m_key[10] = 8'h15;    m_key[11] = 8'h88;    m_key[12] = 8'h09;    m_key[13] = 8'hCF;    m_key[14] = 8'h4F;    m_key[15] = 8'h3C;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;    m_key[24] = 8'h00;    m_key[25] = 8'h00;    m_key[26] = 8'h00;    m_key[27] = 8'h00;    m_key[28] = 8'h00;    m_key[29] = 8'h00;    m_key[30] = 8'h00;    m_key[31] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h01;    m_iv[2] = 8'h02;    m_iv[3] = 8'h03;    m_iv[4] = 8'h04;    m_iv[5] = 8'h05;    m_iv[6] = 8'h06;    m_iv[7] = 8'h07;    m_iv[8] = 8'h08;    m_iv[9] = 8'h09;    m_iv[10] = 8'h0A;    m_iv[11] = 8'h0B;    m_iv[12] = 8'h0C;    m_iv[13] = 8'h0D;    m_iv[14] = 8'h0E;    m_iv[15] = 8'h0F;
    m_in[0] = 8'h6B; m_exp[0] = 8'h3B;    m_in[1] = 8'hC1; m_exp[1] = 8'h3F;    m_in[2] = 8'hBE; m_exp[2] = 8'hD9;    m_in[3] = 8'hE2; m_exp[3] = 8'h2E;
    m_in[4] = 8'h2E; m_exp[4] = 8'hB7;    m_in[5] = 8'h40; m_exp[5] = 8'h2D;    m_in[6] = 8'h9F; m_exp[6] = 8'hAD;    m_in[7] = 8'h96; m_exp[7] = 8'h20;
    m_in[8] = 8'hE9; m_exp[8] = 8'h33;    m_in[9] = 8'h3D; m_exp[9] = 8'h34;    m_in[10] = 8'h7E; m_exp[10] = 8'h49;    m_in[11] = 8'h11; m_exp[11] = 8'hF8;
    m_in[12] = 8'h73; m_exp[12] = 8'hE8;    m_in[13] = 8'h93; m_exp[13] = 8'h3C;    m_in[14] = 8'h17; m_exp[14] = 8'hFB;    m_in[15] = 8'h2A; m_exp[15] = 8'h4A;
    m_in[16] = 8'hAE; m_exp[16] = 8'h01;    m_in[17] = 8'h2D; m_exp[17] = 8'h0C;    m_in[18] = 8'h8A; m_exp[18] = 8'h04;    m_in[19] = 8'h57; m_exp[19] = 8'h19;
    m_in[20] = 8'h1E; m_exp[20] = 8'h99;    m_in[21] = 8'h03; m_exp[21] = 8'hE0;    m_in[22] = 8'hAC; m_exp[22] = 8'h3F;    m_in[23] = 8'h9C; m_exp[23] = 8'h36;
    m_in[24] = 8'h9E; m_exp[24] = 8'h44;    m_in[25] = 8'hB7; m_exp[25] = 8'h86;    m_in[26] = 8'h6F; m_exp[26] = 8'h24;    m_in[27] = 8'hAC; m_exp[27] = 8'h48;
    m_in[28] = 8'h45; m_exp[28] = 8'h3E;    m_in[29] = 8'hAF; m_exp[29] = 8'h58;    m_in[30] = 8'h8E; m_exp[30] = 8'h2D;    m_in[31] = 8'h51; m_exp[31] = 8'h0E;

    run_msg("aes128_m4_d0");
  end
  begin
    m_kind = 1; m_cipher = 0; m_ko = 0; m_mode = 4; m_dec = 0; m_keynew = 1; m_len = 48; m_flags = 5'h00;
    m_key[0] = 8'h50;    m_key[1] = 8'h9F;    m_key[2] = 8'h7E;    m_key[3] = 8'h7A;    m_key[4] = 8'h54;    m_key[5] = 8'h1E;    m_key[6] = 8'h20;    m_key[7] = 8'hE3;    m_key[8] = 8'h23;    m_key[9] = 8'hB2;    m_key[10] = 8'h41;    m_key[11] = 8'h39;    m_key[12] = 8'h16;    m_key[13] = 8'hA2;    m_key[14] = 8'h89;    m_key[15] = 8'hD4;    m_key[16] = 8'h00;    m_key[17] = 8'h00;    m_key[18] = 8'h00;    m_key[19] = 8'h00;    m_key[20] = 8'h00;    m_key[21] = 8'h00;    m_key[22] = 8'h00;    m_key[23] = 8'h00;    m_key[24] = 8'h00;    m_key[25] = 8'h00;    m_key[26] = 8'h00;    m_key[27] = 8'h00;    m_key[28] = 8'h00;    m_key[29] = 8'h00;    m_key[30] = 8'h00;    m_key[31] = 8'h00;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h01;    m_iv[2] = 8'h02;    m_iv[3] = 8'h03;    m_iv[4] = 8'h04;    m_iv[5] = 8'h05;    m_iv[6] = 8'h06;    m_iv[7] = 8'h07;    m_iv[8] = 8'h08;    m_iv[9] = 8'h09;    m_iv[10] = 8'h0A;    m_iv[11] = 8'h0B;    m_iv[12] = 8'h0C;    m_iv[13] = 8'h0D;    m_iv[14] = 8'h0E;    m_iv[15] = 8'h0F;
    m_in[0] = 8'hB3; m_exp[0] = 8'h25;    m_in[1] = 8'h0C; m_exp[1] = 8'h61;    m_in[2] = 8'h90; m_exp[2] = 8'h29;    m_in[3] = 8'h2C; m_exp[3] = 8'h30;
    m_in[4] = 8'hAF; m_exp[4] = 8'hF2;    m_in[5] = 8'h1D; m_exp[5] = 8'h10;    m_in[6] = 8'h39; m_exp[6] = 8'hD6;    m_in[7] = 8'h90; m_exp[7] = 8'hA3;
    m_in[8] = 8'h33; m_exp[8] = 8'hF7;    m_in[9] = 8'h80; m_exp[9] = 8'h78;    m_in[10] = 8'h91; m_exp[10] = 8'h35;    m_in[11] = 8'hA8; m_exp[11] = 8'h7B;
    m_in[12] = 8'hE2; m_exp[12] = 8'hF5;    m_in[13] = 8'h4E; m_exp[13] = 8'hE1;    m_in[14] = 8'h6C; m_exp[14] = 8'hD0;    m_in[15] = 8'h53; m_exp[15] = 8'hD4;
    m_in[16] = 8'h01; m_exp[16] = 8'hF8;    m_in[17] = 8'hC6; m_exp[17] = 8'hAF;    m_in[18] = 8'h05; m_exp[18] = 8'h0A;    m_in[19] = 8'hD2; m_exp[19] = 8'h62;
    m_in[20] = 8'h4E; m_exp[20] = 8'hA7;    m_in[21] = 8'hD2; m_exp[21] = 8'h9F;    m_in[22] = 8'h9D; m_exp[22] = 8'h86;    m_in[23] = 8'h38; m_exp[23] = 8'h29;
    m_in[24] = 8'h15; m_exp[24] = 8'h66;    m_in[25] = 8'hBE; m_exp[25] = 8'hD6;    m_in[26] = 8'h39; m_exp[26] = 8'h12;    m_in[27] = 8'h47; m_exp[27] = 8'h24;
    m_in[28] = 8'hAE; m_exp[28] = 8'h75;    m_in[29] = 8'hA0; m_exp[29] = 8'h6E;    m_in[30] = 8'hFC; m_exp[30] = 8'h5E;    m_in[31] = 8'hDC; m_exp[31] = 8'hA3;
    m_in[32] = 8'h57; m_exp[32] = 8'hA8;    m_in[33] = 8'h44; m_exp[33] = 8'h31;    m_in[34] = 8'h99; m_exp[34] = 8'h5E;    m_in[35] = 8'hB8; m_exp[35] = 8'h0B;
    m_in[36] = 8'h84; m_exp[36] = 8'h05;    m_in[37] = 8'h61; m_exp[37] = 8'hF1;    m_in[38] = 8'h05; m_exp[38] = 8'hCF;    m_in[39] = 8'h1F; m_exp[39] = 8'hCB;
    m_in[40] = 8'h54; m_exp[40] = 8'hA8;    m_in[41] = 8'h58; m_exp[41] = 8'h1A;    m_in[42] = 8'h23; m_exp[42] = 8'hA0;    m_in[43] = 8'h1D; m_exp[43] = 8'h8D;
    m_in[44] = 8'h40; m_exp[44] = 8'h71;    m_in[45] = 8'hE6; m_exp[45] = 8'h45;    m_in[46] = 8'hC5; m_exp[46] = 8'hC8;    m_in[47] = 8'h24; m_exp[47] = 8'hB5;

    run_msg("aes128_rand_ctr");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 1; m_dec = 1; m_keynew = 1; m_len = 40; m_flags = 5'h00;
    m_key[0] = 8'h93;    m_key[1] = 8'hF3;    m_key[2] = 8'h33;    m_key[3] = 8'hA5;    m_key[4] = 8'hAF;    m_key[5] = 8'h63;    m_key[6] = 8'h4B;    m_key[7] = 8'hCD;    m_key[8] = 8'h59;    m_key[9] = 8'hD5;    m_key[10] = 8'h1B;    m_key[11] = 8'h05;    m_key[12] = 8'h0B;    m_key[13] = 8'h81;    m_key[14] = 8'h7B;    m_key[15] = 8'h91;    m_key[16] = 8'h17;    m_key[17] = 8'h81;    m_key[18] = 8'h85;    m_key[19] = 8'hB9;    m_key[20] = 8'h13;    m_key[21] = 8'hCF;    m_key[22] = 8'hDB;    m_key[23] = 8'h3B;
    m_iv[0] = 8'hED;    m_iv[1] = 8'h5F;    m_iv[2] = 8'h40;    m_iv[3] = 8'hD0;    m_iv[4] = 8'h9B;    m_iv[5] = 8'h2D;    m_iv[6] = 8'h53;    m_iv[7] = 8'h7D;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hB9; m_exp[0] = 8'hA3;    m_in[1] = 8'hFF; m_exp[1] = 8'hBC;    m_in[2] = 8'h1A; m_exp[2] = 8'hA8;    m_in[3] = 8'h4C; m_exp[3] = 8'hE4;
    m_in[4] = 8'h51; m_exp[4] = 8'hC5;    m_in[5] = 8'h3F; m_exp[5] = 8'h87;    m_in[6] = 8'h44; m_exp[6] = 8'h91;    m_in[7] = 8'h87; m_exp[7] = 8'h25;
    m_in[8] = 8'h0C; m_exp[8] = 8'hA0;    m_in[9] = 8'h5C; m_exp[9] = 8'hC8;    m_in[10] = 8'h07; m_exp[10] = 8'h8E;    m_in[11] = 8'h14; m_exp[11] = 8'h3C;
    m_in[12] = 8'h23; m_exp[12] = 8'h46;    m_in[13] = 8'hEC; m_exp[13] = 8'h9C;    m_in[14] = 8'h66; m_exp[14] = 8'h1F;    m_in[15] = 8'h5F; m_exp[15] = 8'h4C;
    m_in[16] = 8'hEF; m_exp[16] = 8'h00;    m_in[17] = 8'hB8; m_exp[17] = 8'h50;    m_in[18] = 8'hA3; m_exp[18] = 8'h84;    m_in[19] = 8'hB0; m_exp[19] = 8'hCE;
    m_in[20] = 8'h3D; m_exp[20] = 8'h52;    m_in[21] = 8'h18; m_exp[21] = 8'h1E;    m_in[22] = 8'hAD; m_exp[22] = 8'h0E;    m_in[23] = 8'h54; m_exp[23] = 8'hCE;
    m_in[24] = 8'h46; m_exp[24] = 8'h4A;    m_in[25] = 8'h02; m_exp[25] = 8'h67;    m_in[26] = 8'h83; m_exp[26] = 8'h28;    m_in[27] = 8'hE3; m_exp[27] = 8'h2B;
    m_in[28] = 8'h52; m_exp[28] = 8'hDF;    m_in[29] = 8'hF5; m_exp[29] = 8'hA8;    m_in[30] = 8'hF2; m_exp[30] = 8'h72;    m_in[31] = 8'h1C; m_exp[31] = 8'hAD;
    m_in[32] = 8'h5A; m_exp[32] = 8'hF5;    m_in[33] = 8'hEC; m_exp[33] = 8'hA3;    m_in[34] = 8'hCD; m_exp[34] = 8'h4A;    m_in[35] = 8'hCA; m_exp[35] = 8'h2B;
    m_in[36] = 8'hA4; m_exp[36] = 8'h63;    m_in[37] = 8'hB9; m_exp[37] = 8'hBF;    m_in[38] = 8'hD7; m_exp[38] = 8'h56;    m_in[39] = 8'h20; m_exp[39] = 8'h1D;

    run_msg("des_after_aes");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'h45;    m_key[1] = 8'h65;    m_key[2] = 8'h7D;    m_key[3] = 8'hB5;    m_key[4] = 8'hDF;    m_key[5] = 8'hD1;    m_key[6] = 8'h8D;    m_key[7] = 8'hE5;    m_key[8] = 8'h17;    m_key[9] = 8'h51;    m_key[10] = 8'h8F;    m_key[11] = 8'h8D;    m_key[12] = 8'h67;    m_key[13] = 8'hB9;    m_key[14] = 8'hC3;    m_key[15] = 8'hF9;    m_key[16] = 8'h93;    m_key[17] = 8'h9F;    m_key[18] = 8'hF1;    m_key[19] = 8'h23;    m_key[20] = 8'hAD;    m_key[21] = 8'hD3;    m_key[22] = 8'h1F;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h9E; m_exp[0] = 8'h4E;    m_in[1] = 8'hB9; m_exp[1] = 8'hDE;    m_in[2] = 8'h87; m_exp[2] = 8'hDD;    m_in[3] = 8'h79; m_exp[3] = 8'h3B;
    m_in[4] = 8'h90; m_exp[4] = 8'h12;    m_in[5] = 8'h6B; m_exp[5] = 8'h33;    m_in[6] = 8'h89; m_exp[6] = 8'h1D;    m_in[7] = 8'hEF; m_exp[7] = 8'h95;
    m_in[8] = 8'h64; m_exp[8] = 8'h47;    m_in[9] = 8'h4D; m_exp[9] = 8'h92;    m_in[10] = 8'hE5; m_exp[10] = 8'h69;    m_in[11] = 8'h38; m_exp[11] = 8'h7D;
    m_in[12] = 8'hA1; m_exp[12] = 8'h57;    m_in[13] = 8'h4D; m_exp[13] = 8'h22;    m_in[14] = 8'h8C; m_exp[14] = 8'hD3;    m_in[15] = 8'h22; m_exp[15] = 8'h0E;

    run_msg("lim_count_start");
  end
  dep_cnt(21'h0FFFFD);
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 0; m_len = 40; m_flags = 5'h10;
    m_key[0] = 8'h45;    m_key[1] = 8'h65;    m_key[2] = 8'h7D;    m_key[3] = 8'hB5;    m_key[4] = 8'hDF;    m_key[5] = 8'hD1;    m_key[6] = 8'h8D;    m_key[7] = 8'hE5;    m_key[8] = 8'h17;    m_key[9] = 8'h51;    m_key[10] = 8'h8F;    m_key[11] = 8'h8D;    m_key[12] = 8'h67;    m_key[13] = 8'hB9;    m_key[14] = 8'hC3;    m_key[15] = 8'hF9;    m_key[16] = 8'h93;    m_key[17] = 8'h9F;    m_key[18] = 8'hF1;    m_key[19] = 8'h23;    m_key[20] = 8'hAD;    m_key[21] = 8'hD3;    m_key[22] = 8'h1F;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h0D; m_exp[0] = 8'h6F;    m_in[1] = 8'h99; m_exp[1] = 8'hFC;    m_in[2] = 8'h82; m_exp[2] = 8'h10;    m_in[3] = 8'h1C; m_exp[3] = 8'h84;
    m_in[4] = 8'h2C; m_exp[4] = 8'hC8;    m_in[5] = 8'h3D; m_exp[5] = 8'hF0;    m_in[6] = 8'h37; m_exp[6] = 8'h82;    m_in[7] = 8'hE5; m_exp[7] = 8'h89;
    m_in[8] = 8'h6F; m_exp[8] = 8'hE9;    m_in[9] = 8'h46; m_exp[9] = 8'hF0;    m_in[10] = 8'h8B; m_exp[10] = 8'hCE;    m_in[11] = 8'h05; m_exp[11] = 8'hF1;
    m_in[12] = 8'h40; m_exp[12] = 8'h01;    m_in[13] = 8'h89; m_exp[13] = 8'hFD;    m_in[14] = 8'h45; m_exp[14] = 8'hB0;    m_in[15] = 8'hF1; m_exp[15] = 8'h90;
    m_in[16] = 8'h87; m_exp[16] = 8'h55;    m_in[17] = 8'h43; m_exp[17] = 8'hA9;    m_in[18] = 8'h79; m_exp[18] = 8'h4E;    m_in[19] = 8'h20; m_exp[19] = 8'h64;
    m_in[20] = 8'h67; m_exp[20] = 8'h7D;    m_in[21] = 8'hB5; m_exp[21] = 8'h0E;    m_in[22] = 8'h1A; m_exp[22] = 8'hEE;    m_in[23] = 8'hBE; m_exp[23] = 8'h5F;
    m_in[24] = 8'h5F; m_exp[24] = 8'hBA;    m_in[25] = 8'h11; m_exp[25] = 8'h23;    m_in[26] = 8'hA7; m_exp[26] = 8'h4B;    m_in[27] = 8'hFA; m_exp[27] = 8'h63;
    m_in[28] = 8'h8B; m_exp[28] = 8'hCA;    m_in[29] = 8'h5C; m_exp[29] = 8'h83;    m_in[30] = 8'h8B; m_exp[30] = 8'hA2;    m_in[31] = 8'h8E; m_exp[31] = 8'h39;
    m_in[32] = 8'hD8; m_exp[32] = 8'hE6;    m_in[33] = 8'hCD; m_exp[33] = 8'h7A;    m_in[34] = 8'hB9; m_exp[34] = 8'h49;    m_in[35] = 8'h81; m_exp[35] = 8'h87;
    m_in[36] = 8'hAF; m_exp[36] = 8'h26;    m_in[37] = 8'h94; m_exp[37] = 8'h35;    m_in[38] = 8'h07; m_exp[38] = 8'h72;    m_in[39] = 8'h9E; m_exp[39] = 8'h9C;

    run_msg("lim_reached_in_msg");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 0; m_len = 8; m_flags = 5'h10;
    m_key[0] = 8'h45;    m_key[1] = 8'h65;    m_key[2] = 8'h7D;    m_key[3] = 8'hB5;    m_key[4] = 8'hDF;    m_key[5] = 8'hD1;    m_key[6] = 8'h8D;    m_key[7] = 8'hE5;    m_key[8] = 8'h17;    m_key[9] = 8'h51;    m_key[10] = 8'h8F;    m_key[11] = 8'h8D;    m_key[12] = 8'h67;    m_key[13] = 8'hB9;    m_key[14] = 8'hC3;    m_key[15] = 8'hF9;    m_key[16] = 8'h93;    m_key[17] = 8'h9F;    m_key[18] = 8'hF1;    m_key[19] = 8'h23;    m_key[20] = 8'hAD;    m_key[21] = 8'hD3;    m_key[22] = 8'h1F;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h4E; m_exp[0] = 8'hA9;    m_in[1] = 8'h72; m_exp[1] = 8'h72;    m_in[2] = 8'hAE; m_exp[2] = 8'h9F;    m_in[3] = 8'h21; m_exp[3] = 8'h65;
    m_in[4] = 8'h27; m_exp[4] = 8'hE6;    m_in[5] = 8'h13; m_exp[5] = 8'h87;    m_in[6] = 8'hE9; m_exp[6] = 8'h62;    m_in[7] = 8'h94; m_exp[7] = 8'h67;

    run_msg("lim_saturated");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 1; m_len = 8; m_flags = 5'h00;
    m_key[0] = 8'h45;    m_key[1] = 8'h65;    m_key[2] = 8'h7D;    m_key[3] = 8'hB5;    m_key[4] = 8'hDF;    m_key[5] = 8'hD1;    m_key[6] = 8'h8D;    m_key[7] = 8'hE5;    m_key[8] = 8'h17;    m_key[9] = 8'h51;    m_key[10] = 8'h8F;    m_key[11] = 8'h8D;    m_key[12] = 8'h67;    m_key[13] = 8'hB9;    m_key[14] = 8'hC3;    m_key[15] = 8'hF9;    m_key[16] = 8'h93;    m_key[17] = 8'h9F;    m_key[18] = 8'hF1;    m_key[19] = 8'h23;    m_key[20] = 8'hAD;    m_key[21] = 8'hD3;    m_key[22] = 8'h1F;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h24; m_exp[0] = 8'h6B;    m_in[1] = 8'hAD; m_exp[1] = 8'h0D;    m_in[2] = 8'hE1; m_exp[2] = 8'h4A;    m_in[3] = 8'hD3; m_exp[3] = 8'hEB;
    m_in[4] = 8'h37; m_exp[4] = 8'hE3;    m_in[5] = 8'h7B; m_exp[5] = 8'h29;    m_in[6] = 8'hD7; m_exp[6] = 8'h65;    m_in[7] = 8'hCD; m_exp[7] = 8'hF8;

    run_msg("lim_cleared_by_key_new");
  end
  dep_cnt(21'h0FFFFF);
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 1; m_keynew = 0; m_len = 16; m_flags = 5'h00;
    m_key[0] = 8'h45;    m_key[1] = 8'h65;    m_key[2] = 8'h7D;    m_key[3] = 8'hB5;    m_key[4] = 8'hDF;    m_key[5] = 8'hD1;    m_key[6] = 8'h8D;    m_key[7] = 8'hE5;    m_key[8] = 8'h17;    m_key[9] = 8'h51;    m_key[10] = 8'h8F;    m_key[11] = 8'h8D;    m_key[12] = 8'h67;    m_key[13] = 8'hB9;    m_key[14] = 8'hC3;    m_key[15] = 8'hF9;    m_key[16] = 8'h93;    m_key[17] = 8'h9F;    m_key[18] = 8'hF1;    m_key[19] = 8'h23;    m_key[20] = 8'hAD;    m_key[21] = 8'hD3;    m_key[22] = 8'h1F;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'hD9; m_exp[0] = 8'hD5;    m_in[1] = 8'hC4; m_exp[1] = 8'h9D;    m_in[2] = 8'h55; m_exp[2] = 8'h64;    m_in[3] = 8'h5D; m_exp[3] = 8'h11;
    m_in[4] = 8'hE3; m_exp[4] = 8'hDE;    m_in[5] = 8'h4A; m_exp[5] = 8'h3F;    m_in[6] = 8'h28; m_exp[6] = 8'h6F;    m_in[7] = 8'h27; m_exp[7] = 8'h9F;
    m_in[8] = 8'hD9; m_exp[8] = 8'hAD;    m_in[9] = 8'hCB; m_exp[9] = 8'h17;    m_in[10] = 8'h61; m_exp[10] = 8'h01;    m_in[11] = 8'hD5; m_exp[11] = 8'hAA;
    m_in[12] = 8'h70; m_exp[12] = 8'h76;    m_in[13] = 8'h67; m_exp[13] = 8'hF3;    m_in[14] = 8'h1E; m_exp[14] = 8'h80;    m_in[15] = 8'hFA; m_exp[15] = 8'hE3;

    run_msg("lim_decrypt_not_counted");
  end
  begin
    m_kind = 0; m_cipher = 1; m_ko = 0; m_mode = 0; m_dec = 0; m_keynew = 0; m_len = 8; m_flags = 5'h10;
    m_key[0] = 8'h45;    m_key[1] = 8'h65;    m_key[2] = 8'h7D;    m_key[3] = 8'hB5;    m_key[4] = 8'hDF;    m_key[5] = 8'hD1;    m_key[6] = 8'h8D;    m_key[7] = 8'hE5;    m_key[8] = 8'h17;    m_key[9] = 8'h51;    m_key[10] = 8'h8F;    m_key[11] = 8'h8D;    m_key[12] = 8'h67;    m_key[13] = 8'hB9;    m_key[14] = 8'hC3;    m_key[15] = 8'hF9;    m_key[16] = 8'h93;    m_key[17] = 8'h9F;    m_key[18] = 8'hF1;    m_key[19] = 8'h23;    m_key[20] = 8'hAD;    m_key[21] = 8'hD3;    m_key[22] = 8'h1F;    m_key[23] = 8'hCD;
    m_iv[0] = 8'h00;    m_iv[1] = 8'h00;    m_iv[2] = 8'h00;    m_iv[3] = 8'h00;    m_iv[4] = 8'h00;    m_iv[5] = 8'h00;    m_iv[6] = 8'h00;    m_iv[7] = 8'h00;    m_iv[8] = 8'h00;    m_iv[9] = 8'h00;    m_iv[10] = 8'h00;    m_iv[11] = 8'h00;    m_iv[12] = 8'h00;    m_iv[13] = 8'h00;    m_iv[14] = 8'h00;    m_iv[15] = 8'h00;
    m_in[0] = 8'h99; m_exp[0] = 8'hF9;    m_in[1] = 8'h25; m_exp[1] = 8'h11;    m_in[2] = 8'h45; m_exp[2] = 8'hE5;    m_in[3] = 8'h4B; m_exp[3] = 8'h0A;
    m_in[4] = 8'hAA; m_exp[4] = 8'h7B;    m_in[5] = 8'hAF; m_exp[5] = 8'hF1;    m_in[6] = 8'hCC; m_exp[6] = 8'h12;    m_in[7] = 8'hA3; m_exp[7] = 8'h3B;

    run_msg("lim_exact_boundary");
  end
