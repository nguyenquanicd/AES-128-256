#!/bin/sh
# Runs the AES-core option matrix one build after the other (each build about 4 minutes).
cd "$(dirname "$0")"
./run_cfgs.sh K0 4 TB_LANES=4 TB_AES_ARCH=0 TB_AES_SBOX=1 TB_AES_SPLIT=0 TB_AES_KSI=0
./run_cfgs.sh D1 1 TB_LANES=1 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=1 TB_AES_KSI=1 TB_AES_DIR=1
./run_cfgs.sh D2 1 TB_LANES=1 TB_AES_ARCH=0 TB_AES_SBOX=1 TB_AES_SPLIT=0 TB_AES_KSI=2 TB_AES_DIR=2
./run_cfgs.sh E3 1 TB_LANES=1 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=0 TB_AES_KSI=3
./run_cfgs.sh E4 2 TB_LANES=2 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=1 TB_AES_KSI=13
./run_cfgs.sh F5 4 TB_LANES=4 TB_AES_ARCH=1 TB_AES_SBOX=0 TB_AES_SPLIT=0 TB_AES_KSI=1
./run_cfgs.sh G6 4 TB_LANES=4 TB_AES_ARCH=0 TB_AES_SBOX=1 TB_AES_SPLIT=1 TB_AES_KSI=2 TB_AES_DIR=1
for t in K0 D1 D2 E3 E4 F5 G6; do rm -rf build/obj_$t; done
echo done > logs/aes_matrix.done
