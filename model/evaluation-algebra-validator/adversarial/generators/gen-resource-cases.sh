#!/bin/sh
# shellcheck shell=sh
set -eu
mode=${1:?cases or edges required}
awk -v mode="$mode" '
function emit(id,edge,src,dst) {if (mode=="edges") print id "\t" sprintf("e%02d",edge) "\t" src "\t" dst}
BEGIN {
  for (k=7; k<=9; k++) {
    id="r-path-" k; if(mode=="cases") print id "\t8"; for(i=1;i<=k;i++)emit(id,i,"p" i-1,"p" i)
    id="r-cycle-" k; if(mode=="cases") print id "\t8"; for(i=1;i<k;i++)emit(id,i,"c" i-1,"c" i); emit(id,k,"c" k-1,"c0")
    id="r-diamond-tail-" k; if(mode=="cases") print id "\t8"; emit(id,1,"d0","d1");emit(id,2,"d0","d2");emit(id,3,"d1","d3");emit(id,4,"d2","d3");for(i=5;i<=k;i++)emit(id,i,"d" i-2,"d" i-1)
    id="r-two-path-" k; if(mode=="cases") print id "\t8"; m=int(k/2);for(i=1;i<=m;i++)emit(id,i,"a" i-1,"a" i);for(i=m+1;i<=k;i++){j=i-m;emit(id,i,"b" j-1,"b" j)}
  }
  if(mode!="cases"&&mode!="edges")exit 64
}' | LC_ALL=C sort
