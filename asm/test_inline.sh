#!/bin/bash
# test_inline.sh TMPDIR [COUNT] [SEED]: build the driver and run one random differential round
cd "$(dirname "$0")" && T=$1 && set -e
[ inline_tab.s -nt test_inline_gen_tab.mjs ] || node test_inline_gen_tab.mjs > inline_tab.s
clang -O2 -arch arm64 -mmacosx-version-min=14.0 -I . test_inline.c test_inline_abi.s inline.s rt.s -o "$T/test_inline"
node test_inline.mjs "$T/cases.bin" "${2:-20000}" "${3:-1}"
perl -e 'alarm 60; exec @ARGV' "$T/test_inline" "$T/cases.bin"
