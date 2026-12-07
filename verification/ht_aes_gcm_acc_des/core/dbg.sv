module dbg;
  initial begin
    #1;
  end
  always @(posedge tb_des_core.clk) if (tb_des_core.cases==4 && tb_des_core.cyc < 1000000)
    if ($time > 0) $display("%0t st=%h blk=%0d ib_ready=%b ib_valid=%b o_valid=%b o_ready=%b o_last=%b lane=%b", $time, tb_des_core.u_dut.u_des_eng.reg_fsm_des_current_state, tb_des_core.u_dut.u_des_eng.reg_blk, tb_des_core.b_ready, tb_des_core.b_valid, tb_des_core.o_valid, tb_des_core.o_ready, tb_des_core.o_last, tb_des_core.o_lane);
endmodule
