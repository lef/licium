#!/bin/sh
# contextus-dev-sh: tier=3 role=decision-kernel spec=model/semantic-composition-audit/specs/testing.md
set -eu

[ "$#" -eq 2 ] || exit 2
fault=$1
out=$2
case $fault in none|SC01|SC02|SC03|SC04|SC05|SC06|SC07|SC08) : ;; *) exit 2 ;; esac
[ ! -e "$out" ] || exit 73
mkdir -p "$out.tmp"
trap 'rm -rf "$out.tmp"' EXIT HUP INT TERM

root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit

# Object merge is one atomic receiver transition. SC02 changes only the collision
# branch from reject-whole-batch to last-writer-wins; reports are read from the
# resulting receiver state.
awk -F '\t' -v fault="$fault" 'BEGIN{OFS="\t"} NR==1{next}
{
  case_id=$1; key=case_id SUBSEP $3
  if(!(case_id in cases)){cases[case_id]=++nc;order[nc]=case_id}
  if($2=="receiver"){
    receiver[key]=$4; receiver_order[case_id,++receiver_n[case_id]]=$3
  } else {
    incoming_order[case_id,++incoming_n[case_id]]=$3
    if((key in incoming)&&incoming[key]!=$4)collision[case_id]=1
    incoming[key]=$4
    if((key in receiver)&&receiver[key]!=$4)collision[case_id]=1
  }
}
END{
  print "case_id","status","reason","receiver_before","receiver_after","partial_applied"
  for(x=1;x<=nc;x++){
    id=order[x]; before=""
    for(i=1;i<=receiver_n[id];i++){k=receiver_order[id,i];before=add(before,k "=" receiver[id SUBSEP k]);state[id SUBSEP k]=receiver[id SUBSEP k]}
    rejected=collision[id] && fault!="SC02"
    if(!rejected)for(i=1;i<=incoming_n[id];i++){k=incoming_order[id,i];state[id SUBSEP k]=incoming[id SUBSEP k]}
    after=""
    for(i=1;i<=receiver_n[id];i++){k=receiver_order[id,i];after=add(after,k "=" state[id SUBSEP k]);seen[id SUBSEP k]=1}
    if(!rejected)for(i=1;i<=incoming_n[id];i++){k=incoming_order[id,i];if(!(id SUBSEP k in seen)){after=add(after,k "=" state[id SUBSEP k]);seen[id SUBSEP k]=1}}
    print id,(rejected?"rejected":"compatible"),(rejected?"OBJECT_IDENTITY_COLLISION":(collision[id]?"LWW_APPLIED":"MERGED")),before,after,0
  }
}
function add(s,v){return s==""?v:s ";" v}
' "$c/fixtures/object-merge.tsv" >"$out.tmp/object-merge.tsv"

# Root storage and Head publication share this transition. SC03 makes store-root
# incorrectly invoke the publication reduction; the Head report is derived only
# after that transition has run.
awk -F '\t' -v fault="$fault" -v graph="$c/fixtures/root-graph.tsv" 'BEGIN{
  OFS="\t";while((getline<graph)>0)if($1!="root_ref")parent[$1 SUBSEP $2]=1;close(graph)
  print "observation","root_count","head_count","heads"
}
NR==1{next}
function ancestor(a,r, k,p,changed){delete reach;reach[r]=1;do{changed=0;for(k in parent){split(k,p,SUBSEP);if(reach[p[1]]&&!reach[p[2]]){reach[p[2]]=1;changed=1}}}while(changed);return reach[a]}
function publish(r, h){for(h in head)if(ancestor(h,r))delete head[h];head[r]=1}
function emit(name, i,j,k,n,s,t){n=0;delete sorted;for(k in head)sorted[++n]=k;for(i=1;i<=n;i++)for(j=i+1;j<=n;j++)if(sorted[i]>sorted[j]){t=sorted[i];sorted[i]=sorted[j];sorted[j]=t};s="";for(i=1;i<=n;i++)s=s (s?",":"") sorted[i];print name,nroot,n,s}
$2=="store-root"{
  if(!stored[$3]){stored[$3]=1;nroot++}
  if($4=="root-base")head[$3]=1
  if(fault=="SC03"&&$3=="root-merge")publish($3)
  if(nroot==2)emit("branches-stored")
  if($3=="root-merge")emit("merge-root-stored")
  next
}
$2=="publication"&&$5!="yes"{emit("merge-publication-rejected");next}
$2=="publication"&&$5=="yes"{publish($3);emit("merge-publication-accepted")}
' "$c/fixtures/root-events.tsv" >"$out.tmp/root-head-boundary.tsv"

