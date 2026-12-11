#!/usr/bin/env bash
set -euo pipefail
# Usage: bash build_palace_store.sh <palace source dir> <browser source dir> <codec dir> <BioOS pnstore_media.S>
cd "$(dirname "$0")"
PALACE=$(realpath "$1"); BROWSER=$(realpath "$2"); DONOR=$(realpath "$3"); STORE=$(realpath "$4")
sha256sum -c <<'SUMS'
0a37a8b429c9bcd85d954313f863ff67ca3464a0338b4d66ca6c2277dd9612a0  palace_store_fixture.S
39e7fe0295c2c9aa6d09549bb99df85cacdddf07385263d2973cc4a7838d31ce  test_palace_store.sh
SUMS
echo "63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9  $DONOR/src/pnv_native.S" | sha256sum -c -
echo "5dd000bae23a111d3d396a0d78f668707be6a5b3e4e0f18cbb20d0666b384e4a  $STORE" | sha256sum -c -
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp palace_store_fixture.S test_palace_store.sh "$T/"
cd "$PALACE"
sha256sum -c <<'SUMS'
384c7e30c5956057dfa095371739bcc30f376178caeca1f9f2c52baf7edad147  palace_native.S
762d30733d897b68ea192548f468a71be897825b974a37e7f4c288a042a340af  palace_fixture.S
735a749b5650880dbbc1f5466acd735d7245dcd3f9c7da7343e6fc7bcb2da4fc  PIP_HILBERT_PALACE_36D_V0_1.pnv
SUMS
cp palace_native.S palace_fixture.S PIP_HILBERT_PALACE_36D_V0_1.pnv "$T/"
cd "$BROWSER"
sha256sum -c <<'SUMS'
0625c14d2b1023de2422e933dca5a21053a97f6d6f90710b1273423e3f5a8a62  browser_native.S
53d574bcfc0effff9c7ec8929edd25aeb65fa9e8007b84a699ff1e17e4ecfb49  RDSSG_MACHINE_FIELD_V0_1.pnv
23383f32b63cf16f508c2821cb3bd43ba0bf6b5d09266d6f8aed52f2c0d47f03  hotel_cycle_native.S
4d5bdcc070d574299bbc3fd12d2ddf5d8ca0193f2f88ae73ab12c8b3be7fda19  hotel_feedback_native.S
b9fd8f0f9d57a05d2980da77757f2303a4530e7e93878ada9786e96a8a2b8a6e  PIP_HOTEL_SIMULATION_V0_3.pnv
a0f8d8f7eba14cb8c495f690b05645b04be52cc442ee8df18256fa171d03f0a8  PIP_HOTEL_ADVANCE_V0_3.pnv
f168eb9ad6d27ee1e5a266cad1cb1df0b7f35c024b4ddc9e8b545a2c7aa70aca  PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv
SUMS
cp browser_native.S RDSSG_MACHINE_FIELD_V0_1.pnv hotel_cycle_native.S hotel_feedback_native.S PIP_HOTEL_SIMULATION_V0_3.pnv PIP_HOTEL_ADVANCE_V0_3.pnv PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv "$T/"
cd "$T"
sed '/^main:$/a\  cmp edi,4\n  jne .Llegacy_entry\n  jmp palace_dispatch\n.Llegacy_entry:' "$DONOR/src/pnv_native.S" > donor_extended.S
cc -O2 -no-pie -Wl,-z,relro,-z,now -x assembler -o pnv-avx2-palace donor_extended.S palace_native.S -lm
cc -O2 -no-pie -Wl,-z,relro,-z,now -o palace-store-fixture palace_store_fixture.S "$STORE"
bash test_palace_store.sh "$T"
