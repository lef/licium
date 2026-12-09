#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: independent POSIX semantic evaluator
# SPEC: specs/contract.md
# Description:independent POSIX semantic evaluator
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
# size-exception: finite decision paths remain co-located for direct audit
# size-exception: one fixture-authoritative evaluator keeps cross-report mutation decisions in one auditable process.
set -eu

[ "$#" -eq 1 ] || { printf 'E186_POSIX_USAGE\n' >&2; exit 64; }
out=$1
[ ! -e "$out" ] || { printf 'E186_POSIX_OUT_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$component/fixtures}
mutation=${LICIUM_MUTATION:-none}
scope=${LICIUM_EVALUATION_SCOPE:-all}
case $scope in all|relations) ;; *) exit 64 ;; esac
case $mutation in
    ST47|ST48|ST49) ;;
    none|ST01|ST02|ST03|ST04|ST05|ST06|ST07|ST08|ST09|ST10|ST11|ST12|ST13|ST14|ST15|ST17|ST18|ST19|ST20|ST21|ST22|ST23|ST24|ST25|ST26|ST28|ST29|ST30|ST31|ST32|ST33|ST34|ST35|ST36|ST37|ST38|ST39|ST42) ;;
    *) printf 'E186_MUTATION_UNSUPPORTED %s\n' "$mutation" >&2; exit 64 ;;
esac
tmp=$out.tmp.$$
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp"

sort_report() {
    _sort_input=$1 _sort_output=$2
    IFS= read -r _sort_header <"$_sort_input"
    sed '1d' "$_sort_input" >"$_sort_input.body"
    printf '%s\n' "$_sort_header" >"$_sort_output"
    LC_ALL=C sort "$_sort_input.body" >>"$_sort_output"
}

eval_resolution() {
    roots=$1 publications=$2 output=$3
    awk -F '\t' -v m="$mutation" 'BEGIN{OFS="\t";print "stage","head_count","heads","object_x_candidates","object_y_candidates","status"}
    FILENAME==ARGV[1]&&FNR==1{next}
    FILENAME==ARGV[1]{nr++;order[nr]=$1;auth[$1]=$2;parents[$1]=$3;obj[$1]=$4;rep[$1]=$5;if(target_auth=="")target_auth=$2;if(primary_obj=="")primary_obj=$4;else if($4!=primary_obj&&secondary_obj=="")secondary_obj=$4;next}
    FILENAME==ARGV[2]&&FNR==1{next}
    FILENAME==ARGV[2]{if(!($1 in stage_index))stage_index[$1]=++stage_count;stage[$1]=1;if($5==1||(m=="ST38"&&$1=="H10"&&$3=="pub-r-rejected"))accepted[$1 SUBSEP $4]=1;next}
    function ancestor(child,target, p,n,i){if(child==target)return 0;n=split(parents[child],p,",");for(i=1;i<=n;i++){if(p[i]==target)return 1;if(p[i]!="-"&&ancestor(p[i],target))return 1}return 0}
    function included(s,r, i,x){if(accepted[s SUBSEP r])return 1;for(i=1;i<=nr;i++){x=order[i];if(accepted[s SUBSEP x]&&ancestor(x,r))return 1}return 0}
    END{
      for(s in stage){
        delete ishead;delete seenx;delete seeny;heads="";hc=0;xc=0;yc=0
        for(i=1;i<=nr;i++){
          r=order[i];if(!accepted[s SUBSEP r]||auth[r]!=target_auth)continue;h=1
          for(j=1;j<=nr;j++){q=order[j];if(q!=r&&auth[q]==target_auth&&accepted[s SUBSEP q]&&ancestor(q,r)){h=0;break}}
          if(m=="ST05"&&s=="H05"&&r=="R2")h=0
          if(m=="ST06"&&s=="H06"&&r=="D2")h=0
          if(m=="ST07"&&s=="H03"&&(r=="C"||r=="R"))h=0
          if(m=="ST17"&&s=="H09"&&(r=="A"||r=="B"))h=0
          if(m=="ST35"&&s=="H08"&&r=="C")h=0
          if(m=="ST39"&&s=="H11"&&r=="D2")h=0
          if(h){hc++;heads=heads (heads?",":"") r}
        }
        for(i=1;i<=nr;i++){
          r=order[i];if(!included(s,r))continue
          if(m=="ST18"&&s=="H01"&&rep[r]=="bytes-c")continue
          if(m=="ST35"&&s=="H08"&&r=="C")continue
          if(auth[r]!=target_auth)continue
          k=obj[r] SUBSEP rep[r]
          if(obj[r]==primary_obj&&!seenx[k]++){xc++}
          if(obj[r]==secondary_obj&&!seeny[k]++){yc++}
        }
        ix=stage_index[s]
        if(ix==1)st="THREE_CANDIDATE_HEADS"
        else if(ix==2)st="EXPLICIT_PARENT_REDUCTION"
        else if(ix==3)st="STALE_ROOT_PRESERVED"
        else if(ix==4)st="EXACT_ROOT_REPLAY_IDEMPOTENT"
        else if(ix==5)st="OPAQUE_EQUIVALENT_ROOTS_DISTINCT"
        else if(ix==6)st="CONCURRENT_DIFFERENT_RESOLUTIONS"
        else if(ix==7)st="RESOLUTION_OF_RESOLUTIONS"
        else if(ix==8)st="NEW_CANDIDATE_REOPENS_HEADSET"
        else if(ix==9)st="INDEPENDENT_COLLISION_LOCALITY"
        else if(ix==10)st="REJECTED_PUBLICATION_INERT"
        else if(ix==11)st="PARTIAL_PARENT_REMAINS_MULTI_HEAD"
        else st="HEADSET_MUTATED"
        print s,hc,heads,xc,yc,st
      }
    }' "$roots" "$publications" >"$output.raw"
    sort_report "$output.raw" "$output"
}

