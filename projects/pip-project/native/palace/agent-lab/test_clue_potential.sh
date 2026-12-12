#!/bin/bash
set -euo pipefail
D=$(cd -- "$(dirname -- "$0")" && pwd -P)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
cd "$W"; M="$D/agent_memory"
"$M" init
H=$(printf fixture | sha256sum | cut -d' ' -f1)
"$M" append 1 path a-pnterm 1 "$H"
"$M" append 2 path b-direct 0 "$H"
cp agent-observations.pns before.pns
check(){ local expected=$1; shift; "$M" foresight "$@" | grep -F "$expected"; }
A=(path 50 10 40 80 10 5 1 50 70 10 5 1)
check 'PROPOSE_EVIDENCE_CHECK ROUTE=none GUIDE=b-direct' "${A[@]}"
check 'CLUE_MATCH=1 POTENTIAL=-20,0 PROBE=a-pnterm' "${A[@]}" path 100 0 100
check 'CLUE_MATCH=1 POTENTIAL=0,-20 PROBE=b-direct' "${A[@]}" path 0 100 100
check 'CLUE_MATCH=1 POTENTIAL=0,0 PROBE=none' "${A[@]}" path 100 0 0
check 'CLUE_MATCH=0 POTENTIAL=0,0 PROBE=none' "${A[@]}" orbit 100 0 100
check 'CLUE_MATCH=1 POTENTIAL=10,-10 PROBE=b-direct' "${A[@]}" path -100 100 50
check 'PROPOSE_ROUTE ROUTE=b-direct' path 50 10 70 80 10 11 1 30 40 10 5 1 path 100 -100 100
check 'PROBE=none' path 50 10 70 80 10 11 1 30 40 10 5 1 path 100 -100 100
check 'PROPOSE_ROUTE ROUTE=a-pnterm' path 50 10 70 80 10 5 1 30 40 10 5 1 path -100 100 100
check 'HOLD ROUTE=none' path 50 10 70 80 10 - 1 30 40 10 5 0 path 100 100 100
if "$M" foresight "${A[@]}" path 101 0 100; then exit 1; fi
if "$M" foresight "${A[@]}" path 100 0 101; then exit 1; fi
cmp before.pns agent-observations.pns
"$M" guide path | grep -F 'ROUTE=b-direct'
printf 'CLUE_POTENTIAL=PASS cases=12 MEMORY_UNCHANGED=PASS GUIDE_UNCHANGED=PASS\n'
