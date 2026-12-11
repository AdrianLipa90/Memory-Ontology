#!/usr/bin/env bash
set -euo pipefail
# Usage: bash build_orbit.sh <palace dir> <browser dir> <codec dir> <BioOS pnstore_media.S> <V2 dir>
cd "$(dirname "$0")"
PALACE=$(realpath "$1"); BROWSER=$(realpath "$2"); DONOR=$(realpath "$3"); STORE=$(realpath "$4"); V2=$(realpath "$5")
sha256sum -c <<'SUMS'
45eaf49720b92b18d44cf5b77b306fa387b7eabf091e01efd8c9d46b3a8fcf4e  palace_orbit_native.S
e16cdf583f8b4cce319b8fe57b7029816e0a230939b94320a266d44b404202a5  PIP_HILBERT_PALACE_ORBIT_V0_1.pnv
9b2f92414360157d3b9015cd439515fdf603c760321e7142f8e28a11f57da3ef  orbit_fixture.S
78cb10da5603d18a7287b8a8a2c36d78f5c3bbe6d0ccea3a5d187511b56bacdf  test_orbit.sh
11fe1a43693157f540d98c53c1e326f7ba701e2026bab0fa49009ed0a34b5e5f  test_kepler_return.sh
SUMS
echo "63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9  $DONOR/src/pnv_native.S" | sha256sum -c -
echo "5dd000bae23a111d3d396a0d78f668707be6a5b3e4e0f18cbb20d0666b384e4a  $STORE" | sha256sum -c -
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp palace_orbit_native.S PIP_HILBERT_PALACE_ORBIT_V0_1.pnv orbit_fixture.S test_orbit.sh test_kepler_return.sh "$T/"
cd "$PALACE"
sha256sum -c <<'SUMS'
384c7e30c5956057dfa095371739bcc30f376178caeca1f9f2c52baf7edad147  palace_native.S
a5ca557398e05de47dfe5501b800736d4ea7b81c727b0f4096c98fba8092a122  test_palace.sh
762d30733d897b68ea192548f468a71be897825b974a37e7f4c288a042a340af  palace_fixture.S
735a749b5650880dbbc1f5466acd735d7245dcd3f9c7da7343e6fc7bcb2da4fc  PIP_HILBERT_PALACE_36D_V0_1.pnv
0a37a8b429c9bcd85d954313f863ff67ca3464a0338b4d66ca6c2277dd9612a0  store/palace_store_fixture.S
39e7fe0295c2c9aa6d09549bb99df85cacdddf07385263d2973cc4a7838d31ce  store/test_palace_store.sh
99588c1b316b854cbf4f71a37e8664ffcc09b50a42eb71c6c893ce88c60d2f33  path/palace_path_native.S
c37eaed4ce11a8b044603fd48e18346f3a6536ecf775afb945f0c1c709761e39  path/test_path.sh
21a8dab0730cc057604113a116ac2fb46337cf6bc24393042e5a99cd738bc969  path/PIP_HILBERT_PALACE_PATH_V0_1.pnv
SUMS
cp palace_native.S test_palace.sh palace_fixture.S PIP_HILBERT_PALACE_36D_V0_1.pnv store/palace_store_fixture.S store/test_palace_store.sh path/palace_path_native.S path/test_path.sh path/PIP_HILBERT_PALACE_PATH_V0_1.pnv "$T/"
cd "$BROWSER"
sha256sum -c <<'SUMS'
0625c14d2b1023de2422e933dca5a21053a97f6d6f90710b1273423e3f5a8a62  browser_native.S
53d574bcfc0effff9c7ec8929edd25aeb65fa9e8007b84a699ff1e17e4ecfb49  RDSSG_MACHINE_FIELD_V0_1.pnv
23383f32b63cf16f508c2821cb3bd43ba0bf6b5d09266d6f8aed52f2c0d47f03  hotel_cycle_native.S
4d5bdcc070d574299bbc3fd12d2ddf5d8ca0193f2f88ae73ab12c8b3be7fda19  hotel_feedback_native.S
b9fd8f0f9d57a05d2980da77757f2303a4530e7e93878ada9786e96a8a2b8a6e  PIP_HOTEL_SIMULATION_V0_3.pnv
a0f8d8f7eba14cb8c495f690b05645b04be52cc442ee8df18256fa171d03f0a8  PIP_HOTEL_ADVANCE_V0_3.pnv
f168eb9ad6d27ee1e5a266cad1cb1df0b7f35c024b4ddc9e8b545a2c7aa70aca  PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv
35d4e5b2a3e88e3942fb783f38409b2a58ece028be99ca8788e9d8eb71295807  test_browser.sh
8df8750e809c945550d101f1b85889e039d610c6d7f389bf92282990ec6d0e4f  test_cycle.sh
b8996d9b82e51b240c424d3a2dc0bfb12c98816f1422b7a3f32fb5888f5597cd  test_hotel_feedback_native.sh
af41bf22ce7afae8093101d8c8ad97318633102164a1faca5c3cf9fbf072ab09  fixture.S
SUMS
cp browser_native.S RDSSG_MACHINE_FIELD_V0_1.pnv hotel_cycle_native.S hotel_feedback_native.S PIP_HOTEL_SIMULATION_V0_3.pnv PIP_HOTEL_ADVANCE_V0_3.pnv PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv test_browser.sh test_cycle.sh test_hotel_feedback_native.sh fixture.S "$T/"
cd "$T"
sed '/^main:$/a\  cmp edi,4\n  jne .Lorbit_check\n  jmp path_dispatch\n.Lorbit_check:\n  cmp edi,6\n  jne .Llegacy_entry\n  push rdi\n  push rsi\n  sub rsp,8\n  mov rdi,[rsi+8]\n  lea rsi,[rip+.Lorbit_name]\n  call strcmp@PLT\n  add rsp,8\n  pop rsi\n  pop rdi\n  test eax,eax\n  jz .Lorbit_entry\n  jmp .Llegacy_entry\n.Lorbit_entry:\n  jmp orbit_dispatch\n.Lorbit_name:\n  .asciz "--palace-orbit"\n.Llegacy_entry:' "$DONOR/src/pnv_native.S" > donor_extended.S
cc -O2 -no-pie -Wl,-z,relro,-z,now -x assembler -o pnv-avx2-orbit donor_extended.S palace_orbit_native.S -lm
cc -O2 -no-pie -Wl,-z,relro,-z,now -o palace-store-fixture palace_store_fixture.S "$STORE"
bash test_orbit.sh "$T/palace-store-fixture"
bash test_kepler_return.sh
cp pnv-avx2-orbit pnv-avx2-path
cp pnv-avx2-orbit pnv-avx2-palace
cp pnv-avx2-orbit pnv-avx2-browser
cp pnv-avx2-orbit pnv-avx2-hotel
cp pnv-avx2-orbit pnv-avx2-extended
bash test_path.sh "$T/palace-store-fixture"
bash test_palace.sh
bash test_palace_store.sh "$T"
bash test_browser.sh "$V2"
bash test_cycle.sh
bash test_hotel_feedback_native.sh
mkdir donor; cp -a "$DONOR/." donor/
make -C donor clean all
cp pnv-avx2-orbit donor/bin/pnv-avx2
bash donor/tests/test_native.sh
bash donor/tests/test_codec.sh
ldd pnv-avx2-orbit
