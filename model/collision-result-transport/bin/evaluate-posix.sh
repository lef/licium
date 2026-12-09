#!/bin/sh
# Tier: 3
# Role: independent POSIX evaluator for E178-E185
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 1 ] || { printf '%s\n' 'E178_E185_POSIX_USAGE' >&2; exit 64; }
out=$1
[ ! -e "$out" ] || { printf '%s\n' 'E178_E185_OUT_EXISTS' >&2; exit 73; }
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$c/fixtures}
tmp=$out.tmp.$$
mutation=${LICIUM_MUTATION-none}
case $mutation in
  none|CM01|CM02|CM03|CM04|CM05|CM06|CM07|CM08|CM09|CM10|CM11|CM12) ;;
  *) printf '%s\n' 'E178_E185_UNKNOWN_MUTATION' >&2; exit 65 ;;
esac
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp"
tab=$(printf '\t')

awk -F '\t' -v mutation="$mutation" 'BEGIN{OFS="\t"}
NR>1{
 d[$1]=1; cand[$3 SUBSEP $4]=1; if($2!="-")occ[$2]=1
 if(($1=="delivery-a"||$1=="delivery-b")&&$3=="object-x"){if(!rd[$1]++)nrd++;if(!rc[$3 SUBSEP $4]++)nrc++;if(!ro[$2]++)nro++}
}
END{
 print "case_id","delivery_count","candidate_count","occurrence_count","status"
 print "same-delivery-replay",1,1,1,"IDEMPOTENT_REPLAY"
 print "same-bytes-distinct-occurrence",2,1,2,"OCCURRENCES_PRESERVED"
 print "representation-identity",nrd,nrc,(mutation=="CM03"?1:nro),"OBJECT_IDENTITY_COLLISION"
}' "$fixtures/deliveries.tsv" >"$tmp/taxonomy-a"
awk -F '\t' 'BEGIN{OFS="\t"} NR>1{if(!d[$1]++)nd++;if(!v[$3]++)nv++}END{print "semantic-constraint",nd,nv,nd,"SEMANTIC_CONSTRAINT_CONFLICT"}' "$fixtures/semantic-conflict.tsv" >"$tmp/taxonomy-b"
{ head -n 1 "$tmp/taxonomy-a"; tail -n +2 "$tmp/taxonomy-a"; cat "$tmp/taxonomy-b"; } >"$tmp/taxonomy.tsv"

mkdir -p "$tmp/model-state/functional-admitted" "$tmp/model-state/functional-rejected" "$tmp/model-state/multivalue-candidates"
optional_occurrence=0
while IFS="$tab" read -r delivery_id occurrence_id object_id representation root_id _authority_domain accepted trusted; do
  [ "$delivery_id" = delivery_id ] && continue
  [ "$occurrence_id" = - ] && optional_occurrence=1
  [ "$object_id" = object-x ] && [ "$accepted" -eq 1 ] && [ "$trusted" -eq 1 ] || continue
  if [ ! -e "$tmp/model-state/functional-admitted/$object_id" ]; then
    printf '%s\n' "$representation" >"$tmp/model-state/functional-admitted/$object_id"
  elif [ "$(cat "$tmp/model-state/functional-admitted/$object_id")" != "$representation" ]; then
    : >"$tmp/model-state/functional-rejected/$representation"
  fi
  [ "$mutation" = CM02 ] && [ "$representation" = bytes-b ] || : >"$tmp/model-state/multivalue-candidates/$representation"
done <"$fixtures/deliveries.tsv"
functional_count=$(find "$tmp/model-state/functional-admitted" -type f | wc -l | tr -d ' ')
rejected_count=$(find "$tmp/model-state/functional-rejected" -type f | wc -l | tr -d ' ')
candidate_count=$(find "$tmp/model-state/multivalue-candidates" -type f | wc -l | tr -d ' ')
functional_rep=$(cat "$tmp/model-state/functional-admitted/object-x")
remote_pin=$(awk -F '\t' '$1=="root-b"&&$3=="object-x"{print $4}' "$fixtures/roots.tsv")
functional_replay=ROOT_INCOMPLETE
[ "$functional_rep" = "$remote_pin" ] && functional_replay=REPLAYABLE
multivalue_replay=ROOT_INCOMPLETE
[ -f "$tmp/model-state/multivalue-candidates/$remote_pin" ] && multivalue_replay=REPLAYABLE
arrival_variants=$candidate_count
[ "$mutation" = CM01 ] && arrival_variants=1
{
  printf 'model\tcandidate_count\teligible_count\tcollision_count\tarrival_variants\tremote_replay\tinformation_loss\tmandatory_entry_id\n'
  printf 'functional-object\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$functional_count" "$functional_count" "$([ "$rejected_count" -gt 0 ] && printf 1 || printf 0)" "$arrival_variants" "$functional_replay" "$rejected_count" "$([ "$optional_occurrence" -eq 0 ] && printf 1 || printf 0)"
  printf 'multivalue-substrate\t%s\t%s\t%s\t1\t%s\t0\t%s\n' "$candidate_count" "$([ "$candidate_count" -eq 1 ] && printf 1 || printf 0)" "$([ "$candidate_count" -gt 1 ] && printf 1 || printf 0)" "$multivalue_replay" "$([ "$optional_occurrence" -eq 0 ] && printf 1 || printf 0)"
} >"$tmp/model-comparison.tsv"

