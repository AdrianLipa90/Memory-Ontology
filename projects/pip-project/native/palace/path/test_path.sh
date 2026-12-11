#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B=./pnv-avx2-path; G=PIP_HILBERT_PALACE_PATH_V0_1.pnv
STORE=$(realpath "$1")
fixture(){ as -o "$T/f.o" "$1"; objcopy -O binary -j .data "$T/f.o" "$2"; }
run(){ "$B" --palace-path "$G" "$1"; }
# Reuse same serial Hotel snapshot format, with a separately supplied integer/loop suffix.
make_scene(){ local s=$1 start=$2 gauge=$3; awk -v s="$s" -v start="$start" -v gauge="$gauge" 'BEGIN{print ".section .data";printf ".quad 5,4,%d\n.double .1,.25\n.quad 404,9001\n",start;for(i=0;i<5;i++){print (i==0?".quad -1,-1,0,1,0,101,1,0":i==1?".quad 0,1,1,-1,2,202,2,0":i==2?".quad 1,2,2,1,4,101,3,4":i==3?".quad 2,3,3,-1,6,303,2,1":".quad 3,4,4,1,8,101,3,2");for(j=0;j<36;j++){v=1.7*sin(.31*j+.17*s+.6*i)+.9*cos(.49*j+.13*s-.8*i)+.4*sin(.11*s*j*i)+gauge*(.8*i+cos(.8*j));printf ".double %.17g\n",v}}}' > "$T/scene.S"; fixture "$T/scene.S" "$T/scene.bin"; }
query(){ printf '.section .data\n.quad %s,%s,%s\n' "$1" "$2" "$3" > "$T/suffix.S"; fixture "$T/suffix.S" "$T/suffix.bin"; cat "$T/scene.bin" "$T/suffix.bin" > "$T/query.bin"; }
check_loop(){ awk -v start="$1" -v dir="$2" 'FNR==NR{if($1==".double"&&$2!~/,/){p[n++]=$2}next} /^START=/{s=$0;sub(/^.*LOOP=\(/,"",s);sub(/\).*$/,"",s);split(s,z,",");found=1} /^EDGE /{if($2!=cur&&edges)bad=1;cur=$3;edges++} END{if(n!=180||!found||bad||edges!=5-start||cur!=start)exit 1;x=1;y=0;i=start;do{k=i+dir;if(k<start)k=4;if(k>4)k=start;a=0;b=0;for(j=0;j<36;j++){d=p[36*k+j]-p[36*i+j];a+=cos(d)/36;b+=sin(d)/36}m=sqrt(a*a+b*b);a/=m;b/=m;u=x*a-y*b;y=x*b+y*a;x=u;i=k}while(i!=start);if((x-z[1])^2+(y-z[2])^2>1e-23)exit 1}' "$T/scene.S" "$T/out"; }
phase(){ sed -n 's/.*BERRY=//p' "$1"; }
check_collatz(){ awk -v seed="$1" -v steps="$2" 'BEGIN{x=seed} /^STEP /{split($3,a,"=");split($4,b,"=");split($5,c,"=");split($6,d,"=");if($2!=n||a[2]!=x||b[2]!=x%2||c[2]!=(x%2?3*x+1:0)||d[2]!=(x%2?(3*x+1)/2:x/2))bad=1;x=d[2];n++} /^COLLATZ /{split($2,a,"=");split($3,b,"=");split($4,c,"=");split($5,d,"=");end=b[2];if(a[2]!=seed||c[2]!=steps||d[2]!=seed)bad=1;found=1}END{if(bad||!found||n!=steps||x!=end)exit 1}' "$T/out"; }
loops=0; gauge=0; reversal=0; nonzero=0; histories=0; transitions=0; neg=0
for seed in $(seq 1 24); do
 start=$((seed%3)); make_scene "$seed" "$start" 0
 for dir in 1 -1; do
  query "$seed" 32 "$dir"; sum=$(sha256sum "$T/query.bin"); run "$T/query.bin" > "$T/out"; check_loop "$start" "$dir"; check_collatz "$seed" 32; [[ "$sum" == "$(sha256sum "$T/query.bin")" ]]; cp "$T/out" "$T/dir$dir"; loops=$((loops+1)); histories=$((histories+1)); transitions=$((transitions+32))
 done
 a=$(phase "$T/dir1"); b=$(phase "$T/dir-1"); awk -v a="$a" -v b="$b" 'BEGIN{if((a+b)^2>1e-22)exit 1}'; reversal=$((reversal+1))
 if awk -v a="$a" 'BEGIN{exit !(a*a>1e-8)}'; then nonzero=$((nonzero+1)); fi
 make_scene "$seed" "$start" 1; query "$seed" 32 1; run "$T/query.bin" > "$T/out"; check_loop "$start" 1; c=$(phase "$T/out"); awk -v a="$a" -v c="$c" 'BEGIN{if((a-c)^2>1e-22)exit 1}'; gauge=$((gauge+1)); loops=$((loops+1))