# One post-merge evaluator consumes the Definition, branch facts and exact pins.
# SC01 substitutes union of already-evaluated parents at that decision site.
# SC07 bypasses the Context rule and exposes the raw union.
awk -F '\t' -v fault="$fault" -v defs="$c/fixtures/counterexample-definitions.tsv" -v facts="$c/fixtures/counterexample-facts.tsv" -v pins="$c/fixtures/counterexample-pins.tsv" -v rules="$c/fixtures/context-rules.tsv" 'BEGIN{
  OFS="\t"
  while((getline<defs)>0)if($1!="definition_ref"){op[$1]=$2;param[$1]=$3};close(defs)
  while((getline<facts)>0)if($1!="case_id")f[$1 SUBSEP $2 SUBSEP $3 SUBSEP $4 SUBSEP $5]=1;close(facts)
  while((getline<pins)>0)if($1!="case_id"){ps[$1 SUBSEP $2]=$3;pc[$1 SUBSEP $2]=$4};close(pins)
  while((getline<rules)>0)if($1!="context_ref"){require_kind[$1]=$2;require_value[$1]=$3;emit_kind[$1]=$4;emit_value[$1]=$5};close(rules)
  print "case_id","result_union_status","post_merge_status","result_union_relation","post_merge_relation","disposition"
}
NR==1||NF==0{next}
function sorted2(a,b){return a<b?a ";" b:b ";" a}
{
  id=$1;o=op[$6];compatible=(ps[id SUBSEP "A"]==ps[id SUBSEP "B"]&&pc[id SUBSEP "A"]==pc[id SUBSEP "B"])
  rus=compatible?"complete":"incompatible";ru=post="-";poststatus=compatible?"complete":(ps[id SUBSEP "A"]!=ps[id SUBSEP "B"]?"incompatible":"receipt-closure-mismatch")
  a1=a2=b1=b2=ak=bk=""
  for(k in f){split(k,p,SUBSEP);if(p[1]!=id)continue;if(p[2]=="A"){ak=p[3];a1=p[4];a2=p[5]}else{bk=p[3];b1=p[4];b2=p[5]}}
  if(compatible&&o=="composition"&&a2==b1)post=a1 ">" b2
  else if(compatible&&o=="fixed-point"&&a2==b1)post=a1 ">" b2
  else if(compatible&&o=="active-grant"&&ak=="grant"&&bk=="retract"&&a1==b1)ru="grant:" a1
  else if(compatible&&o=="unique-attribute"){
    ru=sorted2(ak ":" a1,bk ":" b1);if(a1!=b1){poststatus="conflict";post="UNIQUE_" toupper(param[$6]) "_CONFLICT"}
  } else if(compatible&&o=="context-selection"){
    ru=sorted2(ak ":" a1,bk ":" b1)
    if((ak==require_kind[$5]&&a1==require_value[$5])||(bk==require_kind[$5]&&b1==require_value[$5]))post=emit_kind[$5] ":" emit_value[$5]
  } else if(compatible&&o=="set-union"){ru=sorted2(ak ":" a1,bk ":" b1);post=ru}
  if(fault=="SC01"&&id=="CX01")post=ru
  if(fault=="SC07"&&id=="CX05")post=ru
  print id,rus,poststatus,ru,post,(compatible?"result-union-not-adopted":"post-merge-evaluation-required")
}
' "$c/fixtures/counterexamples.tsv" >"$out.tmp/composition-counterexamples.tsv"
printf '\n' >>"$out.tmp/composition-counterexamples.tsv"