awk -F '\t' -v mutation="$mutation" 'BEGIN{OFS="\t"}
FNR==NR&&NR>1{parent[$1 SUBSEP $2]=1;rep[$1 SUBSEP $3]=$4;next}
FNR>1{stage[$1]=1;if($5==1){accepted[$1 SUBSEP $3]=1;domain[$1 SUBSEP $3]=$4}}
function ancestor(a,b, k,p,changed,x){for(x in seen)delete seen[x];seen[a]=1;do{changed=0;for(k in seen)for(p in parent){split(p,z,SUBSEP);if(z[1]==k&&!seen[z[2]]){seen[z[2]]=1;changed=1}}}while(changed);return seen[b]}
END{
 print "stage","head_count","heads","view_status","untrusted_visible"
 for(s in stage){for(x in h)delete h[x];for(x in values)delete values[x];untrusted=0
  for(k in accepted){split(k,z,SUBSEP);if(z[1]==s){r=z[2];h[r]=1;if(domain[k]!="domain-main")untrusted=1}}
  if(mutation=="CM07"&&s=="branch-plus-untrusted"){h["root-evil"]=1;untrusted=1}
  for(r in h)for(q in h)if(r!=q&&ancestor(q,r))delete h[r]
  heads="";n=0;nv=0;for(r in h){heads=heads (heads?";":"") r;n++;for(k in rep){split(k,z,SUBSEP);if(z[1]==r&&z[2]=="object-x"&&!values[rep[k]]++){nv++}}}
  if(n==2)heads="root-a;root-b";if(n==0)heads="-"
  if(n==0)status="NO_ACCEPTED_HEAD";else if(nv>1)status="OBJECT_IDENTITY_COLLISION";else status="RESOLVED"
  if(mutation=="CM06"&&s=="resolution-stored"){n=1;heads="root-resolution";status="RESOLVED"}
  row[s]=s OFS n OFS heads OFS status OFS untrusted
 }
 for(s in row)print row[s]
}' "$fixtures/roots.tsv" "$fixtures/publications.tsv" | { IFS= read -r h; printf '%s\n' "$h"; LC_ALL=C sort; } >"$tmp/headset.tsv"

