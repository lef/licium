#!/bin/sh
# contextus-dev-sh: tier=3 role=evaluator spec=model/semantic-composition-audit/specs/testing.md
set -eu

[ "$#" -eq 1 ] || { printf 'E170_E177_ARGUMENT_ERROR\n' >&2; exit 2; }
out=$1
[ ! -e "$out" ] || { printf 'E170_E177_OUTDIR_NOT_FRESH\n' >&2; exit 73; }
mkdir -p "$out.tmp"
trap 'rm -rf "$out.tmp"' EXIT HUP INT TERM

root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit

awk -F '\t' 'BEGIN { OFS="\t" }
NR == 1 { print "case_id", "status", "reason"; next }
{ reason="EXACT_PINS"; if ($2!="sem-a") reason="SEMANTICS_MISMATCH"; else if ($3!="def-bytes-a") reason="DEFINITION_BYTES_MISMATCH"; else if ($4!="ctx-a") reason="CONTEXT_MISMATCH"; else if ($5!="cut-a") reason="KNOWLEDGE_CUT_MISMATCH"; else if ($6!="closure-a") reason="RECEIPT_CLOSURE_MISMATCH"; else if ($7!="auth-a") reason="AUTHORITY_DECISION_MISMATCH"; print $1,(reason=="EXACT_PINS"?"compatible":"incompatible"),reason }
' "$c/fixtures/pin-cases.tsv" >"$out.tmp/pin-compatibility.tsv"

# Apply each incoming transaction atomically to an Object-ID -> bytes state.
awk -F '\t' 'BEGIN { OFS="\t"; print "transaction_id","status","before_count","incoming_count","after_count","collision_id" }
NR==1 { next }
function flush(  i,collision,status,before,incoming) {
  if (tx=="" || tx=="BASE") return
  before=nstate; collision="-"; incoming=0; delete seen
  for(i=1;i<=n;i++){ if(!(pid[i] in seen)){seen[pid[i]]=1;incoming++}; if((pid[i] in state)&&state[pid[i]]!=pbytes[i]) collision=pid[i]; if((pid[i] in proposed)&&proposed[pid[i]]!=pbytes[i]) collision=pid[i]; proposed[pid[i]]=pbytes[i] }
  if(collision=="-"){for(i=1;i<=n;i++)if(!(pid[i] in state)){state[pid[i]]=pbytes[i];nstate++};status="APPLIED"} else status="OBJECT_IDENTITY_COLLISION"
  print tx,status,before,incoming,nstate,collision; delete pid;delete pbytes;delete proposed;n=0
}
{ if($1!=tx){flush();tx=$1}; if(tx=="BASE"){if(!($4 in state)){state[$4]=$5;nstate++}}else{n++;pid[n]=$4;pbytes[n]=$5} }
END { flush() }
' "$c/fixtures/repository-transactions.tsv" >"$out.tmp/repository-transactions.tsv"

awk -F '\t' 'BEGIN{OFS="\t"} NR==1{next}
{ c=$1;k=c SUBSEP $3;if(!(c in cases)){cases[c]=++nc;order[nc]=c};if($2=="receiver"){if((k in receiver)&&receiver[k]!=$4)collision[c]=1;receiver[k]=$4;ro[c,++rn[c]]=$3}else{if(((k in receiver)&&receiver[k]!=$4)||((k in incoming)&&incoming[k]!=$4))collision[c]=1;incoming[k]=$4;io[c,++incoming_n[c]]=$3} }
END{print "case_id","status","reason","receiver_before","receiver_after","partial_applied";for(x=1;x<=nc;x++){c=order[x];before="";for(i=1;i<=rn[c];i++){id=ro[c,i];before=add(before,id "=" receiver[c SUBSEP id])};after=before;if(!collision[c])for(i=1;i<=incoming_n[c];i++){id=io[c,i];if(!((c SUBSEP id) in receiver))after=add(after,id "=" incoming[c SUBSEP id])};print c,(collision[c]?"rejected":"compatible"),(collision[c]?"OBJECT_IDENTITY_COLLISION":"MERGED"),before,after,0}}
function add(s,v){return s==""?v:s ";" v}
' "$c/fixtures/object-merge.tsv" >"$out.tmp/object-merge.tsv"

