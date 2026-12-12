#!/bin/bash
set -euo pipefail
D=$(cd -- "$(dirname -- "$0")" && pwd -P)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
cd "$W"; M="$D/agent_memory"
"$M" init
# Synthetic history: no real memory claim. GUIDE prefers b-direct.
H=$(printf 'fixture' | sha256sum | cut -d' ' -f1)
"$M" append 1 path a-pnterm 1 "$H"
"$M" append 2 path b-direct 0 "$H"
cp agent-observations.pns before.pns
check(){ local expected=$1; shift; "$M" foresight "$@" | grep -F "$expected"; }
check 'FORESIGHT=PROPOSE_ROUTE ROUTE=a-pnterm GUIDE=b-direct' path 50 10 70 80 10 5 1 30 40 10 5 1
check 'FORESIGHT=PROPOSE_ROUTE ROUTE=b-direct GUIDE=b-direct' path 50 10 70 80 10 11 1 30 40 10 5 1
check 'FORESIGHT=PROPOSE_EVIDENCE_CHECK ROUTE=none' path 50 10 40 80 10 5 1 50 70 10 5 1
check 'FORESIGHT=PROPOSE_ROUTE ROUTE=b-direct GUIDE=b-direct' path 50 10 40 40 0 5 1 40 40 0 5 1
check 'FORESIGHT=PROPOSE_ROUTE ROUTE=a-pnterm GUIDE=a-pnterm' orbit 50 10 40 40 0 5 1 40 40 0 5 1
check 'FORESIGHT=HOLD ROUTE=none' path 50 10 70 80 10 - 1 30 40 10 5 0
check 'NET=UNKNOWN,20:40' path 50 10 70 80 10 - 1 30 40 10 5 0
check 'FORESIGHT=PROPOSE_EVIDENCE_CHECK ROUTE=none' path 50 10 60 60 10 5 1 45 55 10 5 1
check 'FORESIGHT=PROPOSE_ROUTE ROUTE=b-direct' path 50 10 70 80 51 5 1 30 40 10 5 1
check 'FORESIGHT=HOLD ROUTE=none' path 50 10 10 80 10 5 1 5 40 10 5 1
if "$M" foresight path 50 10 80 70 10 5 1 30 40 10 5 1; then exit 1; fi
if "$M" foresight path 50 10 70 80 10 5 2 30 40 10 5 1; then exit 1; fi
cmp before.pns agent-observations.pns
"$M" guide path | grep -F 'ROUTE=b-direct'
"$M" review path changed safe | grep -F 'WISDOM=PROPOSE_PROBE'
printf 'FORESIGHT=PASS cases=12 MEMORY_UNCHANGED=PASS GUIDE_REVIEW=PASS\n'
