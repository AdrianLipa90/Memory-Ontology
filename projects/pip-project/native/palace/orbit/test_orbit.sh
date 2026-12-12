#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
B=./pnv-avx2-orbit; G=PIP_HILBERT_PALACE_ORBIT_V0_1.pnv; P=PIP_HILBERT_PALACE_36D_V0_1.pnv
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fixture(){ as -o "$T/f.o" "$1"; objcopy -O binary -j .data "$T/f.o" "$2"; }
params(){ printf '.section .data\n.double 1,0,0,1,1,%s,.5\n.quad %s,%s\n' "$1" "$2" "$3" > "$T/params.S"; fixture "$T/params.S" "$T/params.bin"; }
scene(){ sed -e "s/\.quad 5,4,0/.quad 5,4,$1/" -e "s/\.double .1,.25/.double $2,.25/" orbit_fixture.S > "$T/scene.S"; fixture "$T/scene.S" "$T/scene.bin"; }
run(){ "$B" --palace-orbit "$G" "$P" "$T/scene.bin" "$T/params.bin"; }
check(){ awk -v dt="$1" -v steps="$2" -v verified="$3" '
function abs(x){return x<0?-x:x} function val(s){sub(/^[^=]*=/,"",s);return s+0} function near(a,b,t){if(abs(a-b)>t)bad=1}
/^LANE 0 /{alpha=$3}/^LANE 18 /{beta=$3}
/^ORBIT DELTA=/{delta=val($2);dm=val($3);kvy=val($4);e0=val($5);e1=val($6);j1=val($7);o++}
/^KEPLER /{X=val($2);Y=val($3);VX=val($4);VY=val($5);E=val($6);J=val($7);k++}
END{if(o!=1||k!=1)exit 1;d=beta-alpha;v=1-verified*.5*d/2;near(delta,d,1e-14);near(dm,-d/2,1e-14);near(kvy,v,1e-14);near(e0,-.5,1e-14);near(e1,v*v/2-1,1e-14);near(j1,v,1e-14);x=1;y=0;vx=0;vy=v;for(i=0;i<steps;i++){r=sqrt(x*x+y*y);vx-=dt*x/(2*r*r*r);vy-=dt*y/(2*r*r*r);x+=dt*vx;y+=dt*vy;r=sqrt(x*x+y*y);vx-=dt*x/(2*r*r*r);vy-=dt*y/(2*r*r*r)}near(X,x,3e-11);near(Y,y,3e-11);near(VX,vx,3e-11);near(VY,vy,3e-11);near(E,(vx*vx+vy*vy)/2-1/r,3e-11);near(J,x*vy-y*vx,3e-11);near(J,j1,3e-11);if(bad)exit 1}' "$T/out"; }
pass=0;neg=0
for target in 0 2; do
 for gain in 0 .1 .2; do
  for verified in 0 1; do
   for pair in '.004 1000' '.002 2000' '.001 4000'; do
    read -r dt n <<< "$pair"; scene "$target" "$gain"; params "$dt" "$n" "$verified"; sum=$(sha256sum "$T/scene.bin"); run > "$T/out"; check "$dt" "$n" "$verified"; [[ "$sum" == "$(sha256sum "$T/scene.bin")" ]]; grep -Fxq 'ORBIT_PROPOSAL_ONLY WRITE=NONE' "$T/out"; cp "$T/out" "$T/out.$target.$gain.$verified.$dt"; pass=$((pass+1))
   done
  done
 done
done
# Memory-only intervention and controls on the whole orbital outcome, not just phase.
for dt in .004 .002 .001; do
 for verified in 0 1; do cmp <(grep '^KEPLER' "$T/out.0.0.$verified.$dt") <(grep '^KEPLER' "$T/out.2.0.$verified.$dt"); done
 for gain in .1 .2; do
  cmp <(grep '^KEPLER' "$T/out.0.$gain.0.$dt") <(grep '^KEPLER' "$T/out.2.$gain.0.$dt")
  if cmp -s <(grep '^KEPLER' "$T/out.0.$gain.1.$dt") <(grep '^KEPLER' "$T/out.2.$gain.1.$dt"); then exit 1; fi
 done
done
# Velocity-Verlet second-order refinement against the finest tested trajectory.
for target in 0 2; do
 for gain in .1 .2; do
  awk '/^KEPLER/{n++;for(i=2;i<=5;i++){split($i,a,"=");p[n,i]=a[2]}}END{for(i=2;i<=5;i++){e1+=(p[1,i]-p[3,i])^2;e2+=(p[2,i]-p[3,i])^2}if(e2<=0||e1/e2<16)exit 1}' "$T/out.$target.$gain.1..004" "$T/out.$target.$gain.1..002" "$T/out.$target.$gain.1..001"
 done
done
block(){ local st=0; "$@" > "$T/bad" 2>&1 || st=$?; [[ $st == 23 ]]; ! grep -q '^KEPLER ' "$T/bad"; neg=$((neg+1)); }
scene 0 .1; params .001 4000 1
cp "$G" "$T/bad.pnv"; echo >> "$T/bad.pnv"; block "$B" --palace-orbit "$T/bad.pnv" "$P" "$T/scene.bin" "$T/params.bin"
for spec in '0 4000 1' '.001 200001 1' '.001 4000 2'; do read -r dt n v <<< "$spec"; params "$dt" "$n" "$v"; block "$B" --palace-orbit "$G" "$P" "$T/scene.bin" "$T/params.bin"; done
params .001 4000 1; head -c 71 "$T/params.bin" > "$T/short"; block "$B" --palace-orbit "$G" "$P" "$T/scene.bin" "$T/short"
fixture palace_fixture.S "$T/nonsector.bin"; block "$B" --palace-orbit "$G" "$P" "$T/nonsector.bin" "$T/params.bin"
sed 's/\.double .9$/.double -0.9/' orbit_fixture.S > "$T/negative.S"; fixture "$T/negative.S" "$T/negative.bin"; block "$B" --palace-orbit "$G" "$P" "$T/negative.bin" "$T/params.bin"
# Use original PNStore adapter on synthetic exact sector rows; no production ADMIT.
STORE=$(realpath "$1")
scene 0 .1; params .001 4000 1; run > "$T/direct"
"$STORE" init "$T/store.img"
for i in 0 1 2 3 4; do dd if="$T/scene.bin" of="$T/row" bs=1 skip=$((56+352*i)) count=352 status=none; "$STORE" append "$T/store.img" "$T/row"; done
"$STORE" restore "$T/store.img" > "$T/rows"
{ head -c 56 "$T/scene.bin"; cat "$T/rows"; } > "$T/recovered"
cmp "$T/scene.bin" "$T/recovered"
"$B" --palace-orbit "$G" "$P" "$T/recovered" "$T/params.bin" > "$T/replay"
cmp "$T/direct" "$T/replay"
printf 'ORBIT_PNSTORE_REPLAY=PASS\n'
printf 'ORBIT_CASES=%d PASS; MEMORY_EFFECT=6 PASS; GAIN_ZERO=6 PASS; EVENT_UNVERIFIED=6 PASS; REFINEMENT=4 PASS; NEGATIVE=%d PASS\n' "$pass" "$neg"
