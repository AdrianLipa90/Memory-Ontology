#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B=./pnv-avx2-palace; G=PIP_HILBERT_PALACE_36D_V0_1.pnv
fixture(){ as -o "$T/f.o" "$1"; objcopy -O binary -j .data "$T/f.o" "$2"; }
run(){ "$B" --palace36 "$G" "$1"; }
# Distinct phase on every lane, deterministic independent fixtures.
make_scene(){ local seed=$1 target=$2 eta=$3 gauge=$4; awk -v s="$seed" -v target="$target" -v eta="$eta" -v gauge="$gauge" 'BEGIN{print ".section .data";printf ".quad 5,4,%d\n.double %.17g,.25\n.quad 404,9001\n",target,eta; for(i=0;i<5;i++){print (i==0?".quad -1,-1,0,1,0,101,1,0":i==1?".quad 0,1,1,-1,2,202,2,0":i==2?".quad 1,2,2,1,4,101,3,4":i==3?".quad 2,3,3,-1,6,303,2,1":".quad 3,4,4,1,8,101,3,2"); for(j=0;j<36;j++){v=.8*sin(.31*j+.17*s+.6*i)+.3*cos(.49*j+.13*s-.8*i)+gauge*cos(.8*j);printf ".double %.17g\n",v}}}' > "$T/scene.S"; fixture "$T/scene.S" "$T/scene.bin"; }
# independent scalar reference from exact decimal assembly input; check all 36 lanes.
check(){ awk -v target="$1" -v eta="$2" 'BEGIN{k=log(2)/(24*atan2(0,-1));eps=.25} FNR==NR{if($1==".double"&&$2!~/,/){p[n++]=$2}next} /^LANE/{actual[$2]=$3;c++} END{if(n!=180||c!=36)exit 1;for(j=0;j<36;j++){d=p[144+j]-p[36*target+j];re+=cos(d)/36;im+=sin(d)/36}r=re*re+im*im;for(j=0;j<36;j++){d=p[144+j]-p[36*target+j];want=p[144+j]-eta*2*k*(re*sin(d)-im*cos(d))/(r+eps);e=actual[j]-want;if(e<0)e=-e;if(e>2e-13)exit 1;sum+=actual[j]-p[144+j]}if(sum>2e-13||sum< -2e-13)exit 1}' "$T/scene.S" "$T/out"; }
pass=0; lane=0
for seed in $(seq 1 16); do
 for target in 0 2; do
  for eta in 0 .1 .2; do
   make_scene "$seed" "$target" "$eta" 0; before=$(sha256sum "$T/scene.bin"); run "$T/scene.bin" > "$T/out"; check "$target" "$eta"; [[ "$before" == "$(sha256sum "$T/scene.bin")" ]]; grep -Fxq 'PROPOSAL_ONLY WRITE=NONE' "$T/out"; pass=$((pass+1)); lane=$((lane+36));
   cp "$T/out" "$T/out.$target.$eta"
  done
 done
 cmp <(grep '^LANE' "$T/out.0.0") <(grep '^LANE' "$T/out.2.0")
 if cmp -s <(grep '^LANE' "$T/out.0..1") <(grep '^LANE' "$T/out.2..1"); then exit 1; fi
 # Shared coordinate change leaves relation and step displacement invariant.
 make_scene "$seed" 0 .1 1; run "$T/scene.bin" > "$T/out"; check 0 .1
 awk 'FNR==NR{if($1=="LANE")a[$2]=$3;next}$1=="LANE"{e=$3-a[$2]-cos(.8*$2);if(e>2e-13||e< -2e-13)exit 1;n++}END{if(n!=36)exit 1}' "$T/out.0..1" "$T/out"
 pass=$((pass+1)); lane=$((lane+36))
done
# Same occurrence => R=1, unchanged 36 lanes; equal object != same occurrence.
make_scene 1 4 .1 0; run "$T/scene.bin" > "$T/out"; check 4 .1; grep -Fq 'DISTANCE=0/1' "$T/out"; pass=$((pass+1)); lane=$((lane+36))
# Negative fixtures.
neg=0
block(){ local st=0; "$@" > "$T/bad.out" 2>&1 || st=$?; [[ $st == 23 ]]; grep -q '^BLOCKED:' "$T/bad.out"; [[ $(wc -l < "$T/bad.out") == 1 ]]; neg=$((neg+1)); }
for expr in 's/\.quad 5,4,0/.quad 5,4,5/' 's/\.quad 5,4,0/.quad 5,3,0/' 's/\.quad 5,4,0/.quad 6,5,0/' 's/\.quad 0,1,1,-1,2/.quad 9,1,1,-1,2/' 's/\.quad 0,1,1,-1,2/.quad 0,1,1,1,2/' 's/\.quad -1,-1,0,1,0,101,1,0/.quad -1,-1,0,1,0,101,63,0/' 's/\.quad -1,-1,0,1,0,101,1,0/.quad -1,-1,0,1,0,101,1,2/' 's/\.double .1,.25/.double 10,.25/' 's/\.double .1,.25/.double .1,0/' '0,/\.double .1,.5/s//.quad 0x7ff8000000000000,0/' ; do
 sed "$expr" palace_fixture.S > "$T/bad.S"; fixture "$T/bad.S" "$T/bad.bin"; block "$B" --palace36 "$G" "$T/bad.bin"
done
fixture palace_fixture.S "$T/good"; head -c 200 "$T/good" > "$T/short"; block "$B" --palace36 "$G" "$T/short"
cp "$G" "$T/wrong"; echo >> "$T/wrong"; block "$B" --palace36 "$T/wrong" "$T/good"
printf 'PALACE36_FIXTURES=%d PASS; LANE_COMPARISONS=%d; MATCHED_INTERVENTIONS=16; GAUGE=16; NEGATIVE=%d PASS\n' "$pass" "$lane" "$neg"
