#!/bin/sh
# shellcheck shell=sh
set -eu
input=${1:?closure result required}
awk -F '\t' '
function inverse(x,p, i){for(i=1;i<=3;i++)if(substr(p,i,1)==x)return substr("abc",i,1);return "?"}
$2=="relation"{rel[$1 SUBSEP $3 SUBSEP $4]=1;count[$1]++}
$2=="status"{status[$1]=$4;cases++}
END{
 if(cases!=575)exit 1
 for(id in status){if(status[id]!="complete")exit 1
  base=substr(id,1,4)
  if(id==base)continue
  if(substr(id,5,2)=="-p"){p=substr(id,7);for(k in rel){split(k,x,SUBSEP);if(x[1]==id&&!rel[base SUBSEP inverse(x[2],p) SUBSEP inverse(x[3],p)])exit 1}}
  else {for(k in rel){split(k,x,SUBSEP);if(x[1]==id&&!rel[base SUBSEP x[2] SUBSEP x[3]])exit 1}}
  if(count[id]+0!=count[base]+0)exit 1
 }
}' "$input"
