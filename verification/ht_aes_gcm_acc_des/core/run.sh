#!/bin/sh
# usage: run.sh LANES TDES_EN RND_CLK KS_MODE STALL KCHK  (runs the standalone core test with Icarus)
cd "$(dirname "$0")"
R=../../../rtl/ht_aes_gcm_acc_des
iverilog -g2012 -o sim_$1_$2_$3_$4_$5.vvp -s tb_des_core -P tb_des_core.LANES=$1 -P tb_des_core.TDES_EN=$2 -P tb_des_core.RND_CLK=$3 -P tb_des_core.KS_MODE=$4 -P tb_des_core.STALL=$5 -P tb_des_core.KCHK=${6:-1} \
  tb_des_core.sv $R/m_aesgcm_des_eng.sv $R/m_aesgcm_des_kchk.sv $R/m_aesgcm_des_ks.sv $R/m_aesgcm_des_mode.sv $R/m_aesgcm_des_sbox.sv $R/m_aesgcm_des_rnd.sv $R/m_aesgcm_des_core.sv || exit 1
vvp sim_$1_$2_$3_$4_$5.vvp | grep -E "FAIL|TIMEOUT|SUMMARY|RESULT"