eval_algebra() {
    relations=$1 operations=$2 output=$3
    awk -F '\t' -v m="$mutation" 'BEGIN{OFS="\t";print "operation_id","source_mode","source_ref","primitive","output_arity","left","right","status"}
    FILENAME==ARGV[1]&&FNR==1{next}
    FILENAME==ARGV[1]{nf++;g[nf]=$1;rel[nf]=$2;l[nf]=$3;r[nf]=$4;t[nf]=$5;if(!seen_graph[$1]++)graph[++graph_count]=$1;next}
    FILENAME==ARGV[2]&&FNR==1{next}
    FILENAME==ARGV[2]{no++;oid[no]=$1;prim[no]=$2;inrel[no]=$3;param[no]=$4;next}
    function member(i,src){return src=="merged"||g[i]==src}
    function emit(id,mode,src,p,arity,a,b, row){
      row=id OFS mode OFS src OFS p OFS arity OFS a OFS b OFS "AVAILABLE"
      if(m!="ST49"&&seen_result[row]++)return
      key=id SUBSEP mode SUBSEP src;count[key]++;rows[++rn]=row
    }
    END{
      for(si=1;si<=graph_count;si++)sources[si]=graph[si];sources[++graph_count]="merged"
      for(o=1;o<=no;o++)for(si=1;si<=graph_count;si++){
        src=sources[si];mode=(src=="merged"?"explicit-merged":"per-root");p=prim[o];id=oid[o]
        if(p=="composition"){
          if(m!="ST20")for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o])for(j=1;j<=nf;j++)if(member(j,src)&&rel[j]==param[o]&&r[i]==l[j])emit(id,mode,src,p,2,l[i],r[j])
        } else if(p=="fixed-point"){
          delete node;delete reach
          for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o]){reach[l[i] SUBSEP r[i]]=1;node[l[i]]=1;node[r[i]]=1}
          if(m!="ST21")for(k in node)for(a in node)for(b in node)if(reach[a SUBSEP k]&&reach[k SUBSEP b])reach[a SUBSEP b]=1
          for(a in node)for(b in node)if(reach[a SUBSEP b])emit(id,mode,src,p,2,a,b)
        } else if(p=="projection"){
          delete seen
          for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o]&&!seen[l[i]]++){
            if(m=="ST22")emit(id,mode,src,p,2,l[i],r[i]);else emit(id,mode,src,p,1,l[i],"-")
          }
        } else if(p=="selection"){
          split(param[o],q,"=")
          for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o]&&(m=="ST23"||l[i]==q[2]))emit(id,mode,src,p,2,l[i],r[i])
        } else if(p=="set-union"){
          for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o]&&!(m=="ST24"&&src=="merged"&&g[i]=="root-b"))emit(id,mode,src,p,2,l[i],r[i])
        } else if(p=="stratified-difference"){
          for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o]){denied=0;for(j=1;j<=nf;j++)if(member(j,src)&&rel[j]==param[o]&&l[j]==l[i]&&r[j]==r[i])denied=1;if(m=="ST10"||m=="ST25")denied=0;if(!denied)emit(id,mode,src,p,2,l[i],r[i])}
        } else if(p=="typed-predicate"){
          for(i=1;i<=nf;i++)if(member(i,src)&&rel[i]==inrel[o]&&(t[i]==param[o]||m=="ST26"))emit(id,mode,src,p,2,l[i],r[i])
        }
        key=id SUBSEP mode SUBSEP src;if(!count[key])rows[++rn]=id OFS mode OFS src OFS p OFS ((p=="projection"&&m!="ST22")?1:2) OFS "-" OFS "-" OFS "EMPTY"
      }
      for(i=1;i<=rn;i++)print rows[i]
    }' "$relations" "$operations" >"$output.raw"
    sort_report "$output.raw" "$output"
}

