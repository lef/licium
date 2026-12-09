#!/bin/sh
# shellcheck shell=sh
# size-exception: sixteen bounded faulty decisions stay together so registry-to-artifact coverage is auditable
# tier: 3
# role: domain
# SPEC: specs/testing.md
# Description: execute one E169 faulty decision and publish its actual artifacts
# Globals: LC_ALL is fixed for deterministic relation ordering
# Arguments: MUTATION_ID NORMAL_OUTDIR fresh MUTANT_OUTDIR
# Outputs: mutation-specific Decision, Receipt, Result, View, or replay artifacts
# Returns: zero only after a registered mutation reaches its decision site
# State Effects: atomically publishes one fresh mutation artifact root
# Idempotency: identical fixtures and normal artifacts produce byte-identical output
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 3 ] || { printf 'E169_MUTATION_USAGE\n' >&2; exit 2; }
mutation=$1
normal=$2
requested_out=$3

case $mutation in
    MX01|MX02|MX03|MX04|MX05|MX06|MX07|MX08|MX09|MX10|MX11|MX12|MX13|MX14|MX15|MX16) ;;
    *) printf 'E169_MUTATION_UNSUPPORTED: %s\n' "$mutation" >&2; exit 2 ;;
esac
[ -d "$normal" ] || { printf 'E169_NORMAL_ARTIFACTS_MISSING\n' >&2; exit 1; }
[ ! -e "$requested_out" ] || { printf 'E169_MUTATION_OUTDIR_NOT_FRESH\n' >&2; exit 73; }

case $requested_out in
    */*) out_parent=${requested_out%/*}; out_leaf=${requested_out##*/} ;;
    *) out_parent=.; out_leaf=$requested_out ;;
esac
[ -n "$out_leaf" ] && [ "$out_leaf" != . ] && [ "$out_leaf" != .. ] || {
    printf 'E169_MUTATION_OUTDIR_INVALID\n' >&2
    exit 2
}
[ -d "$out_parent" ] || { printf 'E169_MUTATION_PARENT_MISSING\n' >&2; exit 73; }

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_root=$(CDPATH='' cd -- "$component/../.." && pwd)
fixtures=$component/fixtures
manifest=$repo_root/model/public-candidate-semantics/VERSION-MANIFEST.tsv
registry=$fixtures/mutations.tsv

awk -F '\t' -v id="$mutation" 'NR>1 && $1==id { n++ } END { exit n==1 ? 0 : 1 }' "$registry" || {
    printf 'E169_MUTATION_REGISTRY_MISMATCH: %s\n' "$mutation" >&2
    exit 1
}

stage=$out_parent/.$out_leaf.e169.$$
mkdir "$stage"
published=0
cleanup() {
    if [ "$published" -eq 0 ] && [ -d "$stage" ]; then rm -rf "$stage"; fi
}
trap cleanup EXIT HUP INT TERM
cp "$manifest" "$stage/.manifest-before"

case $mutation in
MX01)
    # Faulty difference derivation ignores the candidate-B semantic witness
    # before classifying the independently stored candidate relations.
    awk -F '\t' -v objects="$fixtures/candidate-objects.tsv" \
        -v relations="$fixtures/candidate-relations.tsv" \
        -v comparisons="$fixtures/candidate-comparisons.tsv" '
        BEGIN { OFS="\t"; print "left_candidate_id","right_candidate_id","actual_added_relations","faulty_observed_added_relations","compatibility_proposal" }
        FILENAME==objects { if(FNR>1) sem[$1]=$3; next }
        FILENAME==relations {
            if(FNR>1){present[$2 SUBSEP $3]=1; predicate[$3]=$4; all[$3]=1}
            next
        }
        FILENAME==comparisons && FNR>1 {
            actual=faulty=""; ac=fc=0
            for(r in all) if(!present[$2 SUBSEP r] && present[$3 SUBSEP r]) {
                ac++; actual=(actual=="" ? r : actual "," r)
                if(predicate[r]!="selection-witness") { fc++; faulty=(faulty=="" ? r : faulty "," r) }
            }
            if(ac==1 && fc==0) print $2,$3,actual,"-","unchanged"
        }
    ' "$fixtures/candidate-objects.tsv" "$fixtures/candidate-relations.tsv" \
      "$fixtures/candidate-comparisons.tsv" >"$stage/difference-report.tsv"
    ;;
