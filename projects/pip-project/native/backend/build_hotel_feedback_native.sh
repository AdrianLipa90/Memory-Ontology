#!/usr/bin/env bash
set -euo pipefail
# Usage: bash build_hotel_feedback_native.sh /path/to/extracted/codec
# GNU toolchain is a build dependency; no Python/JS runtime.
cd "$(dirname "$0")"
DONOR=$(realpath "$1")
SRC="$DONOR/src/pnv_native.S"
echo "63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9  $SRC" | sha256sum -c -
echo "b9fd8f0f9d57a05d2980da77757f2303a4530e7e93878ada9786e96a8a2b8a6e  ../PIP_HOTEL_SIMULATION_V0_3.pnv" | sha256sum -c -
echo "4d5bdcc070d574299bbc3fd12d2ddf5d8ca0193f2f88ae73ab12c8b3be7fda19  hotel_feedback_native.S" | sha256sum -c -
cp ../PIP_HOTEL_SIMULATION_V0_3.pnv PIP_HOTEL_SIMULATION_V0_3.pnv
sed '/^main:$/a\  cmp edi,4\n  jne .Llegacy_entry\n  jmp hotel_feedback_main\n.Llegacy_entry:' "$SRC" > pnv_native_extended.S
cc -O2 -no-pie -Wl,-z,relro,-z,now -x assembler -o pnv-avx2-extended pnv_native_extended.S hotel_feedback_native.S -lm
./pnv-avx2-extended --hotel-feedback PIP_HOTEL_SIMULATION_V0_3.pnv feedback_fixture.txt
bash test_hotel_feedback_native.sh
