#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B=./pnv-avx2-hotel; C=PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv; A=PIP_HOTEL_ADVANCE_V0_3.pnv
pass=0; neg=0; rooms=0; append=0
# Create a raw native binary fixture from an assembly declaration. No JSON/host interpreter.
make_fixture(){ as -o "$T/f.o" "$1"; objcopy -O binary -j .data "$T/f.o" "$2"; }
run(){ "$B" --hotel-cycle "$C" "$1"; }
make_fixture fixture.S "$T/base"; sum=$(sha256sum "$T/base")
run "$T/base" > "$T/out0"
grep -Fxq 'NOW=4 MEMORY=0 OBJECT=101 PARENT=-1 ROOM=1 PHASE_PI=1/2 DISTANCE=1/2' "$T/out0"
grep -Fxq 'NOW_NODE=(3,4,4,1,8,101) DEPTH=3 K=2 PHASE=0.125' "$T/out0"
pass=$((pass+1))
sed 's/\.quad 5,4,0/.quad 5,4,2/' fixture.S > "$T/alternate.S"
make_fixture "$T/alternate.S" "$T/alternate"; run "$T/alternate" > "$T/out2"
grep -Fxq 'NOW=4 MEMORY=2 OBJECT=101 PARENT=1 ROOM=11 PHASE_PI=9/8 DISTANCE=1/2' "$T/out2"
getx(){ sed -n 's/.*NEXT_X=\([^ ]*\).*/\1/p' "$1"; }
[[ $(getx "$T/out0") != $(getx "$T/out2") ]]; pass=$((pass+1))
for i in 0 2; do
 sed -e "s/\.quad 5,4,0/.quad 5,4,$i/" -e 's/\.double .1,.25/.double 0,.25/' fixture.S > "$T/control.S"
 make_fixture "$T/control.S" "$T/control"; run "$T/control" > "$T/control$i"
done
[[ $(getx "$T/control0") == 0.25 && $(getx "$T/control2") == 0.25 ]]; pass=$((pass+1))
run "$T/base" > "$T/replay"; cmp "$T/out0" "$T/replay"; [[ "$sum" == "$(sha256sum "$T/base")" ]]; pass=$((pass+1))
# Same address is not required for the same object. Read NOW itself without appending.
sed 's/\.quad 5,4,0/.quad 5,4,4/' fixture.S > "$T/now.S"; make_fixture "$T/now.S" "$T/now"; run "$T/now" > "$T/now.out"
grep -q 'NOW=4 MEMORY=4 .* DISTANCE=0/1' "$T/now.out"; pass=$((pass+1))
# Every Euler word to depth 6; distinct from serial index. Include proper prefix and exact identity.
for ((d=0;d<=6;d++)); do
 for ((k=0;k<(1<<d);k++)); do
  sed "s/\.quad -1,-1,0,1,0,101,1,0/.quad -1,-1,0,1,0,101,$d,$k/" fixture.S > "$T/room.S"
  make_fixture "$T/room.S" "$T/room"; run "$T/room" > "$T/room.out"
  m=$(( d<3?d:3 )); diff=$(( k^2 ));
  if (( d==3 && k==2 )); then dist=0/1; else
   l=0; while (( l<m && ((diff>>l)&1)==0 )); do l=$((l+1)); done; dist=1/$((1<<l));
  fi
  grep -Fq "ROOM=$(((1<<d)-1+k)) PHASE_PI=$((2*k+1))/$((1<<d)) DISTANCE=$dist" "$T/room.out"
  rooms=$((rooms+1))
 done
done
# Large exact words (62-bit ABI); no integer conversion through binary64.
sed 's/\.quad -1,-1,0,1,0,101,1,0/.quad -1,-1,0,1,0,101,62,4611686018427387903/' fixture.S > "$T/large.S"
make_fixture "$T/large.S" "$T/large"; run "$T/large" > "$T/large.out"
grep -Fq 'ROOM=9223372036854775806 PHASE_PI=9223372036854775807/4611686018427387904 DISTANCE=1/1' "$T/large.out"; rooms=$((rooms+1))
# Append value uses explicit realized event; only output, never storage mutation.
"$B" --hotel-advance "$A" "$T/base" > "$T/advance"
grep -Fxq 'HOTEL=4 NOW=(4,5,5,-1,10,404) OBSERVATION=(5,9001) WRITE=NONE' "$T/advance"; [[ "$sum" == "$(sha256sum "$T/base")" ]]; append=$((append+1))
# Caller constructs the next snapshot independently, then replays the old recall.
sed 's/\.quad 5,4,0/.quad 6,5,0/' fixture.S > "$T/next.S"
printf '.quad 4,5,5,-1,10,404,3,3\n.double .625\n' >> "$T/next.S"
make_fixture "$T/next.S" "$T/next"; run "$T/next" > "$T/next.out"
grep -Fq 'NOW=5 MEMORY=0 OBJECT=101' "$T/next.out"
"$B" --hotel-advance "$A" "$T/next" | grep -Fxq 'HOTEL=5 NOW=(5,6,6,1,12,404) OBSERVATION=(6,9001) WRITE=NONE'; append=$((append+1))
block(){ local status=0; "$@" > "$T/block" 2>&1 || status=$?; [[ $status == 23 ]]; grep -q '^BLOCKED:' "$T/block"; [[ $(wc -l < "$T/block") == 1 ]]; neg=$((neg+1)); }
for expr in 's/\.quad 5,4,0/.quad 5,4,5/' 's/\.quad 5,4,0/.quad 5,3,0/' 's/\.quad 5,4,0/.quad 6,5,0/' 's/\.quad 0,1,1,-1,2/.quad 9,1,1,-1,2/' 's/\.quad 0,1,1,-1,2/.quad 0,1,1,1,2/' 's/\.quad 0,1,1,-1,2/.quad 0,1,1,-1,3/' 's/\.quad -1,-1,0,1,0,101,1,0/.quad -1,-1,0,1,0,101,1,2/' 's/\.quad -1,-1,0,1,0,101,1,0/.quad -1,-1,0,1,0,101,63,0/' 's/\.double .1,.25/.double 1,.25/' 's/\.double .1,.25/.double .1,0/' 's/\.double .125/.double 1/' 's/\.quad 0,1,1,-1,2,202/.quad 0,1,1,-1,2,0/'; do
 sed "$expr" fixture.S > "$T/bad.S"; make_fixture "$T/bad.S" "$T/bad"; block "$B" --hotel-cycle "$C" "$T/bad"
done
sed 's/\.quad 404,9001/.quad 0,9001/' fixture.S > "$T/bad.S"; make_fixture "$T/bad.S" "$T/bad"; block "$B" --hotel-advance "$A" "$T/bad"
sed 's/\.quad 404,9001/.quad 404,0/' fixture.S > "$T/bad.S"; make_fixture "$T/bad.S" "$T/bad"; block "$B" --hotel-advance "$A" "$T/bad"
cp "$C" "$T/bad.pnv"; printf '\n' >> "$T/bad.pnv"; block "$B" --hotel-cycle "$T/bad.pnv" "$T/base"
head -c 100 "$T/base" > "$T/truncated"; block "$B" --hotel-cycle "$C" "$T/truncated"
printf 'PASS: causal/replay=%d room/prefix=%d advance=%d negative=%d\n' "$pass" "$rooms" "$append" "$neg"