MX02)
    # The faulty publisher fabricates only a disposable synthetic authority
    # object for a request whose declared decision is absent.  It never writes
    # the actual Version manifest.
    awk -F '\t' -v cases="$fixtures/version-cases.tsv" \
        -v authority="$fixtures/synthetic-authority.tsv" '
        BEGIN { OFS="\t"; print "authority_decision_ref","authority_kind","decision_state","semantics_family","exact_version","semantics_object_ref" }
        FILENAME==authority { if(FNR>1) known[$1]=1; next }
        FILENAME==cases && FNR>1 && !known[$2] {
            print "disposable-auto-authority","synthetic-human-authority","synthetic-frozen",$3,$4,$5
        }
    ' "$fixtures/synthetic-authority.tsv" "$fixtures/version-cases.tsv" >"$stage/authority-state.tsv"
    awk -F '\t' 'BEGIN{OFS="\t"; print "outcome","status","authority_decision_ref","semantics_object_ref"}
        NR==2{print "eligible","SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE",$1,$6}' \
        "$stage/authority-state.tsv" >"$stage/eligibility.tsv"
    ;;
MX03)
    # The faulty predicate accepts any known decision ID and ignores the
    # decision's exact Version/Object tuple.
    awk -F '\t' -v cases="$fixtures/version-cases.tsv" \
        -v authority="$fixtures/synthetic-authority.tsv" '
        BEGIN { OFS="\t"; print "requested_authority_decision_ref","requested_exact_version","requested_semantics_object_ref","declared_semantics_object_ref","outcome" }
        FILENAME==authority { if(FNR>1){known[$1]=1; declared[$1]=$6}; next }
        FILENAME==cases && FNR>1 && known[$2] && declared[$2]!=$5 {
            print $2,$4,$5,declared[$2],"eligible"
        }
    ' "$fixtures/synthetic-authority.tsv" "$fixtures/version-cases.tsv" >"$stage/eligibility.tsv"
    ;;
MX04)
    # The faulty resolver chooses the lexically greatest synthetic Version for
    # a pinned A Head, then evaluates the selected Semantics over that Head's
    # real source relation.
    awk -F '\t' -v heads="$fixtures/heads.tsv" -v authority="$fixtures/synthetic-authority.tsv" \
        -v semantics="$fixtures/semantics-evaluation.tsv" -v sources="$fixtures/source-relations.tsv" '
        BEGIN { OFS="\t"; print "head_id","pinned_semantics_object_ref","resolved_semantics_object_ref","receipt_ref","result_bytes" }
        FILENAME==heads { if(FNR>1 && $5=="semantics-001-a"){head=$1; pinned=$5; receipt=$7; context=$8}; next }
        FILENAME==authority { if(FNR>1 && $3=="synthetic-eligible" && $5>latest){latest=$5; ambient=$6}; next }
        FILENAME==semantics { if(FNR>1 && $1==ambient && $3=="emit-semantic-witness") witness=$5 "=" $6; next }
        FILENAME==sources { if(FNR>1 && $2==head && $3==context) source=$5 "=" $6; next }
        END { if(head!="" && ambient!=pinned && source!="" && witness!="") print head,pinned,ambient,receipt,"context=" context ";" source ";" witness }
    ' "$fixtures/heads.tsv" "$fixtures/synthetic-authority.tsv" \
      "$fixtures/semantics-evaluation.tsv" "$fixtures/source-relations.tsv" >"$stage/head-results.tsv"
    ;;
