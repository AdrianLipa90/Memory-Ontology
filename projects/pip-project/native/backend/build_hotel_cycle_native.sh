#!/usr/bin/env bash
set -euo pipefail
# Usage: bash build_hotel_cycle_native.sh /path/to/extracted/codec [graph_dir]
cd "$(dirname "$0")"
DONOR=$(realpath "$1"); GRAPHS=$(realpath "${2:-..}")
SRC="$DONOR/src/pnv_native.S"
echo "63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9  $SRC" | sha256sum -c -
echo '23383f32b63cf16f508c2821cb3bd43ba0bf6b5d09266d6f8aed52f2c0d47f03  hotel_cycle_native.S' | sha256sum -c -
echo '4d5bdcc070d574299bbc3fd12d2ddf5d8ca0193f2f88ae73ab12c8b3be7fda19  hotel_feedback_native.S' | sha256sum -c -
echo '8df8750e809c945550d101f1b85889e039d610c6d7f389bf92282990ec6d0e4f  test_cycle.sh' | sha256sum -c -
echo 'af41bf22ce7afae8093101d8c8ad97318633102164a1faca5c3cf9fbf072ab09  fixture.S' | sha256sum -c -
for g in PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv PIP_HOTEL_ADVANCE_V0_3.pnv PIP_HOTEL_SIMULATION_V0_3.pnv; do
 if [[ "$GRAPHS/$g" != "$PWD/$g" ]]; then cp "$GRAPHS/$g" "$g"; fi
done
sha256sum -c <<'SUMS'
f168eb9ad6d27ee1e5a266cad1cb1df0b7f35c024b4ddc9e8b545a2c7aa70aca  PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv
a0f8d8f7eba14cb8c495f690b05645b04be52cc442ee8df18256fa171d03f0a8  PIP_HOTEL_ADVANCE_V0_3.pnv
b9fd8f0f9d57a05d2980da77757f2303a4530e7e93878ada9786e96a8a2b8a6e  PIP_HOTEL_SIMULATION_V0_3.pnv
SUMS
sed '/^main:$/a\  cmp edi,4\n  jne .Llegacy_entry\n  jmp hotel_native_dispatch\n.Llegacy_entry:' "$SRC" > donor_extended.S
cc -O2 -no-pie -Wl,-z,relro,-z,now -x assembler -o pnv-avx2-hotel donor_extended.S hotel_cycle_native.S -lm
bash test_cycle.sh
cp pnv-avx2-hotel pnv-avx2-extended
bash test_hotel_feedback_native.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp -a "$DONOR/." "$T/"
make -C "$T" clean all
cp pnv-avx2-hotel "$T/bin/pnv-avx2"
bash "$T/tests/test_native.sh"
bash "$T/tests/test_codec.sh"
