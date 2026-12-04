#!/bin/sh
# usage: run_cfgs.sh <tag> <lanes> <defines...>   builds and runs one configuration, writes logs/cfg_<tag>.log
tag=$1; lanes=$2; shift 2
defs=""
for d in "$@"; do defs="$defs --define $d"; done
python build_verilator.py --lanes $lanes --verilator C:/Tools/oss-cad-suite/bin/verilator_bin.exe --cxx g++ --build-dir build/obj_$tag --output $tag.exe --tag _$tag $defs > logs/cfgbuild_$tag.log 2>&1 || { echo "BUILD FAIL $tag" > logs/cfg_$tag.status; exit 1; }
build/obj_$tag/$tag.exe +VEC_DIR=vectors/ > logs/cfg_$tag.log 2>&1
grep '^SUMMARY' logs/cfg_$tag.log > logs/cfg_$tag.status