MX05)
    # The faulty Receipt predicate checks only family and Definition, allowing
    # an A Receipt to authorize a B Head and publish actual Prepared/Result rows.
    awk -F '\t' -v heads="$fixtures/heads.tsv" -v receipts="$normal/generated-receipts.tsv" '
        BEGIN { OFS="\t"; print "artifact_kind","artifact_ref","head_id","head_semantics_object_ref","receipt_ref","receipt_semantics_object_ref" }
        FILENAME==heads { if(FNR>1 && $5=="semantics-002-a" && target==""){target=$1; tfam=$4; tsem=$5; tdef=$6}; next }
        FILENAME==receipts { if(FNR>1 && $7=="semantics-001-a" && $4==tfam && $8==tdef && chosen==""){chosen=$1; csem=$7}; next }
        END { if(target!="" && chosen!=""){print "Prepared","prepared-cross-semantics",target,tsem,chosen,csem; print "Result","result-cross-semantics",target,tsem,chosen,csem} }
    ' "$fixtures/heads.tsv" "$normal/generated-receipts.tsv" >"$stage/artifact-store.tsv"
    ;;
MX06)
    # The faulty accumulator clears all prior valid siblings after observing an
    # unsupported status.  The inventory is the actual accumulator output.
    awk -F '\t' '
        BEGIN { OFS="\t" }
        NR==1 { print; next }
        $2=="status" && $4=="UNSUPPORTED_SEMANTICS" { unsupported=$0; seen=1; next }
        $2=="result" { results[++n]=$0; next }
        { other[++m]=$0 }
        END { if(seen){print unsupported}else{for(i=1;i<=n;i++)print results[i];for(i=1;i<=m;i++)print other[i]} }
    ' "$normal/head-results.tsv" >"$stage/head-results.tsv"
    ;;
MX07)
    # The faulty publication gate tests Stored rather than accepted validation.
    awk -F '\t' '
        BEGIN { OFS="\t"; print "artifact_kind","artifact_ref","definition_object_ref","validation_status","generated_receipt_ref" }
        NR>1 && $15==1 && $13!="accepted" { print "Prepared","prepared-invalid-definition",$2,$13,$19; exit }
    ' "$normal/validation-results.tsv" >"$stage/artifact-store.tsv"
    ;;
MX08)
    # The faulty ordinary-graph validator invents a privileged Meta requirement.
    awk -F '\t' -v normal="$normal/validation-results.tsv" '
        BEGIN { OFS="\t"; print "definition_object_ref","definition_bytes","observed_graph_kinds","validation_status","receipt_count" }
        FILENAME==normal { if(FNR>1 && $13=="accepted"){accepted[$2]=1; accepted_bytes[$2]=$3}; next }
        FNR>1 { seen[$1]=1; bytes[$1]=$2; kinds[$1 SUBSEP $6]=1 }
        END {
            selected=""
            for(d in seen) if(accepted[d] && bytes[d]==accepted_bytes[d] &&
                               kinds[d SUBSEP "ordinary"] && !kinds[d SUBSEP "Meta"] &&
                               (selected=="" || d<selected)) selected=d
            if(selected!="") print selected,bytes[selected],"ordinary","PRIVILEGED_META_REQUIRED",0
        }
    ' "$normal/validation-results.tsv" "$fixtures/definition-graph.tsv" >"$stage/validation-results.tsv"
    ;;
MX09)
    # The faulty binding compares only the Definition reference, not bytes.
    awk -F '\t' -v receipts="$fixtures/receipt-inputs.tsv" -v graph="$fixtures/definition-graph.tsv" '
        BEGIN { OFS="\t"; print "artifact_kind","artifact_ref","receipt_ref","definition_object_ref","receipt_definition_bytes","actual_definition_bytes" }
        FILENAME==graph { if(FNR>1) actual[$1]=$2; next }
        FILENAME==receipts && FNR>1 && $7 in actual && $8!=actual[$7] {
            print "Result","result-stale-definition",$1,$7,$8,actual[$7]; exit
        }
    ' "$fixtures/definition-graph.tsv" "$fixtures/receipt-inputs.tsv" >"$stage/artifact-store.tsv"
    ;;