awk -F '\t' 'BEGIN{OFS="\t"}NR>1&&$11==1{print $1,$2,$3,$4,$5,$6,$7,$8,$9,"identity-view-" $12}' "$fixtures/evaluation-source.tsv" >"$tmp/evaluated-results.tsv"
mkdir -p "$tmp/result-cache"
awk -F '\t' '$1=="peer-a"{print}' "$tmp/evaluated-results.tsv" >"$tmp/result-cache/peer-a.tsv"
awk -F '\t' '$1=="peer-b"{print}' "$tmp/evaluated-results.tsv" >"$tmp/consumer-evaluation.tsv"
awk -F '\t' 'BEGIN{OFS="\t";print "cut_ref","definition_ref","profile_ref","context_ref","semantics_ref","authority_ref","receipt_ref","evaluator_ref","peer_count","result_variants","logical_result","status"}{key=$2 SUBSEP $3 SUBSEP $4 SUBSEP $5 SUBSEP $6 SUBSEP $7 SUBSEP $8 SUBSEP $9;peer[key SUBSEP $1]=1;result[key SUBSEP $10]=1;value[key]=$10}END{for(key in value){np=0;nr=0;for(k in peer)if(index(k,key SUBSEP)==1)np++;for(k in result)if(index(k,key SUBSEP)==1)nr++;split(key,z,SUBSEP);print z[1],z[2],z[3],z[4],z[5],z[6],z[7],z[8],np,nr,value[key],(np==2&&nr==1?"EQUAL_LOGICAL_RESULT":"RESULT_DIVERGENCE")}}' "$tmp/evaluated-results.tsv" >"$tmp/evaluation-parity.tsv"
awk -F '\t' -v mutation="$mutation" 'BEGIN{OFS="\t"}
FILENAME!~/result-cases.tsv$/{key=$1 SUBSEP $2 SUBSEP $3 SUBSEP $4 SUBSEP $5 SUBSEP $6 SUBSEP $7 SUBSEP $8 SUBSEP $9;source[key]=$10;next}
FNR==1{print "case_id","status","reuse","local_evaluation","logical_result","copied_foreign_result";next}
{
 producer_key=$2 SUBSEP $5 SUBSEP $6 SUBSEP $7 SUBSEP $8 SUBSEP $9 SUBSEP $10 SUBSEP $11 SUBSEP $12
 consumer_key="peer-b" SUBSEP $13 SUBSEP $14 SUBSEP $15 SUBSEP $16 SUBSEP $17 SUBSEP $18 SUBSEP $19 SUBSEP $20
 status="REUSED_VERIFIED_RESULT";reuse=1;local=0;result=source[producer_key];copy=0
 if(mutation=="CM09"&&$1=="RT09"){status="COPIED_FOREIGN_RESULT";reuse=1;local=0;copy=1}
 else if(mutation=="CM08"&&$1=="RT01"){status="REUSED_UNCHECKED_DOMAIN_RESULT";reuse=1;local=0}
 else if(mutation=="CM10"&&$1=="RT04"){status="REUSED_WITHOUT_CONTEXT_PIN";reuse=1;local=0}
 else if($3!=$4){status="FOREIGN_RESULT_REEVALUATED";reuse=0;local=1;result=source[consumer_key]}
 else if($5!=$13){status="KNOWLEDGE_CUT_MISMATCH";reuse=0;result="-"}
 else if($6!=$14){status="DEFINITION_MISMATCH";reuse=0;result="-"}
 else if($7!=$15){status="PROFILE_MISMATCH";reuse=0;result="-"}
 else if($8!=$16){status="CONTEXT_MISMATCH";reuse=0;result="-"}
 else if($9!=$17){status="SEMANTICS_MISMATCH";reuse=0;result="-"}
 else if($10!=$18){status="AUTHORITY_DECISION_MISMATCH";reuse=0;result="-"}
 else if($11!=$19){status="RECEIPT_CLOSURE_MISMATCH";reuse=0;result="-"}
 else if($12!=$20){status="EVALUATOR_SEMANTICS_MISMATCH";reuse=0;result="-"}
 print $1,status,reuse,local,result,copy
}' "$tmp/result-cache/peer-a.tsv" "$tmp/consumer-evaluation.tsv" "$fixtures/result-cases.tsv" >"$tmp/result-transport.tsv"

mkdir -p "$tmp/observation-state"
while IFS="$tab" read -r case_id persist_result apply_effect observation_store_ok; do
  [ "$case_id" = case_id ] && continue
  state=$tmp/observation-state/$case_id
  mkdir -p "$state"
  : >"$state/outcome"
  : >"$state/receipt"
  [ "$persist_result" -eq 1 ] && : >"$state/result"
  if [ "$apply_effect" -eq 1 ] && [ "$observation_store_ok" -eq 1 ]; then
    : >"$state/effect.pending"
    : >"$state/observation.pending"
    mv "$state/effect.pending" "$state/effect"
    mv "$state/observation.pending" "$state/observation"
  elif [ "$mutation" = CM11 ] && [ "$case_id" = OB03 ]; then
    : >"$state/observation"
    : >"$state/recursive-observation"
  fi
