#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PALACE=$(realpath "$1")
P="$PALACE/pnv-avx2-palace"; G="$PALACE/PIP_HILBERT_PALACE_36D_V0_1.pnv"
S=./palace-store-fixture
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pass=0; neg=0
ok(){ printf 'PASS %s\n' "$*"; pass=$((pass+1)); }
block(){ local st=0; "$@" > "$T/badout" 2> "$T/baderr" || st=$?; [[ $st == 23 ]]; [[ ! -s "$T/badout" ]]; grep -q '^BLOCKED:' "$T/baderr"; neg=$((neg+1)); }
as -o "$T/fixture.o" "$PALACE/palace_fixture.S"
objcopy -O binary -j .data "$T/fixture.o" "$T/source.bin"
for i in 0 1 2 3 4; do dd if="$T/source.bin" of="$T/row$i" bs=1 skip=$((56+352*i)) count=352 status=none; done
$S init "$T/store"; [[ $(stat -c %s "$T/store") == 65536 ]]; [[ $($S restore "$T/store" | wc -c) == 0 ]]; ok 'empty PNStore image'
block $S init "$T/store"
for i in 0 1 2 3 4; do
 $S append "$T/store" "$T/row$i"
 $S restore "$T/store" > "$T/restored"
 cmp "$T/restored" <(tail -c +57 "$T/source.bin" | head -c $((352*(i+1))))
 ok "process reopen, immutable prefix and exact phase bytes at generation $((i+1))"
done
# Replay the complete original Palace query from bytes recovered in another process.
{ head -c 56 "$T/source.bin"; cat "$T/restored"; } > "$T/recovered_snapshot"
cmp "$T/source.bin" "$T/recovered_snapshot"
$P --palace36 "$G" "$T/source.bin" > "$T/direct"
$P --palace36 "$G" "$T/recovered_snapshot" > "$T/replayed"
cmp "$T/direct" "$T/replayed"; ok 'restored full 36D proposal is byte-identical'
# Same object, distinct occurrence: select target 2 from the recovered rows.
cp "$T/recovered_snapshot" "$T/alternate"
printf '\002' | dd of="$T/alternate" bs=1 seek=16 conv=notrunc status=none
$P --palace36 "$G" "$T/alternate" > "$T/other"
grep -q 'NOW=4 MEMORY=0 OBJECT=101' "$T/replayed"; grep -q 'NOW=4 MEMORY=2 OBJECT=101' "$T/other"
! cmp -s <(grep '^LANE' "$T/replayed") <(grep '^LANE' "$T/other")
ok 'distinct persisted occurrences of same object affect recall'
# Gain zero controls; exact zero binary64.
for src in recovered_snapshot alternate; do
 cp "$T/$src" "$T/control"
 dd if=/dev/zero of="$T/control" bs=1 seek=24 count=8 conv=notrunc status=none
 $P --palace36 "$G" "$T/control" | grep '^LANE' > "$T/$src.control"