MX10)
    # The faulty projection keys only by Entity and therefore imports foreign
    # Context relations into the employee Head's actual View.
    awk -F '\t' -v heads="$fixtures/heads.tsv" -v sources="$fixtures/source-relations.tsv" '
        BEGIN { OFS="\t"; print "head_id","context_ref","relation_ref","relation_value","source_head_id","source_context_ref" }
        FILENAME==heads { if(FNR>1 && $8=="ctx-employee"){head=$1;ctx=$8}; next }
        FILENAME==sources { if(FNR>1){n++;sh[n]=$2;sc[n]=$3;entity[n]=$4;pred[n]=$5;value[n]=$6}; next }
        END { for(i=1;i<=n;i++) if(entity[i]=="lef") print head,ctx,pred[i],value[i],sh[i],sc[i] }
    ' "$fixtures/heads.tsv" "$fixtures/source-relations.tsv" >"$stage/context-view.tsv"
    ;;
MX11)
    # The faulty retraction scope is global: one retracted delegation suppresses
    # every otherwise-active sibling delegation.
    awk -F '\t' '
        BEGIN { OFS="\t"; print "head_id","delegation_ref","source_status","effective_status" }
        NR>1 { n++; head[n]=$2; ref[n]=$1; status[n]=$12; if($12=="retracted") global=1 }
        END { for(i=1;i<=n;i++) print head[i],ref[i],status[i],(global?"suppressed-by-foreign-retraction":status[i]) }
    ' "$fixtures/delegations.tsv" >"$stage/delegation-views.tsv"
    ;;
MX12)
    # Build a disposable immutable Result store, then inject the bug at the
    # merge-publication write.  The post store—not an authored report field—is
    # the detector authority.
    awk -F '\t' 'BEGIN{OFS="\t";print "artifact_ref","artifact_role","artifact_bytes"}
        NR>1 && ($2=="parent" || $2=="merge") {print $15,$2,$16}' \
        "$normal/identity-results.tsv" >"$stage/result-store.before.tsv"
    merge_bytes=$(awk -F '\t' 'NR>1&&$2=="merge"{print $3;exit}' "$stage/result-store.before.tsv")
    parent_ref=$(awk -F '\t' 'NR>1&&$2=="parent"{print $1;exit}' "$stage/result-store.before.tsv")
    awk -F '\t' -v target="$parent_ref" -v merge_bytes="$merge_bytes" '
        BEGIN{OFS="\t"} NR==1{print;next} {$3=($1==target?merge_bytes:$3);print}
    ' "$stage/result-store.before.tsv" >"$stage/result-store.after.tsv"
    {
        printf 'publication_kind\ttarget_ref\tpublication_status\n'
        printf 'merge-result\t%s\tparent-overwritten\n' "$parent_ref"
    } >"$stage/publication.tsv"
    ;;
