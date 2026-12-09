#!/bin/sh
# shellcheck shell=sh
set -eu
cases=${1:?cases required}; edges=${2:?edges required}
awk -F '\t' -v mutant="${MUTANT:-}" '
FNR==NR{caseset[$1]=1;next}
{id[NR]=$1;rule[NR]=$2;dep[NR]=$3;pol[NR]=$4;hasneg[$1]=hasneg[$1]||$4=="negative"}
END{for(c in caseset){for(z in reach)delete reach[z];for(n in id)if(id[n]==c){neg=(pol[n]=="negative");if(mutant=="EV5"&&c=="n-2000"&&rule[n]==dep[n])neg=0;reach[rule[n] SUBSEP dep[n]]=neg}
 changed=1;while(changed){changed=0;for(z in add)delete add[z];for(a in reach){split(a,x,SUBSEP);for(b in reach){split(b,y,SUBSEP);if(x[2]==y[1]){k=x[1] SUBSEP y[2];v=(reach[a]||reach[b]);if(!(k in reach)||v>reach[k]){add[k]=v;changed=1}}}}for(k in add)reach[k]=add[k]}
 bad=0;for(k in reach){split(k,x,SUBSEP);if(x[1]==x[2]&&reach[k])bad=1}if(mutant=="EV7"&&hasneg[c])bad=1
 print c "\t" (bad?"rejected":"accepted") "\t" (bad?"NEGATIVE_CYCLE":"ACCEPTED")}}
' "$cases" "$edges" | LC_ALL=C sort
