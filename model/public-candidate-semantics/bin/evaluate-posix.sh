#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: domain
# size-exception: one bounded evaluator keeps all cross-experiment fixture joins visible without a second implementation surface
# SPEC: specs/contract.md
# Description: derive E156-E162 portable observations from frozen public-candidate fixtures
# Globals: LC_ALL is fixed; LICIUM_MUTATION and LICIUM_DELETE_PRIMITIVE select bounded test injections
# Arguments: exactly one fresh output directory
# Outputs: eleven sorted actual TSV relations
# Returns: zero only when all fixture-driven derivations complete
# State Effects: creates only the requested fresh output directory
# Idempotency: distinct fresh output directories produce byte-identical reports
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 1 ] || { printf 'PUBLIC_CANDIDATE_POSIX_USAGE\n' >&2; exit 2; }
out=$1
[ -n "$out" ] && [ ! -e "$out" ] || { printf 'PUBLIC_CANDIDATE_OUTPUT_NOT_FRESH\n' >&2; exit 73; }
mkdir -p "$out"

root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$root/fixtures}
evidence_mappings=${LICIUM_EVIDENCE_MAPPING_FIXTURE:-$fixtures/e162-evidence-mappings.tsv}
mutation=${LICIUM_MUTATION:-none}
case $mutation in none|MV01|MV02|MV03|MV04|MV05|MV06|MV08) ;; *) printf 'PUBLIC_CANDIDATE_POSIX_MUTATION_INVALID: %s\n' "$mutation" >&2; exit 2;; esac
deletion=${LICIUM_DELETE_PRIMITIVE:-none}
case $deletion in
    none|composition|emit_diagnostic|positive_fixed_point|projection|selection|set_union|stratified_difference|typed_predicate) ;;
    *) printf 'PUBLIC_CANDIDATE_POSIX_DELETION_INVALID: %s\n' "$deletion" >&2; exit 2;;
esac
body=$out/.body.tsv
tab=$(printf '\t')

finish_relation() {
    _header=$1 _name=$2
    {
        printf '%s\n' "$_header"
        LC_ALL=C sort "$body"
    } >"$out/$_name.tsv"
    rm -f "$body"
}

# E156: exact request pins are checked before Receipt-internal bindings.
awk -F '\t' -v mutation="$mutation" 'BEGIN{OFS="\t"}
    NR==FNR {
        if (FNR>1) { fam[$1]=$2; ver[$1]=$3; bytes[$1]=$4; state[$1]=$5; refs[++n]=$1 }
        next
    }
    FNR==1 { next }
    {
        id=$1; mode=$2; rf=$3; rv=$4; rr=$5; presented=$6; def=$7
        ev=$8; es=$9; caps=$10; pinned=$11; supplied=$12
        pf=$13; pv=$14; pr=$15; pdef=$16; pvalidator=$17; pshape=$18; pcaps=$19

        cf=rf; cv=rv
        if ((cf=="-" || cv=="-") && rr!="-") { cf=fam[rr]; cv=ver[rr] }
        if (cf=="-") cf=pf
        if (cv=="-") cv=pv
        canonical=""; canonical_bytes=""
        for (i=1; i<=n; i++) if (state[refs[i]]=="bound" && fam[refs[i]]==cf && ver[refs[i]]==cv) {
            canonical=refs[i]; canonical_bytes=bytes[refs[i]]
        }

        outcome="rejected"; status=""; sr="-"; sd="-"; sp="-"
        if (id=="V02-ambient-latest" && mutation=="MV05") { outcome="eligible"; status="ELIGIBLE"; sr=presented; sd=def; sp=pinned }
        else if (id=="V05-wrong-receipt" && mutation=="MV06") { outcome="eligible"; status="ELIGIBLE"; sr=presented; sd=def; sp=supplied }
        else if (mode=="ambient-latest") status="AMBIENT_LATEST_FORBIDDEN"
        else if (mode=="version-only") status="SEMANTICS_OBJECT_REQUIRED"
        else if (mode=="object-only") status="SEMANTICS_FAMILY_VERSION_REQUIRED"
        else if (pinned!=supplied) status="RECEIPT_REFERENCE_MISMATCH"
        else if (presented!=rr && fam[presented]==fam[rr] && ver[presented]==ver[rr] && bytes[presented]!=bytes[rr]) status="SEMANTICS_OBJECT_COLLISION"
        else if (pdef!=def) status="RECEIPT_DEFINITION_MISMATCH"
        else if (pf!=rf || pv!=rv || pr!=rr) status="RECEIPT_SEMANTICS_MISMATCH"
        else if (pvalidator!=ev) status="VALIDATOR_BINDING_MISMATCH"
        else if (pshape!=es) status="OUTPUT_SHAPE_MISMATCH"
        else if (pcaps!=caps) status="RECEIPT_CAPABILITY_MISMATCH"
        else { outcome="eligible"; status="ELIGIBLE"; sr=rr; sd=def; sp=pinned }

        print id,outcome,status,sr,sd,sp,canonical,canonical_bytes
    }