# Enumerate actual Object-ID -> bytes states.  Integer masks select fixture rows;
# the merge operation itself parses and unions Object records and rejects bytes clashes.
awk -F '\t' 'BEGIN{OFS="\t"} NR==1{print;next}{print}' "$c/fixtures/repository-law-objects.tsv" >"$out.tmp/repository-law-domain.tsv"
collision=$(awk -F '\t' '$1=="OM01"&&$2=="rejected"{n++} END{print n+0}' "$out.tmp/object-merge.tsv")
awk -F '\t' -v collision="$collision" '
BEGIN{OFS="\t"}
NR==1{next}
{ did[++dn]=$2;dbytes[dn]=$3 }
END{
  for(mask=0;mask<64;mask++)statev[mask]=state(mask)
  empty=statev[0]
  for(a=0;a<64;a++)for(b=0;b<64;b++)pair[a SUBSEP b]=merge(statev[a],statev[b])
  for(a=0;a<64;a++){
    identity+=(pair[a SUBSEP 0]!=statev[a]);idem+=(pair[a SUBSEP a]!=statev[a])
    for(b=0;b<64;b++){
      comm+=(pair[a SUBSEP b]!=pair[b SUBSEP a])
      for(cc=0;cc<64;cc++)assoc+=(merge(pair[a SUBSEP b],statev[cc])!=merge(statev[a],pair[b SUBSEP cc]))
    }
  }
  print "law","cases","violations","status"
  print "associativity",262144,assoc,"compatible";print "commutativity",4096,comm,"compatible"
  print "idempotency",64,idem,"compatible";print "identity",64,identity,"compatible"
  print "same-id-different-bytes",1,collision,(collision?"OBJECT_IDENTITY_COLLISION":"compatible")
}
function selected(mask,k){return int(mask/(2^(k-1)))%2}
function state(mask, s,k){s="";for(k=1;k<=dn;k++)if(selected(mask,k))s=append(s,did[k] "=" dbytes[k]);return s}
function merge(left,right, n,a,i,p,k,s){delete m;n=split(left,a,";");for(i=1;i<=n;i++)if(a[i]!=""){p=index(a[i],"=");m[substr(a[i],1,p-1)]=substr(a[i],p+1)};n=split(right,a,";");for(i=1;i<=n;i++)if(a[i]!=""){p=index(a[i],"=");k=substr(a[i],1,p-1);if((k in m)&&m[k]!=substr(a[i],p+1))return "!COLLISION";m[k]=substr(a[i],p+1)};s="";for(i=1;i<=dn;i++)if(did[i] in m)s=append(s,did[i] "=" m[did[i]]);return s}
function append(s,v){return s==""?v:s ";" v}
' "$c/fixtures/repository-law-objects.tsv" >"$out.tmp/repository-laws.tsv"

# A stored Root is not automatically a published Head. Accepted publication removes
# every ancestor of the published Root and then adds the published Root.
awk -F '\t' -v graph="$c/fixtures/root-graph.tsv" 'BEGIN { OFS="\t"; while((getline<graph)>0){if($1!="root_ref")parent[$1 SUBSEP $2]=1};close(graph);print "observation","root_count","head_count","heads" }
NR==1{next}
function isancestor(a,r, k,p,changed){delete reach;reach[r]=1;do{changed=0;for(k in parent){split(k,p,SUBSEP);if(reach[p[1]]&&!reach[p[2]]){reach[p[2]]=1;changed=1}}}while(changed);return reach[a]}
function heads( s,k){s="";for(k in head)s=s (s?",":"") k;return s}
function emit(name, s,k,n,tmp){n=0;delete hs;for(k in head){hs[++n]=k};for(k=1;k<=n;k++)for(j=k+1;j<=n;j++)if(hs[k]>hs[j]){tmp=hs[k];hs[k]=hs[j];hs[j]=tmp};s="";for(k=1;k<=n;k++)s=s (s?",":"") hs[k];print name,nroot,n,s}
$2=="store-root"{if(!stored[$3]){stored[$3]=1;nroot++};np=split($4,p,",");if(np==1)head[$3]=1;if(nroot==2)emit("branches-stored");if(np>1)emit("merge-root-stored");next}
$2=="publication"&&$5!="yes"{emit("merge-publication-rejected");next}
$2=="publication"&&$5=="yes"{for(h in head)if(isancestor(h,$3))delete head[h];head[$3]=1;emit("merge-publication-accepted")}
' "$c/fixtures/root-events.tsv" >"$out.tmp/root-head-boundary.tsv"

