#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
BIN=./pnv-avx2-extended
PNV=PIP_HOTEL_SIMULATION_V0_3.pnv
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
pass=0
blocked=0
for x in .0625 .125 .1875 .3125 .5625 .6875 .8125 .9375; do
  for y in .0625 .1875 .3125 .4375; do
    for eta in .02 .1 .2; do
      # Matched current, distinct history. Opposite histories chosen to avoid
      # exact symmetric-gradient coincidences at these declared starts.
      printf '%s %s %s .9375 .25 %s\n' "$x" "$y" "$x" "$eta" > "$TMP/fixture"
      "$BIN" --hotel-feedback "$PNV" "$TMP/fixture" > "$TMP/log"
      grep -q '4/4 graph assertions' "$TMP/log"
      [[ $(grep -c '^ARM ' "$TMP/log") -eq 4 ]]
      pass=$((pass+1))
    done
  done
done
expect_blocked(){
 local st=0
 "$@" > "$TMP/log" 2>&1 || st=$?
 [[ "$st" -eq 23 ]]
 grep -q '^BLOCKED:' "$TMP/log"
 if grep -q '^ARM ' "$TMP/log"; then return 1; fi
 blocked=$((blocked+1))
}
for invalid in 'nan .125 .125 .375 .25 .1' '0.125 .125 .125 .375 0 .1' '0.125 .125 .125 .375 .25 0' '0.125 .125 .125 .375 .25 1' '0.125 .125 .25 .375 .25 .1' '0.125 .125 .125 .125 .25 .1' '0.125 1 .125 .375 .25 .1' '0.125 .125 .125 .375 .25 .1 trailing' '0.125 .125 .125 .375 .25'; do
 printf '%s\n' "$invalid" > "$TMP/invalid"
 expect_blocked "$BIN" --hotel-feedback "$PNV" "$TMP/invalid"
done
printf '0.125 0.125 0.125 0.375 0.25 0.1\n' > "$TMP/good"
cp "$PNV" "$TMP/tamper"; printf '\n' >> "$TMP/tamper"
expect_blocked "$BIN" --hotel-feedback "$TMP/tamper" "$TMP/good"
sed 's/phase_history.baker/phase_history.invalid/' "$PNV" > "$TMP/wrong"
expect_blocked "$BIN" --hotel-feedback "$TMP/wrong" "$TMP/good"
head -c 50 "$PNV" > "$TMP/truncated"
expect_blocked "$BIN" --hotel-feedback "$TMP/truncated" "$TMP/good"
printf 'NATIVE_HOTEL_FIXTURES=%d/%d PASS; GRAPH_ASSERTIONS=%d; TRANSITIONS=%d; NEGATIVE=%d/%d PASS\n' "$pass" "$pass" "$((pass*4))" "$((pass*128))" "$blocked" "$blocked"