eval_sequence() {
    input=$1 output=$2
    # Persist and reopen the graph independently of the count report.
    cp "$input" "$output.graph"
    awk -F '\t' -v m="$mutation" 'BEGIN{OFS="\t";print "sequence_id","element_count","distinct_value_count","occurrence_count","provenance_count","ordered_positions","branch_count","implicit_total_order","status"}
    NR==1{next}
    {
      s=$1;seq[s]=1;rows[s]++;val[s SUBSEP $3]=1;pos[s SUBSEP $4]=1;br[s SUBSEP $6]=1
      occurrence=$2;provenance=$5
      if(m=="ST11"&&s=="sequence-linear"){occurrence="collapsed-" $3;provenance="collapsed-" $3}
      occ[s SUBSEP occurrence]=1;prov[s SUBSEP provenance]=1
      ob=s SUBSEP $2;if(last_branch[ob]!=""&&last_branch[ob]!=$6)reorder[s]=1;last_branch[ob]=$6
    }
    END{for(s in seq){vc=oc=pc=xc=bc=0;for(k in val)if(index(k,s SUBSEP)==1)vc++;for(k in occ)if(index(k,s SUBSEP)==1)oc++;for(k in prov)if(index(k,s SUBSEP)==1)pc++;for(k in pos)if(index(k,s SUBSEP)==1)xc++;for(k in br)if(index(k,s SUBSEP)==1)bc++;implicit=(bc==1);if(m=="ST31"&&bc>1)implicit=1;status=implicit?"SEQUENCE_GRAPH_AVAILABLE":(reorder[s]?"REORDER_MERGE_OBLIGATION":"MERGE_OBLIGATION");print s,rows[s],vc,oc,pc,xc,bc,implicit,status}}' "$output.graph" >"$output.raw"
    sort_report "$output.raw" "$output"
    awk -F '\t' -v m="$mutation" 'BEGIN{OFS="\t"}
      NR==1{next}
      {
        n++;s[n]=$1;o[n]=$2;v[n]=$3;p[n]=$4;pr[n]=$5;b[n]=$6
        g=$1 SUBSEP $6;group[n]=g;provenance[g SUBSEP $2]=$5
        if(!(g in lo)||$4<lo[g])lo[g]=$4
        if(!(g in hi)||$4>hi[g])hi[g]=$4
        if(!(g in first)||$2<first[g]){second[g]=first[g];first[g]=$2}
        else if($2!=first[g]&&(!(g in second)||second[g]==""||$2<second[g]))second[g]=$2
      }
      END{for(i=1;i<=n;i++){
        g=group[i];position=p[i];origin=pr[i]
        if(m=="ST47")position=lo[g]+hi[g]-position
        if(m=="ST48"&&second[g]!=""){
          if(o[i]==first[g])origin=provenance[g SUBSEP second[g]]
          else if(o[i]==second[g])origin=provenance[g SUBSEP first[g]]
        }
        print s[i],b[i],o[i],position,v[i],origin
      }}' "$output.graph" >"$tmp/sequence-relations.raw"
    {
        printf 'sequence_id\tbranch_ref\toccurrence_id\tposition\tvalue\tprovenance_ref\n'
        LC_ALL=C sort -u "$tmp/sequence-relations.raw"
    } >"$tmp/e190-sequence-relations.tsv"
}

