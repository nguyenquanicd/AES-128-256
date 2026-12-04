#!/bin/sh
cd "$(dirname "$0")"
while [ ! -f logs/aes_matrix.done ]; do sleep 20; done
./run_cfgs.sh D2 1 TB_LANES=1 TB_AES_ARCH=0 TB_AES_SBOX=1 TB_AES_SPLIT=0 TB_AES_KSI=2 TB_AES_DIR=2
./run_cfgs.sh E4 4 TB_LANES=4 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=1 TB_AES_KSI=13
./run_cfgs.sh H7 1 TB_LANES=1 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=0 TB_AES_KSI=0
./run_cfgs.sh H8 1 TB_LANES=1 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=1 TB_AES_KSI=1 TB_AES_DIR=2
for t in D2 E4 H7 H8; do rm -rf build/obj_$t; done
echo done > logs/aes_matrix2.done