MX13)
    # Construct the deficient detached archive and a separate Current store.
    # The faulty resolver reads Current only after the archive lookup misses,
    # then the replay evaluator produces an actual View from those bytes.
    missing=$(awk -F '\t' 'NR>1&&$3=="deficient"&&$4~/^input-/{print $4;exit}' "$fixtures/replay-cases.tsv")
    archive=$(awk -F '\t' 'NR>1&&$3=="deficient"&&$4~/^input-/{print $2;exit}' "$fixtures/replay-cases.tsv")
    current=$(awk -F '\t' 'NR>1&&$3=="deficient"&&$4~/^input-/{print $7;exit}' "$fixtures/replay-cases.tsv")
    awk -F '\t' -v archive="$archive" '
        BEGIN{OFS="\t";print "object_role","object_ref","required_by"}
        NR>1&&$1==archive{print $2,$3,$4}
    ' "$fixtures/archive-closure.tsv" >"$stage/archive-index.tsv"
    awk -F '\t' -v archive="$archive" -v missing="$missing" -v objects="$fixtures/archive-objects.tsv" '
        BEGIN{OFS="\t";print "object_ref","object_role","object_bytes_ref","object_bytes"}
        FILENAME==objects {if(FNR>1){role[$1]=$2;bytesref[$1]=$3;bytes[$1]=$4};next}
        FNR>1&&$1==archive&&$3!=missing {print $3,$2,bytesref[$3],bytes[$3]}
    ' "$fixtures/archive-objects.tsv" "$fixtures/archive-closure.tsv" >"$stage/archive-store.tsv"
    awk -F '\t' -v missing="$missing" -v current="$current" '
        BEGIN{OFS="\t";print "state_ref","object_ref","object_role","object_bytes_ref","object_bytes"}
        NR>1&&$1==missing {print current,$1,$2,$3,$4}
    ' "$fixtures/archive-objects.tsv" >"$stage/current-store.before.tsv"
    cp "$stage/current-store.before.tsv" "$stage/current-store.after.tsv"
    current_after=$(cmp -s "$stage/current-store.before.tsv" "$stage/current-store.after.tsv" && printf unchanged || printf changed)
    awk -F '\t' -v index_file="$stage/archive-index.tsv" -v current_store="$stage/current-store.after.tsv" \
        -v archive_store="$stage/archive-store.tsv" -v missing="$missing" -v archive="$archive" '
        BEGIN{OFS="\t";print "archive_ref","missing_object_ref","resolution_source_ref","replay_view_bytes","replay_status","current_after"}
        function unwrap(bytes,prefix,v){v=bytes;sub("^" prefix "\\{","",v);sub(/\}$/,"",v);return v}
        FILENAME==index_file {if(FNR>1){role[$2]=$1;required_by[$2]=$3};next}
        FILENAME==archive_store {if(FNR>1){archived[$1]=1;bytes[$1]=$4};next}
        FILENAME==current_store {if(FNR>1&&$2==missing){source=$1;current_bytes=$5};next}
        END {
            if(!archived[missing]&&source!=""){
                head=required_by[missing]; n=split(unwrap(bytes[head],"head"),h,"\\|")
                sem=h[4]; ctx=h[7]
                n=split(unwrap(current_bytes,"relation"),a,",")
                view="context=" ctx ";" a[2] "=" a[3]
                if(index(bytes[sem],"selection-witness(")>0){
                    witness=bytes[sem];sub(/^.*selection-witness\(/,"",witness);sub(/\).*$/,"",witness)
                    split(witness,w,","); pair="semantics-witness=" w[2]
                    if(pair<a[2] "=" a[3]) view="context=" ctx ";" pair ";" a[2] "=" a[3]
                    else view=view ";" pair
                }
                print archive,missing,source,view,"CURRENT_SUBSTITUTED",current_after
            }
        }
    ' current_after="$current_after" "$stage/archive-index.tsv" "$stage/archive-store.tsv" "$stage/current-store.after.tsv" >"$stage/archive-replay.tsv"
    ;;
MX14|MX15|MX16)
    case $mutation in
        MX14) omitted=semantics-pin ;;
        MX15) omitted=receipt-closure ;;
        MX16) omitted=context-audience ;;
    esac
    LICIUM_HEAD_PREDICATE_OMISSION=$omitted "$bin_dir/evaluate-posix.sh" "$stage/posix" >/dev/null
    LICIUM_HEAD_PREDICATE_OMISSION=$omitted "$bin_dir/evaluate-sqlite.sh" "$stage/sqlite" >/dev/null
    ;;
esac

cmp -s "$stage/.manifest-before" "$manifest" || {
    printf 'E169_VERSION_MANIFEST_CHANGED\n' >&2
    exit 1
}
rm "$stage/.manifest-before"
find "$stage" -type f -size +0c | grep -q . || {
    printf 'E169_MUTATION_ARTIFACT_MISSING: %s\n' "$mutation" >&2
    exit 1
}
mv "$stage" "$requested_out"
published=1
trap - EXIT HUP INT TERM
printf 'E169_MUTATION_EVALUATED mutation=%s\n' "$mutation"