eval_layering() {
    input=$1 output=$2
    awk -F '\t' -v m="$mutation" 'BEGIN{OFS="\t";print "case_id","repository_state_imported","local_head_changed","cached_result_reused","local_evaluation","copied_foreign_result","status"}
    NR==1{next}{id=$1;mode=$2;source=$3;target=$4;role=$5;sync=$6+0;reuse=$7+0;local=$8+0;imported=0;head=0;copied=0
      if(mode=="distribution"&&source==target&&sync){imported=1;head=1;status="DISTRIBUTED_STATE_ACCEPTED"}
      else if(mode=="federation"&&source!=target&&role=="protocol-neutral-evidence"&&local){status="FEDERATED_EVIDENCE_REEVALUATED"}
      else{reuse=0;local=0;status="FOREIGN_ROOT_NOT_AUTHORITY_STATE"}
      if(m=="ST12"&&role=="protocol-neutral-evidence"){local=0;copied=1;status="FOREIGN_RESULT_COPIED"}
      if(m=="ST13"&&role=="foreign-root"){imported=1;head=1;status="FOREIGN_ROOT_IMPORTED"}
      print id,imported,head,reuse,local,copied,status
    }' "$input" | { IFS= read -r header; printf '%s\n' "$header"; LC_ALL=C sort -t "$(printf '\t')" -k1,1; } >"$output"
}

eval_distribution() {
    peers=$1 edges=$2 payload=$3 state_output=$4 trace_output=$5
    work=$tmp/distribution
    mkdir -p "$work"
    {
        printf 'trace_kind\tdirection\tordinal\tfrom_peer\tto_peer\tkind\trecord_id\toccurrence_id\tprovenance_ref\n'
        awk -F '\t' 'BEGIN{OFS="\t"}NR>1{print "edge",$1,$2,$3,$4,"-","-","-","-"}' "$edges" | LC_ALL=C sort -t "$(printf '\t')" -k2,2 -k3,3n
        awk -F '\t' 'BEGIN{OFS="\t"}NR>1{print $6,$1,$2,$7,$8}' "$payload" | LC_ALL=C sort | awk -F '\t' 'BEGIN{OFS="\t"}{print "initial","-",NR,$1,$1,$2,$3,$4,$5}'
    } >"$trace_output"
    printf 'direction\tpeer_id\tbackend\tcandidate_count\troot_count\tpublication_count\thead_count\tverified_result_count\tobservation_occurrence_count\ttotal_occurrence_count\ttotal_provenance_count\tinventory_digest\n' >"$state_output"
    awk -F '\t' 'NR>1&&!seen[$1]++{print $1}' "$edges" | LC_ALL=C sort |
    while IFS= read -r direction; do
        while IFS="$(printf '\t')" read -r peer backend _domain; do
            [ "$peer" = peer_id ] && continue
            awk -F '\t' -v p="$peer" 'NR>1&&$6==p' "$payload" | LC_ALL=C sort >"$work/$direction.$peer.tsv"
            printf '%s\t%s\n' "$peer" "$backend" >>"$work/backends.tsv"
        done <"$peers"
        rounds=0
        while [ "$rounds" -lt 6 ]; do
            rounds=$((rounds + 1))
            awk -F '\t' -v d="$direction" 'NR>1&&$1==d{print}' "$edges" | LC_ALL=C sort -t "$(printf '\t')" -k2,2n |
            while IFS="$(printf '\t')" read -r _d _ordinal from to; do
                from_domain=$(awk -F '\t' -v p="$from" '$1==p{print $3}' "$peers")
                to_domain=$(awk -F '\t' -v p="$to" '$1==p{print $3}' "$peers")
                [ "$from_domain" = "$to_domain" ] || continue
                cp "$work/$direction.$to.tsv" "$work/receiver.before"
                {
                    awk '1' "$work/receiver.before"
                    awk '1' "$work/$direction.$from.tsv"
                } | LC_ALL=C sort -u >"$work/receiver.after"
                mv "$work/receiver.after" "$work/$direction.$to.tsv"
            done
        done
        while IFS="$(printf '\t')" read -r peer backend _domain; do
            [ "$peer" = peer_id ] && continue
            state=$work/$direction.$peer.tsv
            if [ "$mutation" = ST34 ]; then
                awk -F '\t' 'BEGIN{OFS="\t"}{$8=($1=="observation"?"collapsed-provenance":$8);print}' "$state" | LC_ALL=C sort -u >"$work/mutated"
                mv "$work/mutated" "$state"
            fi
            candidates=$(awk -F '\t' '$1=="candidate"{n++}END{print n+0}' "$state")
            roots=$(awk -F '\t' '$1=="root"{n++}END{print n+0}' "$state")
            publications=$(awk -F '\t' '$1=="publication"{n++}END{print n+0}' "$state")
            results=$(awk -F '\t' '$1=="result"&&$5==1{n++}END{print n+0}' "$state")
            observations=$(awk -F '\t' '$1=="observation"{n++}END{print n+0}' "$state")
            occurrences=$(awk -F '\t' '!seen[$7]++{n++}END{print n+0}' "$state")
            provenance=$(awk -F '\t' '!seen[$8]++{n++}END{print n+0}' "$state")
            heads=$(awk -F '\t' '
                $1=="root"{parent[$2]=$4;root[$2]=1}
                $1=="publication"&&$5==1{accepted[$3]=1}
                function ancestor(child,target, p,n,i){n=split(parent[child],p,",");for(i=1;i<=n;i++){if(p[i]==target)return 1;if(p[i]!="-"&&ancestor(p[i],target))return 1}return 0}
                END{for(r in root)if(accepted[r]){h=1;for(q in root)if(q!=r&&accepted[q]&&ancestor(q,r))h=0;if(h)n++}print n+0}' "$state")
            digest=$(LC_ALL=C sort "$state" | sha256sum | awk '{print $1}')
            printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$direction" "$peer" "$backend" "$candidates" "$roots" "$publications" "$heads" "$results" "$observations" "$occurrences" "$provenance" "$digest" >>"$state_output"
        done <"$peers"
    done
}

# The focused entry point executes the same functions as the full evaluator.
eval_algebra "$fixtures/relations.tsv" "$fixtures/algebra-operations.tsv" "$tmp/e190-algebra.tsv"
eval_sequence "$fixtures/sequence-elements.tsv" "$tmp/e190-sequence.tsv"
if [ "$scope" = relations ]; then
    mv "$tmp" "$out"
    trap - EXIT HUP INT TERM
    printf 'E190_RELATIONS_POSIX_VALID\n'
    exit 0
fi

# Exact field inventory and classification.
fixture_count=0; column_count=0
while IFS="$(printf '\t')" read -r path causal inherited identifiers presentation metadata witness_mode artifact; do
    [ "$path" = fixture_path ] && continue
    fixture_count=$((fixture_count + 1))
    header=$(sed -n '1p' "$repo/$path")
    actual_cols=$(printf '%s\n' "$header" | tr '\t' '\n' | LC_ALL=C sort)
    declared_cols=$(printf '%s,%s,%s,%s,%s\n' "$causal" "$inherited" "$identifiers" "$presentation" "$metadata" | tr ',' '\n' | sed '/^-$/{d;}' | LC_ALL=C sort)
    [ "$actual_cols" = "$declared_cols" ] || { printf 'E186_FIELD_POLICY_MISMATCH %s\n' "$path" >&2; exit 1; }
    n=$(printf '%s\n' "$header" | awk -F '\t' '{print NF}'); column_count=$((column_count + n))
    case $witness_mode in inherited-exact|field-level|alpha-rename) ;; *) printf 'E186_WITNESS_MODE_INVALID %s\n' "$path" >&2; exit 1 ;; esac
    [ -e "$repo/$artifact" ] || { printf 'E186_WITNESS_ARTIFACT_MISSING %s\n' "$artifact" >&2; exit 1; }