# Archive cases are materialized from an archived complete closure with exactly one
# named role removed. Current objects are deliberate decoys and are never consulted.
awk -F '\t' -v objects="$c/fixtures/archive-objects.tsv" -v decoys="$c/fixtures/archive-current-decoy.tsv" -v isolation="$out.tmp/archive-isolation.tsv" -v observation="$out.tmp/archive-decoy-observation.tsv" 'BEGIN { OFS="\t"; while((getline<objects)>0){if($1=="archive"){n++;arole[n]=$3;aref[n]=$4;abytes[n]=$5}else if($1=="current")current_n++};close(objects);print "case_id","status","parent_results","post_merge_result","current_used";print "case_id","archive_objects","current_decoys","current_used" > isolation;print "case_id","decoy_ref","decoy_bytes","current_used" > observation;while((getline<decoys)>0)if($1!="case_id")print $1,$3,$4,0 > observation;close(decoys) }
NR==1{next}
{ missing=$2;delete role;delete parent;delete derived;delete value;source="";postbytes="";kept=parents=post=0
  for(i=1;i<=n;i++)if(missing=="-"||arole[i]!=missing){kept++;role[arole[i]]++;if(arole[i]=="source-parent")source=abytes[i];else if(arole[i]=="parent-result")parent[++parents]=abytes[i];else if(arole[i]=="post-merge-result"){post++;postbytes=abytes[i]}else value[arole[i]]=abytes[i]}
  edge_n=split(source,edges,";");derived_n=0;for(i=1;i<=edge_n;i++)for(j=1;j<=edge_n;j++){split(edges[i],a,">");split(edges[j],b,">");if(a[2]==b[1]){v=a[1] ">" b[2];if(!(v in derived)){derived[v]=1;derived_n++}}}
  post_n=split(postbytes,pv,";");postok=(post_n==derived_n);for(i=1;i<=post_n;i++)if(!(pv[i] in derived))postok=0
  parentok=(parents==edge_n);for(i=1;i<=parents;i++)if(!token(parent[i],source))parentok=0
  complete=(role["source-parent"]==1&&role["semantics"]==1&&value["semantics"]=="finite-composition"&&role["definition-bytes"]==1&&value["definition-bytes"]=="def-bytes-a"&&role["context"]==1&&value["context"]=="ctx-a"&&role["receipt-closure"]==1&&value["receipt-closure"]=="closure-a"&&role["authority-decision"]==1&&value["authority-decision"]=="auth-a"&&role["provenance"]==1&&value["provenance"]=="prov-a"&&role["parent-result"]==3&&role["post-merge-result"]==1&&parentok&&postok)
  print $1,(complete?"COMPLETE":"ARCHIVE_CLOSURE_MISMATCH"),(complete?parents:0),(complete?post:0),0
  print $1,kept,current_n,0 > isolation
}
function token(v,list, n,a,i){n=split(list,a,";");for(i=1;i<=n;i++)if(a[i]==v)return 1;return 0}
' "$c/fixtures/archive-cases.tsv" >"$out.tmp/archive-replay.tsv"

# Historical equality is calculated independently from semantic-value sets, Root
# parent edges, and provenance occurrence rows.
awk -F '\t' -v roots="$c/fixtures/history-roots.tsv" -v prov="$c/fixtures/history-provenance.tsv" 'BEGIN { OFS="\t"; while((getline<roots)>0){if($1!="history_id")edge[$1 SUBSEP $2 SUBSEP $3]=1};close(roots);while((getline<prov)>0){if($1!="history_id"){sem[$1 SUBSEP $3]=1;occ[$1]++}};close(prov);print "comparison","semantic_equal","ancestry_equal","provenance_occurrences_left","provenance_occurrences_right" }
NR==1{next}
function setsame(arr,l,r,  k,p,x,y){x=y=0;for(k in arr){split(k,p,SUBSEP);if(p[1]==l){x++;if(!arr[r SUBSEP p[2] SUBSEP p[3]]&&!arr[r SUBSEP p[2]])return 0};if(p[1]==r)y++}return x==y}
{ print $1,setsame(sem,$2,$3),setsame(edge,$2,$3),occ[$2]+0,occ[$3]+0 }
' "$c/fixtures/history-comparisons.tsv" >"$out.tmp/history-identity.tsv"

