#!/bin/sh
# shellcheck shell=sh
set -eu
cases=${1:?cases required}; edges=${2:?edges required}
awk -F '\t' -v mutant="${MUTANT:-}" '
FNR==NR{lim[$1]=$2;caseset[$1]=1;next}
{if(mutant=="EV11"&&$1=="g-03-rev"&&++seen[$1]==2)next;id[NR]=$1;src[NR]=$3;dst[NR]=$4;count[$1]++}
END{for(c in caseset){threshold=(mutant=="EV9"?count[c]>=lim[c]:count[c]>lim[c]);if(threshold){print c "\tstatus\t-\tresource-limit";continue}
 for(z in reach)delete reach[z];for(n in id)if(id[n]==c)reach[src[n] SUBSEP dst[n]]=1;changed=1
 while(changed){changed=0;for(z in add)delete add[z];for(r in reach){split(r,p,SUBSEP);if(!reach[r])continue;for(n in id)if(id[n]==c&&p[2]==src[n]){k=p[1] SUBSEP dst[n];if(!(k in reach)){add[k]=1;changed=1}}}for(k in add)reach[k]=1}
 for(r in reach)if(reach[r]){split(r,p,SUBSEP);print c "\trelation\t" p[1] "\t" p[2]}
 if(mutant=="EV13"&&c=="g-01")print c "\trelation\ta\toutside"
 if(mutant=="EV14"&&c=="g-03-dup-0")print c "\trelation\tc\ta"
 print c "\tstatus\t-\tcomplete"}}
' "$cases" "$edges" | LC_ALL=C sort
