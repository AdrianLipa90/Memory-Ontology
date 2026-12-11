#!/bin/bash
set -euo pipefail
export LC_ALL=C
umask 077
D=$(cd -- "$(dirname -- "$0")" && pwd -P)
ZIP=$(realpath "$1")
W=$(mktemp -d "$D/lab.XXXXXX")
trap 'printf "EVIDENCE_DIR=%s\n" "$W"' EXIT
mkdir "$W/pkg" "$W/memory"
unzip -q "$ZIP" -d "$W/pkg"
P="$W/pkg/server/native"; M="$D/agent_memory"
jq -e '.name=="pnaml-mobile-account" and .version=="1.5.18"' "$W/pkg/plugin.json" >/dev/null
(cd "$P"; sha256sum -c --quiet SOURCE_SHA256SUMS; sha256sum -c --quiet NATIVE_BINARY_SHA256SUMS; sha256sum -c --quiet pnterm/STATIC_SHA256SUMS)
cd "$W/memory"
"$M" init
# Actual commands. No live state, no external host, no arbitrary dispatch.
run(){ local route=$1 op=$2 log=$3 rc=0
 if [[ $route == a-pnterm ]]; then printf 'rdssg.%s\n' "$op" | timeout 45 bash "$P/run_pnterm.sh" > "$log" 2>&1 || rc=$?; if [[ $rc == 0 ]] && ! grep -Eq "PNTERM_DIAG_RESULT .* op=$op exit=0 " "$log"; then rc=74; fi
 else timeout 45 bash "$P/run_native.sh" "$op" > "$log" 2>&1 || rc=$?; fi
 printf 'OBSERVED route=%s operation=%s exit=%d evidence=%s\n' "$route" "$op" "$rc" "$(sha256sum "$log" | cut -d' ' -f1)"
 LAST_RC=$rc; LAST_DIGEST=$(sha256sum "$log" | cut -d' ' -f1)
}
select_route(){ local line; line=$("$M" guide "$@"); printf "%s\n" "$line" >&2; printf "%s\n" "${line#ROUTE=}" | cut -d" " -f1; }
# Establish actual healthy PNTERM beforehand; then fault injection in private copy only.
run a-pnterm path healthy.log; [[ $LAST_RC == 0 ]]
mv "$P/pnterm-native" "$P/pnterm-native.disabled"
# Matched active environment and request from this point.
R=$(select_route path); [[ $R == a-pnterm ]]; run "$R" path baseline.log; [[ $LAST_RC != 0 ]]; "$M" append 1 path "$R" "$LAST_RC" "$LAST_DIGEST"; FAIL_RC=$LAST_RC; FAIL_HASH=$LAST_DIGEST
run b-direct path correction.log; [[ $LAST_RC == 0 ]]; "$M" append 2 path b-direct "$LAST_RC" "$LAST_DIGEST"
# Archive-only and causal intervention: exact same committed bytes, weights disabled.
cp agent-observations.pns before.pns
R=$(select_route path archive-only); [[ $R == a-pnterm ]]; run "$R" path archive_only.log; [[ $LAST_RC != 0 ]]
# New independent process reconstructs weights from PNStore; no recall text passed.
sleep 1
R=$(select_route path); [[ $R == b-direct ]]; run "$R" path guided.log; [[ $LAST_RC == 0 ]]; cmp correction.log guided.log
# Another mechanism/scope must not be silently corrected by this exact scoped event.
[[ $(select_route orbit) == a-pnterm ]]
cmp before.pns agent-observations.pns
"$M" append 1 path a-pnterm "$FAIL_RC" "$FAIL_HASH" | grep -Fx ALREADY_COMMITTED
cmp before.pns agent-observations.pns
if "$M" append 1 path b-direct 0 "$FAIL_HASH"; then exit 1; fi
cmp before.pns agent-observations.pns
# Restore healthy environment; independently verify PNTERM remains usable.
mv "$P/pnterm-native.disabled" "$P/pnterm-native"
run a-pnterm orbit recovered.log; [[ $LAST_RC == 0 ]]
printf 'EMPIRICAL=PASS BASELINE_FAIL=1 ARCHIVE_ONLY_FAIL=1 GUIDE_SUCCESS=1 RESTART=PASS SAME_RECEIPT=PASS SCOPE=PASS REPLAY=PASS CONFLICT=PASS IMMUTABLE=PASS\n'
