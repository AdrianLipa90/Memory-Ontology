#!/bin/bash
set -euo pipefail
export LC_ALL=C
umask 077
D=$(cd -- "$(dirname -- "$0")" && pwd -P)
ZIP=$(realpath "$1")
W=$(mktemp -d "$D/review.XXXXXX")
trap 'printf "EVIDENCE_DIR=%s\n" "$W"' EXIT
mkdir "$W/pkg" "$W/memory"
unzip -q "$ZIP" -d "$W/pkg"
P="$W/pkg/server/native"; M="$D/agent_memory"
(cd "$P"; sha256sum -c --quiet SOURCE_SHA256SUMS; sha256sum -c --quiet NATIVE_BINARY_SHA256SUMS; sha256sum -c --quiet pnterm/STATIC_SHA256SUMS)
cd "$W/memory"
"$M" init
run(){ local route=$1 file=$2 rc=0; if [[ $route == a-pnterm ]]; then printf 'rdssg.path\n' | timeout 45 bash "$P/run_pnterm.sh" > "$file" 2>&1 || rc=$?; if [[ $rc == 0 ]] && ! grep -Eq 'PNTERM_DIAG_RESULT .* op=path exit=0 ' "$file"; then rc=74; fi; else timeout 45 bash "$P/run_native.sh" path > "$file" 2>&1 || rc=$?; fi; LAST_RC=$rc; LAST_HASH=$(sha256sum "$file" | cut -d' ' -f1); printf 'OBSERVED route=%s exit=%s sha=%s\n' "$route" "$rc" "$LAST_HASH"; }
check(){ local expected=$1; shift; "$M" review "$@" | tee -a decisions.log | grep -F "$expected"; }
mv "$P/pnterm-native" "$P/pnterm-native.disabled"
run a-pnterm fail.log; [[ $LAST_RC != 0 ]]; "$M" append 1 path a-pnterm "$LAST_RC" "$LAST_HASH"
run b-direct direct.log; [[ $LAST_RC == 0 ]]; "$M" append 2 path b-direct "$LAST_RC" "$LAST_HASH"
cp agent-observations.pns before.pns
check 'WISDOM=KEEP_GUIDE GUIDE=b-direct CANDIDATE=none' path none safe
check 'WISDOM=HOLD_PROBE GUIDE=b-direct CANDIDATE=a-pnterm' path changed unsafe
check 'WISDOM=PROPOSE_PROBE GUIDE=b-direct CANDIDATE=a-pnterm' path changed safe
check 'WISDOM=PROPOSE_PROBE GUIDE=b-direct CANDIDATE=a-pnterm' path stale safe
check 'WISDOM=PROPOSE_PROBE GUIDE=b-direct CANDIDATE=a-pnterm' path conflict safe
check 'WISDOM=KEEP_GUIDE GUIDE=a-pnterm CANDIDATE=none' orbit changed safe
if "$M" review path invented safe; then exit 1; fi
cmp before.pns agent-observations.pns
# False clue: same failed route remains failed; proposal itself has not changed memory.
run a-pnterm false-clue.log; [[ $LAST_RC != 0 ]]; cmp before.pns agent-observations.pns
mv "$P/pnterm-native.disabled" "$P/pnterm-native"
for id in 3 4; do
 check 'WISDOM=PROPOSE_PROBE GUIDE=b-direct CANDIDATE=a-pnterm' path changed safe
 run a-pnterm "repair-$id.log"; [[ $LAST_RC == 0 ]]; "$M" append "$id" path a-pnterm "$LAST_RC" "$LAST_HASH"
done
"$M" guide path | grep -F 'ROUTE=a-pnterm'
check 'WISDOM=KEEP_GUIDE GUIDE=a-pnterm CANDIDATE=none' path changed safe
# Equal signed counts must select the same lexical tie winner even after cancellation.
mkdir parity; cd parity
"$M" init
for id in 1 2 3 4 5 6 7; do "$M" append "$id" path a-pnterm 0 "$LAST_HASH"; done
for id in 8 9 10 11 12 13; do "$M" append "$id" path a-pnterm 1 "$LAST_HASH"; done
"$M" append 14 path b-direct 0 "$LAST_HASH"
"$M" guide path | grep -F 'ROUTE=a-pnterm'
"$M" review path changed safe | grep -F 'GUIDE=a-pnterm'
printf 'REVIEW=PASS CLUE_ONLY_NO_WRITE=PASS UNSAFE_HOLD=PASS SCOPE=PASS FALSE_CLUE=PASS RECOVERY=PASS RESTART=PASS TIE_PARITY=PASS\n'
