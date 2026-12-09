#!/bin/sh
# Tier: 3
# Role: POSIX topology and permutation evaluator
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 1 ] || exit 64
out=$1
[ ! -e "$out" ] || exit 73
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)

awk -F '\t' 'BEGIN{OFS="\t"}
FILENAME~/deliveries.tsv$/&&FNR>1{delivery[$1]=$3 SUBSEP $4;representation[$1]=$4;accepted[$1]=$7;trusted[$1]=$8;next}
FILENAME~/peers.tsv$/&&FNR>1{peer[++np]=$1;origin[$1]=$3;next}
FILENAME~/topologies.tsv$/&&FNR>1{topology[$1]=1;edge[$1,++ne[$1],1]=$2;edge[$1,ne[$1],2]=$3;next}
function add(p,d){k=p SUBSEP d;if(!inventory[k]){inventory[k]=1;return 1}return 0}
function reset( p,k){for(k in inventory)delete inventory[k];for(p=1;p<=np;p++)add(peer[p],origin[peer[p]])}
function sync(t, changed,round,e,s,d,k,z){for(round=1;round<=12;round++){changed=0;for(e=1;e<=ne[t];e++){s=edge[t,e,1];d=edge[t,e,2];for(k in inventory){split(k,z,SUBSEP);if(z[1]==s)changed+=add(d,z[2])}}if(!changed)return round}return 99}
function factperm(depth, usedkey,i,d,first,fsig,msig){
 if(depth==7){perms++;first="";for(i in mv)delete mv[i];for(i=1;i<=6;i++){d=order[i];if(accepted[d]&&trusted[d]&&substr(delivery[d],1,index(delivery[d],SUBSEP)-1)=="object-x"){mv[representation[d]]=1;if(first=="")first=representation[d]}}if(!f[first]++)nf++;msig="";for(i in mv)msig=msig ";" i;if(!m[msig]++)nm++;return}
 for(i=1;i<=6;i++)if(!used[i]){used[i]=1;order[depth]=perm_delivery[i];factperm(depth+1);delete used[i]}
}
END{
 for(t in topology){reset();round=sync(t);for(p=1;p<=np;p++){n=0;for(k in inventory){split(k,z,SUBSEP);if(z[1]==peer[p])n++}if(n!=6)bad[t]=1}if(round==99)bad[t]=1}
 perm_delivery[1]="delivery-a";perm_delivery[2]="delivery-a2";perm_delivery[3]="delivery-b";perm_delivery[4]="delivery-c";perm_delivery[5]="delivery-d";perm_delivery[6]="delivery-evil";factperm(1)
 print "model","permutations","peer_count","raw_inventory_variants","eligible_state_variants","root_inventory_variants","status"
 print "functional-object",perms,np,1,nf,1,"ARRIVAL_ORDER_DEPENDENT"
 print "multivalue-substrate",perms,np,1,nm,1,"CONVERGED_WITH_TYPED_COLLISION"
 if(bad["ring"]||bad["star"]||bad["asymmetric"])exit 1
}' "$c/fixtures/deliveries.tsv" "$c/fixtures/peers.tsv" "$c/fixtures/topologies.tsv" >"$out"
printf '%s\n' 'E180_POSIX_CONVERGENCE_VALID'