done
cmp "$T/recovered_snapshot.control" "$T/alternate.control"; ok 'no-memory-intervention control'
# Replay must not mutate any committed bytes; conflicting replay must fail.
sum=$(sha256sum "$T/store"); $S append "$T/store" "$T/row0"; $S append "$T/store" "$T/row4"; [[ "$sum" == "$(sha256sum "$T/store")" ]]; ok 'historical and current exactly-once replay'
cp "$T/row0" "$T/conflict"; printf '\001' | dd of="$T/conflict" bs=1 seek=64 conv=notrunc status=none
block $S append "$T/store" "$T/conflict"; [[ "$sum" == "$(sha256sum "$T/store")" ]]
# A separately supplied simulated realized row, not automatically an admitted proposal.
{ echo '.section .data'; echo '.quad 4,5,5,-1,10,404,3,3'; echo '.rept 18'; echo '.double .625,-.125'; echo '.endr'; } > "$T/row5.S"
as -o "$T/row5.o" "$T/row5.S"; objcopy -O binary -j .data "$T/row5.o" "$T/row5"
cp "$T/store" "$T/tail"; $S prepare "$T/tail" "$T/row5"; $S restore "$T/tail" > "$T/tail_out"; cmp "$T/tail_out" "$T/restored"; ok 'durable prepared tail is not visible as NOW'
block $S append "$T/tail" "$T/row5"
$S append "$T/store" "$T/row5"; $S restore "$T/store" > "$T/newrows"; cmp "$T/newrows" <(cat "$T/restored" "$T/row5"); ok 'separate realized event extends lineage'
# Fresh process builds a query against the new NOW from existing rows.
cp "$T/recovered_snapshot" "$T/newheader"; printf '\006' | dd of="$T/newheader" bs=1 seek=0 conv=notrunc status=none; printf '\005' | dd of="$T/newheader" bs=1 seek=8 conv=notrunc status=none
{ head -c 56 "$T/newheader"; cat "$T/newrows"; } > "$T/newnow"
$P --palace36 "$G" "$T/newnow" > "$T/newproposal"; grep -q 'NOW=5 MEMORY=0 OBJECT=101' "$T/newproposal"; ok 'recall and proposal after independently realized event'
# Corrupt latest HEAD or extent, recover previous valid committed generation.
for offset in 1024 $((6*4096+96+64+7)); do
 cp "$T/store" "$T/damaged"; printf '\000' | dd of="$T/damaged" bs=1 seek="$offset" conv=notrunc status=none
 $S restore "$T/damaged" > "$T/fallback"; cmp "$T/fallback" "$T/restored"; ok "fallback from corrupted newest state at offset $offset"
 block $S append "$T/damaged" "$T/row5"
done
cp "$T/store" "$T/bad_super"; printf '\000' | dd of="$T/bad_super" bs=1 seek=0 conv=notrunc status=none; block $S restore "$T/bad_super"
cp "$T/store" "$T/both_heads"; for off in 512 1024; do printf '\000' | dd of="$T/both_heads" bs=1 seek="$off" conv=notrunc status=none; done; block $S restore "$T/both_heads"
cp "$T/store" "$T/bad_ancestor"; printf '\000' | dd of="$T/bad_ancestor" bs=1 seek=4096 conv=notrunc status=none; block $S restore "$T/bad_ancestor"
head -c 65535 "$T/store" > "$T/short"; block $S restore "$T/short"
head -c 351 "$T/row5" > "$T/shortrow"; block $S append "$T/store" "$T/shortrow"
cp "$T/row5" "$T/nanrow"; printf '\000\000\000\000\000\000\370\177' | dd of="$T/nanrow" bs=1 seek=64 conv=notrunc status=none; block $S append "$T/store" "$T/nanrow"
# Fill the upstream media capacity without replacing any prior row.
for i in $(seq 6 14); do
 sign=$((1-2*(i%2))); { echo '.section .data'; echo ".quad $((i-1)),$i,$i,$sign,$((2*i)),404,3,3"; echo '.rept 18'; echo '.double .625,-.125'; echo '.endr'; } > "$T/cap.S"
 as -o "$T/cap.o" "$T/cap.S"; objcopy -O binary -j .data "$T/cap.o" "$T/caprow"; $S append "$T/store" "$T/caprow"
done
$S restore "$T/store" > "$T/full"; [[ $(stat -c %s "$T/full") == 5280 ]]; cmp <(head -c 2112 "$T/full") "$T/newrows"; ok '15-generation upstream capacity, immutable prefix'
{ echo '.section .data'; echo '.quad 14,15,15,-1,30,404,3,3'; echo '.rept 18'; echo '.double .625,-.125'; echo '.endr'; } > "$T/over.S"
as -o "$T/over.o" "$T/over.S"; objcopy -O binary -j .data "$T/over.o" "$T/overrow"
sum=$(sha256sum "$T/store"); block $S append "$T/store" "$T/overrow"; [[ "$sum" == "$(sha256sum "$T/store")" ]]
printf 'PALACE_STORE_TEST_GROUPS=%d PASS; NEGATIVE=%d PASS\n' "$pass" "$neg"