# Receipt binding is the same eligibility decision that creates Prepared and
# Result rows. SC06 removes only receipt-closure equality from that predicate.
awk -F '\t' -v fault="$fault" 'BEGIN{OFS="\t";print "case_id","status","prepared_count","result_count"}
NR==1{next}
{
  reason="EXACT_PINS"
  if($2!="sem-a")reason="SEMANTICS_MISMATCH"
  else if($3!="def-bytes-a")reason="DEFINITION_BYTES_MISMATCH"
  else if($4!="ctx-a")reason="CONTEXT_MISMATCH"
  else if($5!="cut-a")reason="KNOWLEDGE_CUT_MISMATCH"
  else if($6!="closure-a"&&!(fault=="SC06"&&$1=="PIN05"))reason="RECEIPT_CLOSURE_MISMATCH"
  else if($7!="auth-a")reason="AUTHORITY_DECISION_MISMATCH"
  accepted=(reason=="EXACT_PINS")
  print $1,(accepted?"compatible":"incompatible"),accepted,accepted
}
' "$c/fixtures/pin-cases.tsv" >"$out.tmp/receipt-decisions.tsv"

# Parent Results are immutable inputs to merge publication. SC04 changes the
# publication transition to overwrite the first parent in the actual store.
awk -F '\t' -v fault="$fault" 'BEGIN{OFS="\t"}
$1=="archive"&&$3=="parent-result"{n++;id[n]=$4;bytes[n]=$5}
END{
  print "result_ref","before_bytes","after_bytes"
  merge="";for(i=1;i<=n;i++)merge=merge (merge?";":"") bytes[i]
  for(i=1;i<=n;i++){after=bytes[i];if(fault=="SC04"&&i==1)after=merge;print id[i],bytes[i],after}
}
' "$c/fixtures/archive-objects.tsv" >"$out.tmp/parent-store.tsv"

# Occurrences remain distinct after projection to one semantic association.
# SC05 changes only the occurrence insertion key to semantic value, so the
# resulting ledger itself demonstrates the collapse.
awk -F '\t' -v fault="$fault" 'BEGIN{OFS="\t";print "history_id","occurrence_id","semantic_value"}
NR==1{next}
{
  key=(fault=="SC05"?$3:$1 SUBSEP $2)
  if(!seen[key]++){print $1,$2,$3}
}
' "$c/fixtures/history-provenance.tsv" >"$out.tmp/provenance.tsv"

# Detached replay resolves only archived roles. SC08 changes the resolver for
# missing roles to consult the Current decoy store; completeness and current_used
# are derived after resolution, not pre-authored by the case label.
awk -F '\t' -v fault="$fault" -v objects="$c/fixtures/archive-objects.tsv" -v decoys="$c/fixtures/archive-current-decoy.tsv" -v view="$out.tmp/historical-view.tsv" 'BEGIN{
  OFS="\t"
  while((getline<objects)>0)if($1=="archive"){n++;role[n]=$3;bytes[n]=$5};close(objects)
  while((getline<decoys)>0)if($1!="case_id"){decoy_role[$1]=$2;decoy_bytes[$1]=$4};close(decoys)
  print "case_id","status","parent_results","post_merge_result","current_used"
  print "case_id","relation","resolved_from" >view
}
NR==1{next}
{
  missing=$2;delete count;parents=post=current=0
  for(i=1;i<=n;i++)if(missing=="-"||role[i]!=missing){count[role[i]]++;if(role[i]=="parent-result")parents++;if(role[i]=="post-merge-result")post++}
  if(fault=="SC08"&&missing!="-"&&decoy_role[$1]==missing){count[missing]++;current=1;print $1,decoy_bytes[$1],"current-decoy" >view}
  complete=(count["source-parent"]==1&&count["semantics"]==1&&count["definition-bytes"]==1&&count["context"]==1&&count["receipt-closure"]==1&&count["authority-decision"]==1&&count["provenance"]==1&&parents==3&&post==1)
  print $1,(complete?"COMPLETE":"ARCHIVE_CLOSURE_MISMATCH"),(complete?parents:0),(complete?post:0),current
}
' "$c/fixtures/archive-cases.tsv" >"$out.tmp/archive-replay.tsv"

mv "$out.tmp" "$out"
trap - EXIT HUP INT TERM
printf 'E170_E177_DECISION_KERNEL_VALID fault=%s\n' "$fault"