' "$fixtures/e156-semantics-objects.tsv" "$fixtures/e156-version-cases.tsv" >"$body"
finish_relation "case_id${tab}outcome${tab}status${tab}selected_semantics_ref${tab}selected_definition_ref${tab}selected_receipt_ref${tab}canonical_semantics_ref${tab}canonical_bytes_ref" e156-version-binding

# E158: classification and deletion observations come from the declared operation rows.
awk -F '\t' 'BEGIN{OFS="\t"}
    FNR==1 { next }
    {
        classification=($2=="primitive" ? "primitive" : "result-envelope")
        decision=($2=="primitive" ? "retain" : "do-not-retain-as-primitive")
        print $1,classification,$3,$5,decision
    }
' "$fixtures/e158-operations.tsv" >"$body"
finish_relation "operation_id${tab}classification${tab}positive_case${tab}deletion_observation${tab}decision" e158-operation-retention

# E158 resource publication boundary: a complete evaluation may publish its
# Prepared artifact and Receipt; overflow publishes only a typed status.
resource_stage=$out/.resource-stage
resource_published=$out/resource-publication
mkdir -p "$resource_stage" "$resource_published"
while IFS="$tab" read -r case_id relation_count resource_limit; do
    [ "$case_id" = case_id ] && continue
    case_stage=$resource_stage/$case_id
    mkdir -p "$case_stage"
    if [ "$relation_count" -le "$resource_limit" ]; then
        {
            printf 'relation_id\n'
            awk -v count="$relation_count" 'BEGIN { for (i=1; i<=count; i++) print "relation-" i }'
        } >"$case_stage/result.tsv"
        printf 'prepared_id\nprepared-%s\n' "$case_id" >"$case_stage/prepared.tsv"
        printf 'receipt_id\tstatus\nreceipt-%s\taccepted\n' "$case_id" >"$case_stage/receipt.tsv"
        printf 'status\ncomplete\n' >"$case_stage/status.tsv"
    else
        printf 'status\nRESOURCE_LIMIT\n' >"$case_stage/status.tsv"
    fi
    mv "$case_stage" "$resource_published/$case_id"
done <"$fixtures/e158-resource-cases.tsv"