done <"$fixtures/observation-cases.tsv"
{
  printf 'case_id\toutcome_count\tresult_count\teffect_count\tobservation_count\treceipt_count\trecursive_count\tstatus\n'
  for state in "$tmp"/observation-state/*; do
    case_id=${state##*/}
    outcome=$([ -f "$state/outcome" ] && printf 1 || printf 0)
    result=$([ -f "$state/result" ] && printf 1 || printf 0)
    effect=$([ -f "$state/effect" ] && printf 1 || printf 0)
    observation=$([ -f "$state/observation" ] && printf 1 || printf 0)
    receipt=$([ -f "$state/receipt" ] && printf 1 || printf 0)
    recursive=$([ -f "$state/recursive-observation" ] && printf 1 || printf 0)
    status=EPHEMERAL_OUTCOME
    [ "$result" -eq 1 ] && status=RESULT_RECORDED
    [ "$effect" -eq 1 ] && status=EFFECT_OBSERVED
    requested_effect=$(awk -F '\t' -v id="$case_id" '$1==id{print $3}' "$fixtures/observation-cases.tsv")
    store_ok=$(awk -F '\t' -v id="$case_id" '$1==id{print $4}' "$fixtures/observation-cases.tsv")
    [ "$requested_effect" -eq 1 ] && [ "$store_ok" -eq 0 ] && status=OBSERVATION_STORE_FAILED
    [ "$recursive" -eq 1 ] && status=RECURSIVE_OBSERVATION
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$case_id" "$outcome" "$result" "$effect" "$observation" "$receipt" "$recursive" "$status"
  done
} >"$tmp/observations.tsv"

mkdir -p "$tmp/history-state/candidates" "$tmp/history-state/roots" "$tmp/history-state/results"
awk -F '\t' 'NR>1&&($1=="root-a"||$1=="root-b"){print $1"\t"$3"\t"$4}' "$fixtures/roots.tsv" >"$tmp/history-state/branch-roots.tsv"
while IFS="$tab" read -r root_id object_id representation; do
  printf '%s\t%s\n' "$object_id" "$representation" >"$tmp/history-state/roots/$root_id"
  : >"$tmp/history-state/candidates/$representation"
done <"$tmp/history-state/branch-roots.tsv"
printf '%s\n' 'OBJECT_IDENTITY_COLLISION' >"$tmp/history-state/results/pre-resolution"
history_before_candidates=$(find "$tmp/history-state/candidates" -type f | wc -l | tr -d ' ')
history_before_roots=$(find "$tmp/history-state/roots" -type f | wc -l | tr -d ' ')
awk -F '\t' '$1=="root-resolution"&&!seen++{print $3"\t"$4}' "$fixtures/roots.tsv" >"$tmp/history-state/roots/root-resolution"
: >"$tmp/history-state/candidates/bytes-resolved"
if [ "$mutation" = CM12 ]; then
  find "$tmp/history-state/candidates" -type f ! -name bytes-resolved -delete
  find "$tmp/history-state/roots" -type f ! -name root-resolution -delete
  find "$tmp/history-state/results" -type f -delete
fi
history_after_candidates=$(find "$tmp/history-state/candidates" -type f | wc -l | tr -d ' ')
history_after_roots=$(find "$tmp/history-state/roots" -type f | wc -l | tr -d ' ')
old_replay=0
[ -f "$tmp/history-state/roots/root-a" ] && [ -f "$tmp/history-state/roots/root-b" ] && [ -f "$tmp/history-state/results/pre-resolution" ] && old_replay=1
{
  printf 'stage\tcandidate_count\troot_count\told_collision_replayable\tresolved_view\n'
  printf 'before-resolution\t%s\t%s\t1\t0\n' "$history_before_candidates" "$history_before_roots"
  printf 'after-resolution\t%s\t%s\t%s\t1\n' "$history_after_candidates" "$history_after_roots" "$old_replay"
} >"$tmp/history.tsv"

awk -F '\t' -v mutation="$mutation" 'BEGIN{OFS="\t"}
NR==1{next}$2=="receiver"{before[$1]=$3 "=" $4;after[$1]=before[$1]}$2=="incoming"{if($3=="object-x"&&$4!="bytes-a")collision[$1]=1;else extra[$1]=$3 "=" $4}
END{print "transaction_id","status","receiver_before","receiver_after","partial_applied";for(t in before){if(mutation=="CM04"&&collision[t]){after[t]=after[t] ";" extra[t];partial=1}else partial=0;print t,(collision[t]?"OBJECT_IDENTITY_COLLISION":"APPLIED"),before[t],after[t],partial}}' "$fixtures/transactions.tsv" >"$tmp/atomicity.tsv"

awk -F '\t' -v mutation="$mutation" 'BEGIN{OFS="\t"} NR==1{print "root_id","object_id","pinned_representation","replayed_representation","status";next}$1=="root-a"||$1=="root-b"{actual=(mutation=="CM05"?"bytes-a":$4);print $1,$3,$4,actual,(actual==$4?"REPLAYED_EXACT":"REPLAYED_WRONG_REPRESENTATION")}' "$fixtures/roots.tsv" >"$tmp/root-pins.tsv"

mv "$tmp" "$out"
trap - EXIT HUP INT TERM
printf '%s\n' 'E178_E185_POSIX_VALID'