done
[[ $nonzero -gt 0 ]]
make_scene 1 0 0
for seed in $(seq 1 256); do
 steps=$((seed%65)); query "$seed" "$steps" 1; run "$T/query.bin" > "$T/out"; check_collatz "$seed" "$steps"; histories=$((histories+1)); transitions=$((transitions+steps))
done
# Collision retains distinct sources and odd intermediate; same destination.
for seed in 3 10; do query "$seed" 1 1; run "$T/query.bin" > "$T/c$seed"; done
grep -Fxq 'STEP 0 SOURCE=3 PARITY=1 INTERMEDIATE=10 TARGET=5' "$T/c3"
grep -Fxq 'STEP 0 SOURCE=10 PARITY=0 INTERMEDIATE=0 TARGET=5' "$T/c10"
# Exact unsigned boundary: max even accepted, odd overflow rejected.
query 18446744073709551614 1 1; run "$T/query.bin" > "$T/out"; grep -Fxq 'STEP 0 SOURCE=18446744073709551614 PARITY=0 INTERMEDIATE=0 TARGET=9223372036854775807' "$T/out"
block(){ local st=0; "$@" > "$T/badout" 2>&1 || st=$?; [[ $st == 23 ]]; [[ $(wc -l < "$T/badout") == 1 ]]; grep -q '^BLOCKED:' "$T/badout"; neg=$((neg+1)); }
for spec in '0 1 1' '3 65 1' '3 1 0' '18446744073709551615 1 1'; do read -r seed steps dir <<< "$spec"; query "$seed" "$steps" "$dir"; block "$B" --palace-path "$G" "$T/query.bin"; done
query 3 2 1; cp "$T/query.bin" "$T/good"; head -c 100 "$T/good" > "$T/short"; block "$B" --palace-path "$G" "$T/short"
cp "$G" "$T/wrong.pnv"; echo >> "$T/wrong.pnv"; block "$B" --palace-path "$T/wrong.pnv" "$T/good"
for expr in 's/\.quad 5,4,0/.quad 5,4,3/' 's/\.quad 0,1,1,-1,2/.quad 9,1,1,-1,2/' 's/\.quad 5,4,0/.quad 5,3,0/' 's/\.quad 0,1,1,-1,2/.quad 0,1,1,1,2/'; do sed "$expr" "$T/scene.S" > "$T/bad.S"; fixture "$T/bad.S" "$T/bad.bin"; cat "$T/bad.bin" "$T/suffix.bin" > "$T/badquery"; block "$B" --palace-path "$G" "$T/badquery"; done
# Exact half-zero/half-pi fixture -> adjacent overlap numerically ~6e-17; undefined phase.
awk 'BEGIN{i=0;j=0} /^\.quad -1,-1,0,1,0,101/{i=1;j=0} /^\.quad 0,1,1,-1,2,202/{i=2;j=0} /^\.quad 1,2,2,1,4,101/{i=3} /^\.double /&&i>0&&i<3 {if(i==1)print ".double 0";else print (j<18?".double 0":".double 3.141592653589793");j++;next}{print}' "$T/scene.S" > "$T/orth.S"; fixture "$T/orth.S" "$T/orth.bin"; cat "$T/orth.bin" "$T/suffix.bin" > "$T/orthquery"; block "$B" --palace-path "$G" "$T/orthquery"
# Use unchanged PNStore fixture adapter from prior stage; compare full path output after process reopen.
query 27 64 1; run "$T/query.bin" > "$T/direct"
"$STORE" init "$T/store.img"
for i in 0 1 2 3 4; do dd if="$T/scene.bin" of="$T/row" bs=1 skip=$((56+352*i)) count=352 status=none; "$STORE" append "$T/store.img" "$T/row"; done
"$STORE" restore "$T/store.img" > "$T/restored"; { head -c 56 "$T/scene.bin"; cat "$T/restored" "$T/suffix.bin"; } > "$T/recovered"
cmp "$T/recovered" "$T/query.bin"; run "$T/recovered" > "$T/replay"; cmp "$T/direct" "$T/replay"
printf 'PATH_LOOPS=%d PASS; NONZERO_SEEDS=%d; ORIENTATION=%d PASS; GAUGE=%d PASS; COLLATZ_HISTORIES=%d PASS; COLLATZ_STEPS=%d; COLLISION=PASS; UINT64=PASS; PNSTORE_REPLAY=PASS; NEGATIVE=%d PASS\n' "$loops" "$nonzero" "$reversal" "$gauge" "$histories" "$transitions" "$neg"
