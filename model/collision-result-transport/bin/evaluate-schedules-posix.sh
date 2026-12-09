#!/bin/sh
# Tier: 3
# Role: POSIX exhaustive delivery-order classifier
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 1 ] || exit 64
out=$1
[ ! -e "$out" ] || exit 73
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$c/fixtures}
awk -F '\t' 'BEGIN{OFS="\t"}
NR>1&&!seen[$1]++{d[++nd]=$1;rep[$1]=$4;eligible[$1]=($3=="object-x"&&$7==1&&$8==1);if(eligible[$1])eligible_rep[$4]=1}
END{if(nd!=6)exit 2;print "permutation_id","delivery_order","functional_representation","multivalue_status";perm(1)}
function perm(depth, i,order,first,id,nrep,x,status){if(depth==nd+1){n++;order="";first="";for(i=1;i<=nd;i++){id=d[p[i]];order=order (i==1?"":";") id;if(first==""&&eligible[id])first=rep[id]}nrep=0;for(x in eligible_rep)nrep++;status=(nrep>1?"OBJECT_IDENTITY_COLLISION":"RESOLVED");printf "P%03d\t%s\t%s\t%s\n",n,order,first,status;return}for(i=1;i<=nd;i++)if(!used[i]){used[i]=1;p[depth]=i;perm(depth+1);delete used[i]}}' "$fixtures/deliveries.tsv" >"$out"
printf '%s\n' 'E180_POSIX_SCHEDULES_VALID rows=720'