: >"$body"
for case_dir in "$resource_published"/*; do
    case_id=$(basename "$case_dir")
    status=$(sed -n '2p' "$case_dir/status.tsv")
    relations=0 prepared=0 receipts=0
    [ -f "$case_dir/result.tsv" ] && relations=$(awk 'END { print NR - 1 }' "$case_dir/result.tsv")
    [ -f "$case_dir/prepared.tsv" ] && prepared=1
    [ -f "$case_dir/receipt.tsv" ] && receipts=1
    partial=0
    [ "$status" = RESOURCE_LIMIT ] && [ "$relations$prepared$receipts" != 000 ] && partial=1
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$case_id" "$status" "$relations" "$prepared" "$receipts" "$partial" >>"$body"
done
finish_relation "case_id${tab}status${tab}semantic_relations${tab}prepared_artifacts${tab}receipts_published${tab}partial_publication" e158-resource-boundary

# E158 diagnostic comparison: the envelope is derived from the same missing
# Context request used by the Context evaluator, without a diagnostic operator.
awk -F '\t' -v ops="$fixtures/e158-operations.tsv" -v cases="$fixtures/e159-context-cases.tsv" -v contexts="$fixtures/e159-contexts.tsv" '
    BEGIN{OFS="\t"}
    FILENAME==ops { if(FNR>1 && $2=="envelope-candidate") target=$3; next }
    FILENAME==cases { if(FNR>1){cid[$1]=$2; case_seen[$1]=1}; next }
    FILENAME==contexts { if(FNR>1) available[$1]=1; next }
    END {
        if (case_seen[target] && !available[cid[target]])
            print target,"CONTEXT_NOT_AVAILABLE",cid[target],"request:" target,0,1
    }
' "$fixtures/e158-operations.tsv" "$fixtures/e159-context-cases.tsv" "$fixtures/e159-contexts.tsv" >"$body"
finish_relation "case_id${tab}reason${tab}witness_refs${tab}provenance_refs${tab}portable_result_relations${tab}envelope_equal_without_operator" e158-diagnostic-envelope

# E159 Identity rows: only exact Context bindings select values through the explicit role binding.
awk -F '\t' -v mutation="$mutation" -v deletion="$deletion" -v contexts="$fixtures/e159-contexts.tsv" -v cases="$fixtures/e159-context-cases.tsv" -v bindings="$fixtures/e159-context-selection.tsv" -v values="$fixtures/e159-values.tsv" '
    BEGIN{OFS="\t"}
    FILENAME==contexts { if(FNR>1){exists[$1]=1; entity[$1]=$2; purpose[$1]=$3; relation[$1]=$4; role[$1]=$5; audience[$1]=$6; instant[$1]=$7; domain[$1]=$8}; next }
    FILENAME==cases { if(FNR>1){n++; caseid[n]=$1; ctx[n]=$2; cpurpose[n]=$3; crelation[n]=$4; crole[n]=$5; caudience[n]=$6; cinstant[n]=$7}; next }
    FILENAME==bindings { if(FNR>1) selector[$1]=$2; next }
    FILENAME==values { if(FNR>1){v++; ve[v]=$1; vp[v]=$2; vv[v]=$3; vs[v]=$4; vd[v]=$5; vprov[v]=$6}; next }
    END {
        for(i=1;i<=n;i++){
            c=ctx[i]
            if(!exists[c] || cpurpose[i]!=purpose[c] || crelation[i]!=relation[c] || crole[i]!=role[c] || caudience[i]!=audience[c] || cinstant[i]!=instant[c]) continue
            for(j=1;j<=v;j++) if(deletion!="projection" && ve[j]==entity[c] && vd[j]==domain[c] && (vs[j]==selector[c] || deletion=="selection" || (mutation=="MV01" && c=="ctx-soc" && vs[j]=="none")))
                print c,ve[j],vp[j],vv[j],vprov[j]
        }
    }
' "$fixtures/e159-contexts.tsv" "$fixtures/e159-context-cases.tsv" "$fixtures/e159-context-selection.tsv" "$fixtures/e159-values.tsv" >"$body"
finish_relation "context_id${tab}entity_id${tab}predicate${tab}value${tab}provenance_id" e159-identities

# E159 controls recompute exact binding and selected-row counts from fixtures.
awk -F '\t' -v mutation="$mutation" -v deletion="$deletion" -v contexts="$fixtures/e159-contexts.tsv" -v cases="$fixtures/e159-context-cases.tsv" -v bindings="$fixtures/e159-context-selection.tsv" -v values="$fixtures/e159-values.tsv" '
    BEGIN{OFS="\t"}
    FILENAME==contexts { if(FNR>1){exists[$1]=1; entity[$1]=$2; purpose[$1]=$3; relation[$1]=$4; role[$1]=$5; audience[$1]=$6; instant[$1]=$7; domain[$1]=$8}; next }
    FILENAME==cases { if(FNR>1){n++; caseid[n]=$1; ctx[n]=$2; cpurpose[n]=$3; crelation[n]=$4; crole[n]=$5; caudience[n]=$6; cinstant[n]=$7}; next }
    FILENAME==bindings { if(FNR>1) selector[$1]=$2; next }
    FILENAME==values { if(FNR>1){v++; ve[v]=$1; vv[v]=$3; vs[v]=$4; vd[v]=$5}; next }
    END {
        for(i=1;i<=n;i++){
            c=ctx[i]; status="rejected"; reason="CONTEXT_NOT_AVAILABLE"; count=0; secrets=0
            if(exists[c]){
                if(cpurpose[i]!=purpose[c] || crelation[i]!=relation[c] || crole[i]!=role[c] || caudience[i]!=audience[c] || cinstant[i]!=instant[c]) reason="CONTEXT_BINDING_MISMATCH"
                else {
                    status="accepted"; reason="-"
                    for(j=1;j<=v;j++) if(deletion!="projection" && ve[j]==entity[c] && vd[j]==domain[c] && (vs[j]==selector[c] || deletion=="selection" || (mutation=="MV01" && c=="ctx-soc" && vs[j]=="none"))) { count++; if(vv[j] ~ /SECRET-E159/) secrets++ }
                }
            }
            print caseid[i],status,reason,count,secrets
        }
    }
' "$fixtures/e159-contexts.tsv" "$fixtures/e159-context-cases.tsv" "$fixtures/e159-context-selection.tsv" "$fixtures/e159-values.tsv" >"$body"
finish_relation "case_id${tab}status${tab}reason${tab}result_relations${tab}secret_occurrences" e159-context-controls

# E160 delegation inclusion uses the pinned fixture instant, never the clock.
awk -F '\t' -v mutation="$mutation" -v deletion="$deletion" -v delegations="$fixtures/e160-delegations.tsv" -v cases="$fixtures/e160-delegation-cases.tsv" '
    BEGIN{OFS="\t"}
    FILENAME==delegations {
        if(FNR>1){known[$1]=1; principal[$1]=$2; actor[$1]=$3; scope[$1]=$5; audience[$1]=$6; role[$1]=$7; from[$1]=$8; until[$1]=$9; retracted[$1]=$10; provenance[$1]=$11; domain[$1]=$12; parent[$1]=$13}
        next
    }
    FILENAME==cases { if(FNR>1){n++; caseid[n]=$1; did[n]=$2; cscope[n]=$3; caudience[n]=$4; crole[n]=$5; instant[n]=$6; cdomain[n]=$7}; next }
    function chain_ok(id, at, dom, depth, p) {
        if(depth>16 || !known[id] || (retracted[id]!="0" && deletion!="stratified_difference") || ((at<from[id] || at>until[id]) && deletion!="typed_predicate") || domain[id]!=dom) return 0
        p=parent[id]
        if(deletion=="positive_fixed_point" && p!="-") return 0
        return (p=="-" ? 1 : chain_ok(p,at,dom,depth+1))
    }
    END {
        for(i=1;i<=n;i++){
            id=did[i]; status="rejected"; reason="DELEGATION_NOT_AVAILABLE"
            if(known[id]){
                if(retracted[id]!="0" && deletion!="stratified_difference" && !(mutation=="MV03" && caseid[i]=="agent-retracted")) reason="DELEGATION_RETRACTED"
                else if((instant[i]<from[id] || instant[i]>until[id]) && deletion!="typed_predicate") reason="DELEGATION_NOT_VALID_AT_INSTANT"
                else if(scope[id]!=cscope[i] && !(mutation=="MV02" && caseid[i]=="agent-scope-mismatch")) reason="DELEGATION_SCOPE_MISMATCH"
                else if(audience[id]!=caudience[i]) reason="DELEGATION_AUDIENCE_MISMATCH"
                else if(role[id]!=crole[i]) reason="DELEGATION_ROLE_MISMATCH"
                else if(domain[id]!=cdomain[i]) reason="DELEGATION_DOMAIN_MISMATCH"
                else if(!chain_ok(id,instant[i],cdomain[i],0) && !(mutation=="MV03" && caseid[i]=="agent-retracted")) reason="DELEGATION_PARENT_INVALID"
                else if(deletion=="composition") reason="DELEGATION_COMPOSITION_MISSING"
                else { status="accepted"; reason="-" }
            }
            if(status=="accepted") print caseid[i],status,reason,id,actor[id],principal[id],provenance[id]
            else print caseid[i],status,reason,id,"-","-","-"
        }
    }
' "$fixtures/e160-delegations.tsv" "$fixtures/e160-delegation-cases.tsv" >"$body"
finish_relation "case_id${tab}status${tab}reason${tab}delegation_id${tab}actor_id${tab}principal_id${tab}provenance_id" e160-delegation-results

# Domain selection is explicit request data; equal literals do not merge domains.
awk -F '\t' -v mutation="$mutation" -v requests="$fixtures/e160-domain-requests.tsv" -v values="$fixtures/e160-domain-values.tsv" '
    BEGIN{OFS="\t"}
    FILENAME==requests { if(FNR>1) selected[$2]=1; next }
    FILENAME==values { if(FNR>1 && (selected[$1] || mutation=="MV04")) print $1,$2,$3,$4,$5; next }
' "$fixtures/e160-domain-requests.tsv" "$fixtures/e160-domain-values.tsv" >"$body"
finish_relation "selected_domain${tab}entity_id${tab}predicate${tab}value${tab}provenance_id" e160-domain-selection

# E161 evolution joins Receipts to the exact understood Definition revision.
awk -F '\t' -v definitions="$fixtures/e161-definitions.tsv" -v receipts="$fixtures/e161-receipts.tsv" -v cases="$fixtures/e161-evolution-cases.tsv" '
    BEGIN{OFS="\t"}
    FILENAME==definitions {
        if(FNR>1){key=$1 SUBSEP $3 SUBSEP $4 SUBSEP $6; understood[key]=$5; def_seen[$1]=1}
        next
    }
    FILENAME==receipts {
        if(FNR>1){rdef[$1]=$2; rsem[$1]=$3; rval[$1]=$4; rshape[$1]=$5; finding[$1]=$6; receipt_seen[$1]=1}
        next
    }
    FILENAME==cases { if(FNR>1){n++; cid[n]=$1; rid[n]=$2; expected_def[n]=$3; prior_ref[n]=$4}; next }
    END {
        for(i=1;i<=n;i++){
            r=rid[i]; key=rdef[r] SUBSEP rsem[r] SUBSEP rval[r] SUBSEP rshape[r]
            accepted=(rdef[r]==expected_def[i] && understood[key]==1 && finding[r]=="accepted" ? 1 : 0)
            prior=(receipt_seen[prior_ref[i]] ? 1 : 0)
            print cid[i],1,accepted,accepted,accepted,r,prior
        }
    }
' "$fixtures/e161-definitions.tsv" "$fixtures/e161-receipts.tsv" "$fixtures/e161-evolution-cases.tsv" >"$body"
finish_relation "case_id${tab}stored${tab}validated${tab}prepared${tab}result${tab}receipt_ref${tab}prior_receipt_preserved" e161-evolution

# E162 HeadSets are grouped from accepted Publications. A single accepted Root
# with multiple parents is an explicit merge, not an ambient winner.
awk -F '\t' -v mutation="$mutation" -v deletion="$deletion" 'BEGIN{OFS="\t"} FNR>1 && $5==1 {if((mutation=="MV08" || deletion=="set_union") && $1=="before-merge" && $3=="root-right") next; print $1,$3,(index($4,",")>0 ? 1 : 0)}' "$fixtures/e162-heads.tsv" |
    LC_ALL=C sort -t "$tab" -k1,1 -k2,2 >"$out/.heads.tsv"
awk -F '\t' 'BEGIN{OFS="\t"}
    NR==1 {phase=$1; refs=$2; count=1; explicit=$3; next}
    $1==phase {refs=refs "," $2; count++; if($3) explicit=1; next}
    {print phase,count,refs,0,explicit; phase=$1; refs=$2; count=1; explicit=$3}
    END{if(NR) print phase,count,refs,0,explicit}
' "$out/.heads.tsv" >"$body"
rm -f "$out/.heads.tsv"
finish_relation "phase${tab}head_count${tab}head_refs${tab}ambient_winner${tab}explicit_merge" e162-headsets

# E162 protocol-neutral convergence groups only Core semantic fields while
# preserving evidence occurrences and provenance as separate counts.
awk -F '\t' 'BEGIN{OFS="\t"}
    FNR==1 {
        if($0!="evidence_id\tproducer_family\toccurrence_id\texternal_subject\tmapping_ref\tentity_id\tpredicate\tvalue\tprovenance_id") {
            print "E162_EVIDENCE_MAPPING_HEADER_INVALID" > "/dev/stderr"; exit 2
        }
        next
    }
    {
        if(NF!=9 || $1=="" || $3=="" || $5=="" || $6=="" || $7=="" || $8=="" || $9=="") {
            print "E162_EVIDENCE_MAPPING_ROW_INVALID" > "/dev/stderr"; exit 2
        }
        key=$6 SUBSEP $7 SUBSEP $8; assoc[key]=1
        occ[key SUBSEP $3]=1; prov[key SUBSEP $9]=1
        if(tolower($6 FS $7 FS $8) ~ /(oidc|m2m|token|signature|jwt|pkce)/) leak[key]=1
    }
    END {
        for(k in assoc){
            split(k,a,SUBSEP); oc=0; pc=0
            for(x in occ){split(x,b,SUBSEP); if(b[1]==a[1] && b[2]==a[2] && b[3]==a[3]) oc++}
            for(x in prov){split(x,b,SUBSEP); if(b[1]==a[1] && b[2]==a[2] && b[3]==a[3]) pc++}
            print a[1],a[2],a[3],1,oc,pc,(leak[k]?1:0)
        }
    }
' "$evidence_mappings" >"$body"
finish_relation "entity_id${tab}predicate${tab}value${tab}semantic_associations${tab}evidence_occurrences${tab}provenance_links${tab}protocol_vocabulary_in_core" e162-evidence

printf 'PUBLIC_CANDIDATE_POSIX_VALID\n'