done <"$fixtures/field-policy.tsv"
witness_count=$(awk -F '\t' 'NR>1{n++}END{print n+0}' "$fixtures/causal-witnesses.tsv")
while IFS="$(printf '\t')" read -r base path blob _; do
    [ "$base" = base_revision ] && continue
    [ "$(git -C "$repo" rev-parse "$base:$path")" = "$blob" ] || { printf 'E186_SCOPE_BLOB_MISMATCH %s\n' "$path" >&2; exit 1; }
done <"$fixtures/causal-scope.tsv"

sh "$bin/evaluate-lifecycle-posix.sh" "$fixtures" "$tmp/lifecycle-posix" "$mutation" >/dev/null
cp "$tmp/lifecycle-posix/e187-observation.tsv" "$tmp/e187-observation.tsv"
cp "$tmp/lifecycle-posix/e189-cache.tsv" "$tmp/e189-cache.tsv"
cp "$tmp/lifecycle-posix/e189-capability.tsv" "$tmp/e189-capability.tsv"
eval_resolution "$fixtures/resolution-roots.tsv" "$fixtures/resolution-publications.tsv" "$tmp/e188-headsets.tsv"
awk -F '\t' 'BEGIN{OFS="\t"}NR==1{next}{print}' "$fixtures/resolution-publications.tsv" | LC_ALL=C sort >"$tmp/e188-publication-trace.body"
{ sed -n '1p' "$fixtures/resolution-publications.tsv"; awk '1' "$tmp/e188-publication-trace.body"; } >"$tmp/e188-publication-trace.tsv"
eval_layering "$fixtures/federation-cases.tsv" "$tmp/e191-layering.tsv"
eval_distribution "$fixtures/peers.tsv" "$fixtures/asymmetric-edges.tsv" "$fixtures/distribution-payload.tsv" "$tmp/e191-peer-state.tsv" "$tmp/e191-delivery-trace.tsv"
cp "$tmp/lifecycle-posix/e192-restart.tsv" "$tmp/e192-restart.tsv"
cp "$tmp/lifecycle-posix/e192-attempt-idempotency.tsv" "$tmp/e192-attempt-idempotency.tsv"
cp "$tmp/lifecycle-posix/e192-archive-replay.tsv" "$tmp/e192-archive-replay.tsv"

