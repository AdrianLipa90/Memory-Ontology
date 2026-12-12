#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
B=./pnv-avx2-orbit; G=PIP_HILBERT_PALACE_ORBIT_V0_1.pnv; P=PIP_HILBERT_PALACE_36D_V0_1.pnv
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fixture(){ as -o "$T/f.o" "$1"; objcopy -O binary -j .data "$T/f.o" "$2"; }
pass=0; refinement=0
for target in 0 2; do
 for gain in 0 .1 .2; do
  for verified in 0 1; do
   sed -e "s/\.quad 5,4,0/.quad 5,4,$target/" -e "s/\.double .1,.25/.double $gain,.25/" orbit_fixture.S > "$T/scene.S"; fixture "$T/scene.S" "$T/scene.bin"
   # Independent analytic calculation from fixture phase blocks, not executor output.
   read -r period v <<< "$(awk -v target="$target" -v eta="$gain" -v verified="$verified" 'BEGIN{pi=atan2(0,-1);kap=log(2)/(24*pi);a=.25;b=.9;A=(target==0?.1:.6);B=(target==0?.5:1.4);d=a-A;e=b-B;re=(cos(d)+cos(e))/2;im=(sin(d)+sin(e))/2;r=re*re+im*im;f=eta*2*kap/(r+.25);a-=f*(re*sin(d)-im*cos(d));b-=f*(re*sin(e)-im*cos(e));v=1-verified*.5*(b-a)/2;E=v*v/2-1;axis=-1/(2*E);printf "%.17g %.17g\n",2*pi*axis*sqrt(axis),v}')"
   : > "$T/errors"
   for n in 1024 2048 4096; do
    dt=$(awk -v T="$period" -v n="$n" 'BEGIN{printf "%.17g",T/n}')
    printf '.section .data\n.double 1,0,0,1,1,%s,.5\n.quad %s,%s\n' "$dt" "$n" "$verified" > "$T/params.S"; fixture "$T/params.S" "$T/params.bin"
    "$B" --palace-orbit "$G" "$P" "$T/scene.bin" "$T/params.bin" > "$T/out"
    awk -v v="$v" 'function val(s){sub(/^[^=]*=/,"",s);return s+0} /^KEPLER /{x=val($2);y=val($3);vx=val($4);vy=val($5);n++;e=sqrt((x-1)^2+y*y+vx*vx+(vy-v)^2)} END{if(n!=1||e>0.005)exit 1;printf "%.17g\n",e}' "$T/out" >> "$T/errors"
    grep -Fxq 'ORBIT_PROPOSAL_ONLY WRITE=NONE' "$T/out"
    pass=$((pass+1))
   done
   awk 'NR==1{a=$1}NR==2{b=$1}NR==3{c=$1}END{if(NR!=3||c<=0||a/b<3.5||b/c<3.5)exit 1}' "$T/errors"
   refinement=$((refinement+1))
   printf 'RETURN target=%s gain=%s verified=%s period=%s errors=%s\n' "$target" "$gain" "$verified" "$period" "$(paste -sd, "$T/errors")"
  done
 done
done
printf 'KEPLER_RETURN_CASES=%d PASS; SECOND_ORDER_GROUPS=%d PASS\n' "$pass" "$refinement"