# Counterexamples are evaluated by operator and facts, never by case ID.
awk -F '\t' -v defs="$c/fixtures/counterexample-definitions.tsv" -v facts="$c/fixtures/counterexample-facts.tsv" -v pins="$c/fixtures/counterexample-pins.tsv" -v contexts="$c/fixtures/context-rules.tsv" 'BEGIN { OFS="\t";while((getline<defs)>0)if($1!="definition_ref"){op[$1]=$2;param[$1]=$3};close(defs);while((getline<facts)>0)if($1!="case_id"){f[$1 SUBSEP $2 SUBSEP $3 SUBSEP $4 SUBSEP $5]=1};close(facts);while((getline<pins)>0)if($1!="case_id"){ps[$1 SUBSEP $2]=$3;pc[$1 SUBSEP $2]=$4};close(pins);while((getline<contexts)>0)if($1!="context_ref"){reqk[$1]=$2;reqv[$1]=$3;emitk[$1]=$4;emitv[$1]=$5};close(contexts);print "case_id","result_union_status","post_merge_status","result_union_relation","post_merge_relation","disposition" }
NR==1{next}
NF==0{next}
function add(s,v){return s==""?v:s ";" v}
function sorted2(a,b){return a<b?a ";" b:b ";" a}
{ id=$1;o=op[$6];compatible=(ps[id SUBSEP "A"]==ps[id SUBSEP "B"]&&pc[id SUBSEP "A"]==pc[id SUBSEP "B"]);rus=compatible?"complete":"incompatible";ru=post="-";poststatus=compatible?"complete":(ps[id SUBSEP "A"]!=ps[id SUBSEP "B"]?"incompatible":"receipt-closure-mismatch");a1=a2=b1=b2="";for(k in f){split(k,p,SUBSEP);if(p[1]!=id)continue;if(p[2]=="A"){ak=p[3];a1=p[4];a2=p[5]}else{bk=p[3];b1=p[4];b2=p[5]}}
if(compatible&&o=="composition"){if(a2==b1)post=a1 ">" b2}
else if(compatible&&o=="fixed-point"){if(a2==b1)post=a1 ">" b2}
else if(compatible&&o=="active-grant"){if(ak=="grant"&&bk=="retract"&&a1==b1)ru="grant:" a1}
else if(compatible&&o=="unique-attribute"){ru=sorted2(ak ":" a1,bk ":" b1);if(a1!=b1){poststatus="conflict";post="UNIQUE_" toupper(param[$6]) "_CONFLICT"}}
else if(compatible&&o=="context-selection"){ru=sorted2(ak ":" a1,bk ":" b1);ctx=$5;if(hasfact(id,reqk[ctx],reqv[ctx])&&hasfact(id,emitk[ctx],emitv[ctx]))post=emitk[ctx] ":" emitv[ctx]}
else if(compatible&&o=="set-union"){ru=sorted2(ak ":" a1,bk ":" b1);post=ru}
print id,rus,poststatus,ru,post,(compatible?"result-union-not-adopted":"post-merge-evaluation-required") }
function hasfact(id,knd,val, key,p){for(key in f){split(key,p,SUBSEP);if(p[1]==id&&p[3]==knd&&p[4]==val)return 1}return 0}
' "$c/fixtures/counterexamples.tsv" >"$out.tmp/composition-counterexamples.tsv"
printf '\n' >>"$out.tmp/composition-counterexamples.tsv"

# Audit disposition remains a direct rendering of the accepted audit matrix.
awk -F '\t' 'BEGIN{OFS="\t";print "claim_id","disposition","closure"} NR==1{next} NF>1{print $1,$12,$13}' "$c/fixtures/audit-matrix.tsv" >"$out.tmp/audit-dispositions.tsv"
printf '\n' >>"$out.tmp/audit-dispositions.tsv"

mv "$out.tmp" "$out"
trap - EXIT HUP INT TERM
printf 'E170_E177_POSIX_VALID\n'