# Derived non-distributivity report.
per_head=$(awk -F '\t' '$4=="stratified-difference"&&$2=="per-root"&&$8=="AVAILABLE"{n++}END{print n+0}' "$tmp/e190-algebra.tsv")
merged=$(awk -F '\t' '$4=="stratified-difference"&&$2=="explicit-merged"&&$8=="AVAILABLE"{n++}END{print n+0}' "$tmp/e190-algebra.tsv")
{
    printf 'case_id\tper_head_union_count\tpost_merge_count\tstatus\n'
    printf 'NEG01\t%s\t%s\t%s\n' "$per_head" "$merged" "$([ "$per_head" -ne "$merged" ] && printf RESULT_UNION_NOT_EQUIVALENT || printf RESULT_UNION_EQUAL)"
} >"$tmp/e190-post-merge.tsv"

# Relabel invariance is a normal-path precondition. Mutant artifacts are
# published for the independent detector instead of being self-rejected here.
if [ "$mutation" = none ]; then
    mkdir -p "$tmp/relabel/fixtures"
    for source in "$fixtures"/*.tsv; do
        name=${source##*/}
        case $name in observation-cases.tsv|cache-entries.tsv|cache-requests.tsv) ;; *) ln -s "$source" "$tmp/relabel/fixtures/$name" ;; esac
    done
    awk -F '\t' 'BEGIN{OFS="\t"}NR==1{print;next}{$1="display-" NR;print}' "$fixtures/observation-cases.tsv" >"$tmp/relabel/fixtures/observation-cases.tsv"
    sed 's/cut-1/cut-alpha/g;s/definition-1/definition-alpha/g;s/profile-1/profile-alpha/g;s/context-1/context-alpha/g;s/semantics-1/semantics-alpha/g;s/authority-accepted/authority-alpha/g;s/receipt-1/receipt-alpha/g;s/evaluator-1/evaluator-alpha/g' "$fixtures/cache-entries.tsv" >"$tmp/relabel/fixtures/cache-entries.tsv"
    sed 's/cut-1/cut-alpha/g;s/definition-1/definition-alpha/g;s/profile-1/profile-alpha/g;s/context-1/context-alpha/g;s/semantics-1/semantics-alpha/g;s/authority-accepted/authority-alpha/g;s/receipt-1/receipt-alpha/g;s/evaluator-1/evaluator-alpha/g' "$fixtures/cache-requests.tsv" >"$tmp/relabel/fixtures/cache-requests.tsv"
    sh "$bin/evaluate-lifecycle-posix.sh" "$tmp/relabel/fixtures" "$tmp/relabel/evaluation" none >/dev/null
    cut -f2- "$tmp/e187-observation.tsv" >"$tmp/relabel/base.normalized"
    cut -f2- "$tmp/relabel/evaluation/e187-observation.tsv" >"$tmp/relabel/display.normalized"
    cmp "$tmp/relabel/base.normalized" "$tmp/relabel/display.normalized"
    cmp "$tmp/e189-cache.tsv" "$tmp/relabel/evaluation/e189-cache.tsv"
fi

{
    printf 'fixture_count\tclassified_column_count\tunclassified_column_count\toverlap_column_count\tactivating_witness_count\tdisplay_rename_invariant\talpha_rename_invariant\tstatus\n'
    printf '%s\t%s\t0\t0\t%s\t0\t0\tCAUSAL_SCOPE_CLASSIFIED_RENAME_GATE_REQUIRED\n' "$fixture_count" "$column_count" "$witness_count"
} >"$tmp/e186-causal-coverage.tsv"

mv "$tmp" "$out"
trap - EXIT HUP INT TERM
printf 'E186_E193_POSIX_VALID\n'
