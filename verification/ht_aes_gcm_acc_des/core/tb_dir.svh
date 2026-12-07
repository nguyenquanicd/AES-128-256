    // ---- Directed tests: key checks, counter exhaustion, zeroize (spec 5.3, 10.1, REQ-SEC-101..105)
    begin : dir_tests
      logic [63:0] w_k, g1, g2, g3;
      w_k = 64'h0101010101010101; g1 = 64'h13B7_594B_2365_B1F5; g2 = 64'h4F2D_77A0_9C3E_0A68; g3 = 64'hA9C1_5E32_77D4_B80E;
      tc_n = 2; tc_dec = 0; tc_mode = 0; tc_iv = '0; tc_keynew = 1'b1;
      for (int i = 0; i < 4; i++) tc_in[i] = 64'h0123_4567_89AB_CDEF + i;

      // every weak key of the list as Key1 (single DES and Triple DES): flag of key 1 only
      for (int wi = 0; wi < 64; wi++) begin
        tc_cipher = (TDES_EN == 1); tc_ko = 0; tc_key = {WEAK_KEYS[wi], g2, g3, 64'h0};
        run_nocmp("dir_weak_all"); expect_flags("dir_weak_all_flags", 5'b00001, 1);
      end
      // weak key as Key1 (single DES and Triple DES)
      tc_cipher = (TDES_EN == 1); tc_ko = 0; tc_key = {w_k, g2, g3, 64'h0};
      run_nocmp("dir_weak_key1"); expect_flags("dir_weak_key1_flags", 5'b00001, 1);
      if (TDES_EN == 1) begin
        tc_key = {g1, w_k, g3, 64'h0}; run_nocmp("dir_weak_key2"); expect_flags("dir_weak_key2_flags", 5'b00010, 1);
        tc_key = {g1, g2, w_k, 64'h0}; run_nocmp("dir_weak_key3"); expect_flags("dir_weak_key3_flags", 5'b00100, 1);
        // semi-weak pair member E001E001F101F101 as Key2 (non-parity bits compared)
        tc_key = {g1, 64'hE001_E001_F101_F101, g3, 64'h0}; run_nocmp("dir_semiweak"); expect_flags("dir_semiweak_flags", 5'b00010, 1);
        // degenerate bundles
        tc_key = {g1, g1, g3, 64'h0}; run_nocmp("dir_kdeg12"); expect_flags("dir_kdeg12_flags", 5'b01000, 1);
        tc_key = {g1, g2, g1, 64'h0}; run_nocmp("dir_kdeg13"); expect_flags("dir_kdeg13_flags", 5'b01000, 1);
        tc_key = {g1, g2, g2, 64'h0}; run_nocmp("dir_kdeg23"); expect_flags("dir_kdeg23_flags", 5'b01000, 1);
        // parity bits differ only: still equal keys
        tc_key = {g1, g1 ^ 64'h0100_0000_0000_0001, g3, 64'h0}; run_nocmp("dir_kdeg_parity"); expect_flags("dir_kdeg_parity_flags", 5'b01000, 1);
        // good three-key bundle: no flag
        tc_key = {g1, g2, g3, 64'h0}; run_nocmp("dir_good3"); expect_flags("dir_good3_flags", 5'b00000, 1);
        // two-key option: Key3 field is ignored, Key1 = Key2 is degenerate, Key3 equal Key1 is not
        tc_ko = 1; tc_key = {g1, g2, g1, 64'h0}; run_nocmp("dir_ko_good"); expect_flags("dir_ko_good_flags", 5'b10000, 1);
        tc_key = {g1, g1, g3, 64'h0}; run_nocmp("dir_ko_kdeg"); expect_flags("dir_ko_kdeg_flags", 5'b11000, 1);
        // two-key limit state is set at the first counted block, decryption is not counted
        tc_key = {g1, g2, g3, 64'h0}; tc_dec = 1; run_nocmp("dir_ko_dec"); expect_flags("dir_ko_dec_flags", 5'b00000, 1);
        tc_dec = 0; tc_ko = 0;
        // three-key usage limit: set the block count just below 2^20 and cross it
        tc_key = {g1, g2, g3, 64'h0}; tc_n = 2; run_nocmp("dir_lim_prep"); expect_flags("dir_lim_prep_flags", 5'b00000, 1);
        if (KCHK == 1) force_cnt();
        tc_keynew = 1'b0; tc_n = 4; run_nocmp("dir_lim_cross"); expect_flags("dir_lim_cross_flags", (KCHK == 1) ? 5'b10000 : 5'b00000, 1);
        tc_keynew = 1'b1; tc_n = 1; run_nocmp("dir_lim_clear"); expect_flags("dir_lim_clear_flags", 5'b00000, 1);
      end

      // counter exhaustion in CTR: the second block needs counter 2^32 (code 3, then zeroize)
      tc_cipher = 0; tc_ko = 0; tc_mode = 4; tc_dec = 0; tc_key = {g1, 192'h0}; tc_iv = {64'hAAAA_BBBB_FFFF_FFFF, 64'h0}; tc_n = 2;
      send_msg("dir_ctr_wrap");
      begin : wait_err
        integer t2;
        t2 = 0;
        while (nerr_seen == 0 && t2 < 2000) begin @(posedge clk); t2 = t2 + 1; end
        cases = cases + 1;
        if (nerr_seen == 0 || err_code != 4'd3) begin $display("FAIL dir_ctr_wrap: no CTR_EXHAUST error (seen %0d, code %0d)", nerr_seen, err_code); fails = fails + 1; end
        else $display("PASS dir_ctr_wrap");
      end
      do_zeroize("dir_zeroize_after_err");
      // last counter value before the wrap with a single block is not an error
      tc_n = 1; run_nocmp("dir_ctr_last_ok");
      cases = cases + 1;
      if (nerr_seen != 0) begin $display("FAIL dir_ctr_last_ok: error"); fails = fails + 1; end else $display("PASS dir_ctr_last_ok");

      // zeroize while a message is in progress: no result entry, flags cleared, key copy cleared
      tc_mode = 0; tc_n = 2; tc_iv = '0; tc_key = {w_k, g2, g3, 64'h0}; tc_cipher = (TDES_EN == 1);
      send_msg("dir_zero_mid");
      do_zeroize("dir_zeroize_mid");
      cases = cases + 1;
      if (flags !== 5'b00000) begin $display("FAIL dir_zeroize_flags: %05b", flags); fails = fails + 1; end
      else $display("PASS dir_zeroize_flags");
      // after zeroize a new message works
      tc_key = {g1, g2, g3, 64'h0}; tc_n = 2; run_nocmp("dir_after_zero");
    end
