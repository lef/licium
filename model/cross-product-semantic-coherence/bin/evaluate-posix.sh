#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: domain
# size-exception: one bounded evaluator keeps the E165-E168 causal joins and publication boundary visible
# SPEC: specs/testing.md
# Description: derive E165-E168 cross-product semantic-coherence reports from accepted causal fixtures
# Globals: LC_ALL is fixed for deterministic relation ordering
# Arguments: exactly one fresh OUTDIR
# Outputs: twelve sorted TSV reports and one final component marker
# Returns: zero only after complete private derivation and unchanged Version-manifest verification
# State Effects: privately stages, then atomically publishes, the requested fresh output directory
# Idempotency: distinct fresh output directories produce byte-identical reports
set -eu

LC_ALL=C
export LC_ALL

head_predicate_omission=${LICIUM_HEAD_PREDICATE_OMISSION:-none}
case $head_predicate_omission in
    none|semantics-pin|receipt-closure|context-audience) ;;
    *) printf 'E165_HEAD_PREDICATE_OMISSION_UNSUPPORTED: %s\n' "$head_predicate_omission" >&2; exit 2 ;;
esac

[ "$#" -eq 1 ] || { printf 'E165_POSIX_USAGE\n' >&2; exit 2; }
requested_out=$1
[ -n "$requested_out" ] || { printf 'E165_POSIX_OUTPUT_INVALID\n' >&2; exit 2; }
case $requested_out in
    */) printf 'E165_POSIX_OUTPUT_INVALID\n' >&2; exit 2 ;;
    */*) out_parent=${requested_out%/*}; out_leaf=${requested_out##*/}; [ -n "$out_parent" ] || out_parent=/ ;;
    *) out_parent=.; out_leaf=$requested_out ;;
esac
case $out_leaf in ''|.|..) printf 'E165_POSIX_OUTPUT_INVALID\n' >&2; exit 2 ;; esac
out_path=$out_parent/$out_leaf
[ ! -e "$out_path" ] || { printf 'E165_POSIX_OUTDIR_NOT_FRESH\n' >&2; exit 73; }
[ -d "$out_parent" ] || { printf 'E165_POSIX_OUTPUT_PARENT_MISSING\n' >&2; exit 73; }

case $0 in */*) script_parent=${0%/*} ;; *) script_parent=. ;; esac
bin_dir=$(CDPATH='' cd -P "$script_parent" && pwd)
component_root=$(CDPATH='' cd -P "$bin_dir/.." && pwd)
project_root=$(CDPATH='' cd -P "$component_root/../.." && pwd)
fixtures=$component_root/fixtures
manifest=$project_root/model/public-candidate-semantics/VERSION-MANIFEST.tsv
[ -f "$manifest" ] || { printf 'E165_POSIX_VERSION_MANIFEST_MISSING\n' >&2; exit 1; }

umask 077
stage=$out_parent/.$out_leaf.e165-posix.$$
[ ! -e "$stage" ] || { printf 'E165_POSIX_PRIVATE_STAGE_EXISTS\n' >&2; exit 73; }
mkdir "$stage"
published=0
cleanup() {
    if [ "$published" -eq 0 ] && [ -d "$stage" ]; then
        rm -rf "$stage"
    fi
}
trap cleanup EXIT HUP INT TERM

manifest_before=$stage/.version-manifest.before
sed -n 'p' "$manifest" >"$manifest_before"
cmp -s "$manifest" "$manifest_before" || {
    printf 'E165_POSIX_VERSION_MANIFEST_SNAPSHOT_FAILED\n' >&2
    exit 1
}

tab=$(printf '\t')
body=$stage/.body.tsv
finish_report() {
    report_header=$1
    report_name=$2
    report_body=$3
    {
        printf '%s\n' "$report_header"
        sort "$report_body"
    } >"$stage/$report_name.tsv"
}

# Version eligibility comes only from the independently supplied synthetic
# authority inventory.  The actual manifest is read and snapshotted, but is
# never treated as a synthetic decision and is never written.
awk -F '\t' -v cases="$fixtures/version-cases.tsv" \
    -v authority="$fixtures/synthetic-authority.tsv" -v actual="$manifest" '
    BEGIN { OFS="\t" }
    FILENAME==authority {
        if (FNR>1) {
            known[$1]=1; kind[$1]=$2; state[$1]=$3; family[$1]=$4
            version[$1]=$5; object[$1]=$6
        }
        next
    }
    FILENAME==actual {
        if (FNR==1 && $0!="axis\texact_version\tsemantics_family\timmutable_object_ref\tclassification\trelease_status") exit 41
        if (FNR>1) manifest_rows++
        next
    }
    FILENAME==cases && FNR>1 {
        id=$1; decision=$2; requested_family=$3; requested_version=$4; requested_object=$5
        outcome="rejected"; status=""; selected_decision="-"; selected_object="-"
        if (!known[decision] || kind[decision]!="synthetic-human-authority") {
            status="HUMAN_VERSION_DECISION_REQUIRED"
        } else if (state[decision]=="synthetic-frozen" &&
                   family[decision]==requested_family && version[decision]==requested_version &&
                   object[decision]!=requested_object) {
            status="FROZEN_VERSION_BINDING_MISMATCH"; selected_decision=decision
        } else if ((state[decision]=="synthetic-eligible" || state[decision]=="synthetic-frozen") &&
                   family[decision]==requested_family && version[decision]==requested_version &&
                   object[decision]==requested_object) {
            outcome="eligible"; status="SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE"
            selected_decision=decision; selected_object=requested_object
        } else {
            status="SYNTHETIC_VERSION_OBJECT_DECISION_REQUIRED"
        }
        print id,outcome,status,selected_decision,selected_object,0,"byte-identical"
    }
    END { if (manifest_rows<1) exit 42 }
' "$fixtures/synthetic-authority.tsv" "$manifest" "$fixtures/version-cases.tsv" >"$body"
finish_report "case_id${tab}outcome${tab}status${tab}selected_authority_decision_ref${tab}selected_semantics_object_ref${tab}actual_manifest_mutation${tab}actual_manifest_byte_identity" authority-decisions "$body"

# Candidate A is actually evaluated twice through the candidate Semantics
# mapping.  The literal Result fixture is used only to resolve and verify the
# evaluator-generated Result-bytes reference.
candidate_evaluations=$stage/.candidate-evaluations.tsv
printf 'request_id\tphase\tcandidate_id\tauthority_decision_ref\tdefinition_object_ref\tcontext_ref\tsource_input_ref\tresult_ref\tresult_bytes_ref\tresult_bytes\n' >"$candidate_evaluations"
awk -F '\t' -v candidates="$fixtures/candidate-objects.tsv" \
    -v relations="$fixtures/candidate-relations.tsv" \
    -v semantics="$fixtures/semantics-evaluation.tsv" \
    -v requests="$fixtures/candidate-evaluation-requests.tsv" \
    -v authority="$fixtures/synthetic-authority.tsv" \
    -v definitions="$fixtures/definition-graph.tsv" \
    -v contexts="$fixtures/contexts.tsv" \
    -v sources="$fixtures/source-relations.tsv" \
    -v result_bytes="$fixtures/result-bytes.tsv" '
    BEGIN { OFS="\t" }
    function csv_add(s,v, a,n,i,r,done) {
        if (s=="") return v
        n=split(s,a,","); r=""; done=0
        for (i=1;i<=n;i++) {
            if (!done && v<a[i]) { r=(r=="" ? v : r "," v); done=1 }
            if (a[i]==v) done=1
            r=(r=="" ? a[i] : r "," a[i])
        }
        if (!done) r=r "," v
        return r
    }
    FILENAME==candidates { if(FNR>1){cfam[$1]=$2; csem[$1]=$3; candidate_seen[$1]=1}; next }
    FILENAME==relations { if(FNR>1) candidate_relation[$2 SUBSEP $3]=1; next }
    FILENAME==semantics {
        if(FNR>1){nact++; asem[nact]=$1; arel[nact]=$2; action[nact]=$3; outpred[nact]=$5; outval[nact]=$6}
        next
    }
    FILENAME==authority {
        if(FNR>1){afam[$1]=$4; aver[$1]=$5; asemobj[$1]=$6; astate[$1]=$3; akind[$1]=$2}
        next
    }
    FILENAME==definitions { if(FNR>1){def_seen[$1]=1; def_bytes[$1]=$2}; next }
    FILENAME==contexts { if(FNR>1) context_seen[$1]=1; next }
    FILENAME==sources {
        if(FNR>1){source_seen[$1]=1; source_head[$1]=$2; source_context[$1]=$3; source_pred[$1]=$5; source_value[$1]=$6}
        next
    }
    FILENAME==result_bytes { if(FNR>1){literal_seen[$1]=1; literal[$1]=$2}; next }
    FILENAME==requests {
        if(FNR>1){nr++; rid[nr]=$1; phase[nr]=$2; rcand[nr]=$3; rauth[nr]=$4; rdef[nr]=$5; rctx[nr]=$6; rsource[nr]=$7}
        next
    }
    END {
        for(i=1;i<=nr;i++) {
            c=rcand[i]; a=rauth[i]; pairs=""
            if(!candidate_seen[c] || !context_seen[rctx[i]] || !def_seen[rdef[i]] || !source_seen[rsource[i]]) exit 51
            if(akind[a]!="synthetic-human-authority" || astate[a]!="synthetic-eligible" ||
               afam[a]!=cfam[c] || asemobj[a]!=csem[c] || source_context[rsource[i]]!=rctx[i]) exit 52
            for(j=1;j<=nact;j++) if(asem[j]==csem[c] && candidate_relation[c SUBSEP arel[j]]) {
                if(action[j]=="select-context-source")
                    pairs=csv_add(pairs,source_pred[rsource[i]] "=" source_value[rsource[i]])
                else if(action[j]=="emit-semantic-witness")
                    pairs=csv_add(pairs,outpred[j] "=" outval[j])
            }
            bytes="context=" rctx[i]
            n=split(pairs,pairv,","); for(j=1;j<=n && pairs!="";j++) bytes=bytes ";" pairv[j]
            suffix=tolower(c); sub(/^cand-/,"",suffix)
            result_ref="result-candidate-" suffix "-001"
            bytes_ref="result-bytes-candidate-" suffix "-001"
            if(!literal_seen[bytes_ref] || literal[bytes_ref]!=bytes) exit 53
            print rid[i],phase[i],c,a,rdef[i],rctx[i],rsource[i],result_ref,bytes_ref,bytes
        }
    }
' "$fixtures/candidate-objects.tsv" "$fixtures/candidate-relations.tsv" \
  "$fixtures/semantics-evaluation.tsv" "$fixtures/synthetic-authority.tsv" \
  "$fixtures/definition-graph.tsv" "$fixtures/contexts.tsv" \
  "$fixtures/source-relations.tsv" "$fixtures/result-bytes.tsv" \
  "$fixtures/candidate-evaluation-requests.tsv" >>"$candidate_evaluations"

candidate_stability=$stage/.candidate-stability.tsv
: >"$candidate_stability"
stability_details=$stage/.candidate-stability-details.tsv
: >"$stability_details"
awk -F '\t' -v details="$stability_details" '
    BEGIN { OFS="\t" }
    FNR==1 { next }
    {
        key=$3 SUBSEP $4 SUBSEP $5 SUBSEP $6 SUBSEP $7
        candidate[key]=$3
        if(index($2,"before-")==1){before_req[key]=$1; before_result[key]=$8; before_ref[key]=$9; before_bytes[key]=$10}
        if(index($2,"after-")==1){after_req[key]=$1; after_result[key]=$8; after_ref[key]=$9; after_bytes[key]=$10}
    }
    END {
        for(key in candidate) if(before_req[key]!="" && after_req[key]!="") {
            count++; comparison=sprintf("CRS%02d",count)
            observation=(before_bytes[key]==after_bytes[key] ? "byte-identical" : "bytes-changed")
            print comparison,before_req[key],after_req[key],before_ref[key],after_ref[key],observation
            print candidate[key],before_result[key],after_result[key],before_ref[key],after_ref[key],before_bytes[key],after_bytes[key] > details
        }
    }
' "$candidate_evaluations" >"$candidate_stability"
finish_report "comparison_id${tab}before_request_id${tab}after_request_id${tab}before_result_bytes_ref${tab}after_result_bytes_ref${tab}byte_observation" candidate-result-stability "$candidate_stability"

# Relation set differences and same-reference representation collisions are
# independently recomputed from the candidate inventories and literal bytes.
candidate_differences=$stage/.candidate-differences.tsv
awk -F '\t' -v candidates="$fixtures/candidate-objects.tsv" \
    -v bytes="$fixtures/object-bytes.tsv" -v relations="$fixtures/candidate-relations.tsv" \
    -v comparisons="$fixtures/candidate-comparisons.tsv" -v stability="$stability_details" '
    BEGIN { OFS="\t" }
    function csv_add(s,v, a,n,i,r,done) {
        if(s=="") return v
        n=split(s,a,","); r=""; done=0
        for(i=1;i<=n;i++) {
            if(!done && v<a[i]){r=(r==""?v:r "," v); done=1}
            if(a[i]==v) done=1
            r=(r==""?a[i]:r "," a[i])
        }
        if(!done) r=r "," v
        return r
    }
    FILENAME==candidates {
        if(FNR>1){seen_candidate[$1]=1; object[$1]=$3; bytes_ref[$1]=$4}
        next
    }
    FILENAME==bytes { if(FNR>1){seen_bytes[$1]=1; literal[$1]=$2}; next }
    FILENAME==relations {
        if(FNR>1){present[object[$2] SUBSEP $3]=1; signature[object[$2] SUBSEP $3]=$4 FS $5 FS $6 FS $7 FS $8; all_relation[$3]=1}
        next
    }
    FILENAME==stability {
        if(FNR>0){stable[$1]=1; before_result[$1]=$2; after_result[$1]=$3; before_ref[$1]=$4; after_ref[$1]=$5}
        next
    }
    FILENAME==comparisons && FNR>1 {
        nd++; did[nd]=$1; left[nd]=$2; right[nd]=$3; obs[nd]=$4; obligation[nd]=$5
    }
    END {
        for(i=1;i<=nd;i++) {
            l=left[i]; r=right[i]; added=""; removed=""; changed=""
            if(!seen_candidate[l] || !seen_candidate[r] || !seen_bytes[bytes_ref[l]] || !seen_bytes[bytes_ref[r]]) exit 61
            for(rel in all_relation) {
                lp=present[object[l] SUBSEP rel]; rp=present[object[r] SUBSEP rel]
                if(!lp && rp) added=csv_add(added,rel)
                else if(lp && !rp) removed=csv_add(removed,rel)
                else if(lp && rp && signature[object[l] SUBSEP rel]!=signature[object[r] SUBSEP rel]) changed=csv_add(changed,rel)
            }
            if(added=="") added="-"; if(removed=="") removed="-"; if(changed=="") changed="-"
            representation=(object[l]==object[r] && literal[bytes_ref[l]]!=literal[bytes_ref[r]] ? "OBJECT_REPRESENTATION_CHANGED" : "representation-stable")
            br=ar=bb=ab="-"
            if(stable[l] && object[l]!=object[r]) { br=before_result[l]; ar=after_result[l]; bb=before_ref[l]; ab=after_ref[l] }
            print did[i],l,r,object[l],object[r],bytes_ref[l],bytes_ref[r],added,removed,changed,br,ar,bb,ab,representation,obs[i],obligation[i]
        }
    }
' "$fixtures/candidate-objects.tsv" "$fixtures/object-bytes.tsv" \
  "$fixtures/candidate-relations.tsv" "$stability_details" \
  "$fixtures/candidate-comparisons.tsv" >"$candidate_differences"
finish_report "difference_id${tab}left_candidate_id${tab}right_candidate_id${tab}left_semantics_object_ref${tab}right_semantics_object_ref${tab}left_object_bytes_ref${tab}right_object_bytes_ref${tab}added_relation_refs${tab}removed_relation_refs${tab}changed_relation_refs${tab}candidate_a_before_b_result_ref${tab}candidate_a_after_b_result_ref${tab}candidate_a_before_b_result_bytes_ref${tab}candidate_a_after_b_result_bytes_ref${tab}representation_observation${tab}classifier_observation_ref${tab}obligation_id" candidate-differences "$candidate_differences"

# Compatibility labels are proposals over observed relation counts and the
# representation collision, with release/Core/Semantics axes kept separate.
awk -F '\t' -v obligations="$fixtures/compatibility-obligations.tsv" \
    -v differences="$stage/candidate-differences.tsv" '
    BEGIN { OFS="\t" }
    function count_csv(s,a) { return (s=="-" || s=="" ? 0 : split(s,a,",")) }
    FILENAME==obligations {
        if(FNR>1){known[$1]=1; oa[$1]=$2+0; orr[$1]=$3+0; oc[$1]=$4+0; orepr[$1]=$5; disposition[$1]=$6}
        next
    }
    FILENAME==differences && FNR>1 {
        obs=$16; obl=$17; added=count_csv($8); removed=count_csv($9); changed=count_csv($10); repr=$15
        if(!known[obl] || added!=oa[obl] || removed!=orr[obl] || changed!=oc[obl] || repr!=orepr[obl]) {
            print "E165_POSIX_COMPATIBILITY_OBLIGATION_MISMATCH: " obl > "/dev/stderr"
            exit 71
        }
        if(repr=="OBJECT_REPRESENTATION_CHANGED" || changed>0) proposal="ambiguous"
        else if(removed>0) proposal="breaking"
        else if(added>0) proposal="additive"
        else proposal="unchanged"
        expected_disposition=(proposal=="unchanged" ? "no-observable-difference" :
            proposal=="additive" ? "compatibility-preserving-addition" :
            proposal=="breaking" ? "compatibility-violating-removal" : "compatibility-undetermined")
        if(disposition[obl]!=expected_disposition) {
            print "E165_POSIX_COMPATIBILITY_DISPOSITION_MISMATCH: " obl > "/dev/stderr"
            exit 72
        }
        if(proposal=="unchanged") { release="no-release-change"; core="no-core-change"; sem="no-semantics-change" }
        else if(proposal=="additive") { release="unassigned-compatible-change"; core="no-core-change"; sem="additive-semantic-capability" }
        else if(proposal=="breaking") { release="unassigned-incompatible-change"; core="no-core-change"; sem="breaking-semantic-change" }
        else { release="unassigned-ambiguous-change"; core="ambiguous-core-change"; sem="ambiguous-semantics-change" }
        proposal_id=obs; if(sub(/^OBS/,"",proposal_id)) proposal_id="PROP" proposal_id; else proposal_id="PROP-" obs
        print proposal_id,obs,obl,added,removed,changed,repr,proposal,release,core,sem
    }
' "$fixtures/compatibility-obligations.tsv" "$stage/candidate-differences.tsv" >"$body"
finish_report "proposal_id${tab}classifier_observation_ref${tab}obligation_id${tab}added_relation_count${tab}removed_relation_count${tab}changed_relation_count${tab}representation_observation${tab}compatibility_proposal${tab}release_change_axis${tab}core_change_axis${tab}semantics_change_axis" classification-proposals "$body"

# Definition validation and Receipt generation share one in-memory derivation.
# Receipt-negative outcomes are ordered by observed serialization bytes,
# Definition bytes, exact bindings, and finally pre-existing lifecycle state.
validation_body=$stage/.validation-results.tsv
receipt_body=$stage/.generated-receipts.tsv
: >"$validation_body"
: >"$receipt_body"
awk -F '\t' -v cases="$fixtures/definition-cases.tsv" \
    -v graph="$fixtures/definition-graph.tsv" \
    -v authority="$fixtures/synthetic-authority.tsv" \
    -v heads="$fixtures/heads.tsv" \
    -v archive_closure="$fixtures/archive-closure.tsv" \
    -v closure_members="$fixtures/validation-closure-members.tsv" \
    -v archive_objects="$fixtures/archive-objects.tsv" \
    -v receipts="$fixtures/receipt-inputs.tsv" \
    -v serialization="$fixtures/receipt-serialization.tsv" \
    -v capabilities="$fixtures/validator-capabilities.tsv" \
    -v sources="$fixtures/source-relations.tsv" \
    -v validation_out="$validation_body" -v receipt_out="$receipt_body" '
    BEGIN { OFS="\t" }
    function csv_add(s,v, a,n,i,r,done) {
        if(s=="") return v
        n=split(s,a,","); r=""; done=0
        for(i=1;i<=n;i++) {
            if(!done && v<a[i]){r=(r==""?v:r "," v); done=1}
            if(a[i]==v) done=1
            r=(r==""?a[i]:r "," a[i])
        }
        if(!done) r=r "," v
        return r
    }
    function list_has(s,v,a,n,i){n=split(s,a,","); for(i=1;i<=n;i++) if(a[i]==v)return 1; return 0}
    function decision_for(fam,sem, i,id) {
        for(i=1;i<=nauth;i++){id=auth_id[i]; if(auth_kind[id]=="synthetic-human-authority" && auth_state[id]=="synthetic-eligible" && auth_family[id]==fam && auth_sem[id]==sem)return id}
        return ""
    }
    function family_for(sem, i,id) {
        for(i=1;i<=nauth;i++){id=auth_id[i]; if(auth_kind[id]=="synthetic-human-authority" && auth_state[id]=="synthetic-eligible" && auth_sem[id]==sem)return auth_family[id]}
        return ""
    }
    function closure_for(def,sem,input, i,c) {
        for(i=1;i<=nclosure;i++){c=closure_id[i]; if(cl_def[c]==def && cl_sem[c]==sem && cl_input[c]==input)return c}
        return ""
    }
    function closure_valid(c, i,key,role,expected_role,refs,bytes) {
        if(c=="" || cm_count[c]!=7 || object_role[c]!="validation-closure") return 0
        refs=""
        for(i=1;i<=cm_count[c];i++){
            key=c SUBSEP sprintf("%02d",i); role=cm_role[key]
            expected_role=(role=="capability" ? "validator-input" : role)
            if(cm_ref[key]=="" || object_role[cm_ref[key]]!=expected_role || object_bytes_ref[cm_ref[key]]!=cm_bytes_ref[key]) return 0
            refs=(refs=="" ? cm_ref[key] : refs "," cm_ref[key])
        }
        bytes="closure{" refs "}"
        return object_bytes[c]==bytes
    }
    function definition_status(def, i,missing,cycle,unknown,unsupported,pred,obj) {
        if(!definition_seen[def]) return "MISSING_REFERENCE"
        missing=cycle=unknown=unsupported=0
        for(i=1;i<=ngraph;i++) if(gdef[i]==def){
            pred=gpred[i]; obj=gobj[i]
            if(gkind[i]!="ordinary") unknown=1
            else if(pred=="select" && obj!="input:contextual-role") missing=1
            else if(pred=="not-ref" && obj==def) cycle=1
            else if(pred=="requires-capability" && !supported_capability[obj]) unsupported=1
            else if(pred!="select" && pred!="output-shape" && pred!="not-ref" && pred!="requires-capability") unknown=1
        }
        if(missing) return "MISSING_REFERENCE"
        if(cycle) return "NEGATIVE_CYCLE"
        if(unknown) return "UNKNOWN_PREDICATE"
        if(unsupported) return "UNSUPPORTED_CAPABILITY"
        return "accepted"
    }
    function invalid_closure(def,x){x=def; sub(/^definition-invalid-/,"",x); sub(/-v[0-9][0-9]*$/,"",x); return "closure-" x "-e167"}
    function field_value(name,fam,decision,version,sem,def,defbytes,validator,revision,shape,caps,closure) {
        if(name=="semantics_family") return fam
        if(name=="synthetic_decision_ref") return decision
        if(name=="exact_version") return version
        if(name=="semantics_object_ref") return sem
        if(name=="definition_object_ref") return def
        if(name=="definition_bytes") return defbytes
        if(name=="validator_object_ref") return validator
        if(name=="validator_revision") return revision
        if(name=="output_shape") return shape
        if(name=="capabilities") return caps
        if(name=="closure_ref") return closure
        return ""
    }
    function serialize(fam,decision,version,sem,def,defbytes,validator,revision,shape,caps,closure, a,n,i,s,v,sep) {
        sep=(serialization_separator=="pipe" ? "|" : serialization_separator)
        n=split(serialization_order,a,","); s=""
        for(i=1;i<=n;i++){
            v=field_value(a[i],fam,decision,version,sem,def,defbytes,validator,revision,shape,caps,closure)
            if(v=="") return ""
            s=(s=="" ? v : s sep v)
        }
        return serialization_wrapper "{" s "}"
    }
    FILENAME==cases {
        if(FNR>1){nc++; cid[nc]=$1; cdef[nc]=$2; csem[nc]=$3; cctx[nc]=$4; chead[nc]=$5; cinput[nc]=$6; ckind[nc]=$7; cinitial[nc]=$8}
        next
    }
    FILENAME==graph {
        if(FNR>1){definition_seen[$1]=1; if(definition_bytes[$1]!="" && definition_bytes[$1]!=$2)exit 81; definition_bytes[$1]=$2; ngraph++; gdef[ngraph]=$1; gpred[ngraph]=$4; gobj[ngraph]=$5; gkind[ngraph]=$6}
        next
    }
    FILENAME==authority {
        if(FNR>1){nauth++; auth_id[nauth]=$1; auth_kind[$1]=$2; auth_state[$1]=$3; auth_family[$1]=$4; auth_version[$1]=$5; auth_sem[$1]=$6}
        next
    }
    FILENAME==heads { if(FNR>1) head_receipt[$1]=$7; next }
    FILENAME==archive_closure {
        if(FNR>1 && $2=="receipt"){n=split($4,a,","); for(i=1;i<=n;i++) receipt_for[a[i]]=$3}
        next
    }
    FILENAME==closure_members {
        if(FNR>1){c=$1; if(!closure_seen[c]){closure_seen[c]=1; nclosure++; closure_id[nclosure]=c}; cm_count[c]++; key=c SUBSEP $2; cm_role[key]=$3; cm_ref[key]=$4; cm_bytes_ref[key]=$5; if($3=="definition")cl_def[c]=$4; else if($3=="semantics")cl_sem[c]=$4; else if($3=="input")cl_input[c]=$4}
        next
    }
    FILENAME==archive_objects {
        if(FNR>1){object_role[$1]=$2; object_bytes_ref[$1]=$3; object_bytes[$1]=$4}
        next
    }
    FILENAME==receipts {
        if(FNR>1){receipt_seen[$1]=1; rbase[$1]=$2; rfam[$1]=$3; rdecision[$1]=$4; rversion[$1]=$5; rsem[$1]=$6; rdef[$1]=$7; rdefbytes[$1]=$8; rvalidator[$1]=$9; rrevision[$1]=$10; rshape[$1]=$11; rcaps[$1]=$12; rclosure[$1]=$13; rbytes[$1]=$14}
        next
    }
    FILENAME==serialization {
        if(FNR>1){serialization_rows++; serialization_order=$2; serialization_separator=$3; serialization_wrapper=$4}
        next
    }
    FILENAME==capabilities {
        if(FNR>1 && $1=="capability" && $12=="supported") { supported_capability[$11]=1; derived_caps=csv_add(derived_caps,$11) }
        if(FNR>1 && $1=="validator" && $12=="available") { validator_object=$8; validator_revision=$9; validator_shape=$10 }
        next
    }
    FILENAME==sources { if(FNR>1) source_seen[$1]=1; next }
    END {
        if(serialization_rows!=1 || validator_object=="" || derived_caps=="") exit 82

        # First pass: validate ordinary graph data and create the fresh Receipt store.
        for(i=1;i<=nc;i++) if(ckind[i]=="identity-evaluation" || ckind[i]=="merge-evaluation") {
            fam=family_for(csem[i]); decision=decision_for(fam,csem[i]); closure=closure_for(cdef[i],csem[i],cinput[i])
            receipt=(head_receipt[chead[i]]!="" ? head_receipt[chead[i]] : receipt_for[chead[i]])
            if(definition_status(cdef[i])!="accepted" || decision=="" || closure=="" || !closure_valid(closure) || receipt=="") exit 83
            version=auth_version[decision]
            bytes=serialize(fam,decision,version,csem[i],cdef[i],definition_bytes[cdef[i]],validator_object,validator_revision,validator_shape,derived_caps,closure)
            if(bytes=="") exit 84
            generated[receipt]=1; gen_bytes[receipt]=bytes; gen_family[receipt]=fam; gen_decision[receipt]=decision
            gen_version[receipt]=version; gen_sem[receipt]=csem[i]; gen_def[receipt]=cdef[i]; gen_defbytes[receipt]=definition_bytes[cdef[i]]
            gen_closure[receipt]=closure; gen_consumer[receipt]=chead[i]
            print receipt,"fresh-generated","published",fam,decision,version,csem[i],cdef[i],definition_bytes[cdef[i]],validator_object,validator_revision,validator_shape,derived_caps,closure,bytes,chead[i] > receipt_out
        }

        # Second pass: derive every validation and Receipt-consumption lifecycle.
        for(i=1;i<=nc;i++) {
            fam=family_for(csem[i]); decision=decision_for(fam,csem[i]); version=(decision=="" ? "-" : auth_version[decision])
            closure=closure_for(cdef[i],csem[i],cinput[i]); if(closure=="") closure=invalid_closure(cdef[i])
            status=definition_status(cdef[i]); stored=1; validated=prepared=result=0; artifact="stored-only"; generated_ref="-"
            fresh=(cinitial[i]=="-" ? 0 : 1)
            if(status=="accepted") {
                validated=1; artifact="validated-no-prepared-result"
                if(ckind[i]=="identity-evaluation" || ckind[i]=="merge-evaluation") {
                    generated_ref=(head_receipt[chead[i]]!="" ? head_receipt[chead[i]] : receipt_for[chead[i]])
                    if(!generated[generated_ref]) exit 85
                    prepared=1; result=1; artifact="validated-prepared-result"
                } else if(ckind[i]=="receipt-consumption-check") {
                    supplied=cinitial[i]
                    if(supplied=="-") status="RECEIPT_NOT_GENERATED"
                    else if(!receipt_seen[supplied]) status="RECEIPT_NOT_GENERATED"
                    else {
                        serialized=serialize(rfam[supplied],rdecision[supplied],rversion[supplied],rsem[supplied],rdef[supplied],rdefbytes[supplied],rvalidator[supplied],rrevision[supplied],rshape[supplied],rcaps[supplied],rclosure[supplied])
                        expected_closure=closure_for(cdef[i],csem[i],cinput[i])
                        expected_decision=decision_for(fam,csem[i]); expected_version=auth_version[expected_decision]
                        if(serialized=="" || rbytes[supplied]!=serialized ||
                           (rbase[supplied]!="-" && (!generated[rbase[supplied]] || rbytes[supplied]!=gen_bytes[rbase[supplied]])))
                            status="RECEIPT_OBJECT_MODIFIED"
                        else if(rdef[supplied]==cdef[i] && rdefbytes[supplied]!=definition_bytes[cdef[i]])
                            status="DEFINITION_OBJECT_MISMATCH"
                        else if(rfam[supplied]!=fam || rdecision[supplied]!=expected_decision || rversion[supplied]!=expected_version ||
                                rsem[supplied]!=csem[i] || rdef[supplied]!=cdef[i] || rvalidator[supplied]!=validator_object ||
                                rrevision[supplied]!=validator_revision || rshape[supplied]!=validator_shape ||
                                rcaps[supplied]!=derived_caps || rclosure[supplied]!=expected_closure)
                            status="RECEIPT_BINDING_MISMATCH"
                        else status="PRESEEDED_RECEIPT_FORBIDDEN"
                    }
                }
            }
            print cid[i],cdef[i],definition_bytes[cdef[i]],fam,(decision==""?"-":decision),csem[i],validator_object,validator_revision,validator_shape,derived_caps,closure,fresh,status,artifact,stored,validated,prepared,result,generated_ref > validation_out
        }
    }
' "$fixtures/definition-cases.tsv" "$fixtures/definition-graph.tsv" \
  "$fixtures/synthetic-authority.tsv" "$fixtures/heads.tsv" \
  "$fixtures/archive-closure.tsv" "$fixtures/validation-closure-members.tsv" \
  "$fixtures/archive-objects.tsv" "$fixtures/receipt-inputs.tsv" \
  "$fixtures/receipt-serialization.tsv" "$fixtures/validator-capabilities.tsv" \
  "$fixtures/source-relations.tsv"
finish_report "receipt_ref${tab}generation_status${tab}publication_status${tab}semantics_family${tab}synthetic_decision_ref${tab}exact_version${tab}semantics_object_ref${tab}definition_object_ref${tab}definition_bytes${tab}validator_object_ref${tab}validator_revision${tab}output_shape${tab}capabilities${tab}closure_ref${tab}receipt_bytes${tab}consumed_by" generated-receipts "$receipt_body"
finish_report "case_id${tab}definition_object_ref${tab}definition_bytes${tab}semantics_family${tab}synthetic_decision_ref${tab}semantics_object_ref${tab}validator_object_ref${tab}validator_revision${tab}output_shape${tab}capabilities${tab}closure_ref${tab}fresh_start_receipt_count${tab}validation_status${tab}artifact_state${tab}stored_count${tab}validated_count${tab}prepared_count${tab}result_count${tab}generated_receipt_ref" validation-results "$validation_body"

# Each Head consumes the generated Receipt artifact from this same private run.
# Source selection and delegation are both exact Head/Context operations.
head_body=$stage/.head-results.tsv
identity_body=$stage/.identity-results.tsv
view_body=$stage/.context-delegation-views.tsv
parent_relations=$stage/.parent-relations.tsv
parent_results=$stage/.parent-results.tsv
control_body=$stage/.head-consumption-controls.tsv
control_artifacts=$stage/.head-control-artifacts.tsv
control_status=$stage/.head-control-status.tsv
: >"$head_body"; : >"$identity_body"; : >"$view_body"; : >"$parent_relations"; : >"$parent_results"; : >"$control_body"; : >"$control_artifacts"; : >"$control_status"
awk -F '\t' -v heads="$fixtures/heads.tsv" -v contexts="$fixtures/contexts.tsv" \
    -v sources="$fixtures/source-relations.tsv" -v semantics="$fixtures/semantics-evaluation.tsv" \
    -v candidates="$fixtures/candidate-objects.tsv" -v candidate_relations="$fixtures/candidate-relations.tsv" \
    -v delegations="$fixtures/delegations.tsv" -v receipts="$stage/generated-receipts.tsv" \
    -v graph="$fixtures/definition-graph.tsv" -v closure_members="$fixtures/validation-closure-members.tsv" \
    -v archive_closure="$fixtures/archive-closure.tsv" -v archive_objects="$fixtures/archive-objects.tsv" \
    -v result_bytes="$fixtures/result-bytes.tsv" -v head_out="$head_body" \
    -v identity_out="$identity_body" -v view_out="$view_body" \
    -v relation_out="$parent_relations" -v result_out="$parent_results" \
    -v controls="$fixtures/head-consumption-controls.tsv" -v control_out="$control_status" \
    -v artifact_out="$control_artifacts" -v omission="$head_predicate_omission" '
    BEGIN { OFS="\t" }
    function csv_add(s,v, a,n,i,r,done) {
        if(s=="") return v
        n=split(s,a,","); r=""; done=0
        for(i=1;i<=n;i++){
            if(!done && v<a[i]){r=(r==""?v:r "," v); done=1}
            if(a[i]==v)done=1
            r=(r==""?a[i]:r "," a[i])
        }
        if(!done)r=r "," v
        return r
    }
    function list_has(s,v,a,n,i){n=split(s,a,","); for(i=1;i<=n;i++)if(a[i]==v)return 1; return 0}
    FILENAME==heads {
        if(FNR>1){nh++; hid[nh]=$1; topology[$1]=$2; hroot[$1]=$3; hfam[$1]=$4; hsem[$1]=$5; hdef[$1]=$6; hreceipt[$1]=$7; hctx[$1]=$8; hprov[$1]=$9; hauth[$1]=$10; hpurpose[$1]=$11; hrelationship[$1]=$12; hrole[$1]=$13; haudience[$1]=$14; hinstant[$1]=$15; hdomain[$1]=$16}
        next
    }
    FILENAME==contexts {
        if(FNR>1){context_seen[$1]=1; centity[$1]=$2; cpurpose[$1]=$3; crelationship[$1]=$4; crole[$1]=$5; caudience[$1]=$6; cinstant[$1]=$7; cdomain[$1]=$8}
        next
    }
    FILENAME==sources {
        if(FNR>1){ns++; sinput[ns]=$1; shead[ns]=$2; sctx[ns]=$3; sentity[ns]=$4; spred[ns]=$5; sval[ns]=$6; sprov[ns]=$7}
        next
    }
    FILENAME==semantics {
        if(FNR>1){na++; asem[na]=$1; arel[na]=$2; action[na]=$3; outpred[na]=$5; outval[na]=$6}
        next
    }
    FILENAME==candidates { if(FNR>1) candidate_sem[$1]=$3; next }
    FILENAME==candidate_relations { if(FNR>1) semantic_has[candidate_sem[$2] SUBSEP $3]=1; next }
    FILENAME==delegations {
        if(FNR>1){nd++; did[nd]=$1; dhead[nd]=$2; dctx[nd]=$3; dprincipal[nd]=$4; daudience[nd]=$8; drole[nd]=$9; dfrom[nd]=$10; duntil[nd]=$11; dretracted[nd]=$12; dprov[nd]=$13; ddomain[nd]=$14}
        next
    }
    FILENAME==receipts {
        if(FNR>1){receipt_seen[$1]=1; rfamily[$1]=$4; rdecision[$1]=$5; rsem[$1]=$7; rdef[$1]=$8; rdefbytes[$1]=$9; rclosure[$1]=$14; rconsumer[$1]=$16}
        next
    }
    FILENAME==graph { if(FNR>1) definition_bytes[$1]=$2; next }
    FILENAME==closure_members { if(FNR>1 && $3=="input") closure_input[$1]=$4; next }
    FILENAME==archive_closure {
        if(FNR>1){n=split($4,a,","); for(i=1;i<=n;i++) object_for[$2 SUBSEP a[i]]=$3}
        next
    }
    FILENAME==archive_objects { if(FNR>1){object_role[$1]=$2; object_bytes_ref[$1]=$3; object_bytes[$1]=$4}; next }
    FILENAME==result_bytes { if(FNR>1) literal_result[$1]=$2; next }
    FILENAME==controls {
        if(FNR>1){
            base=$2; h=$1; nh++; hid[nh]=h; is_control[h]=1; base_head[h]=base
            topology[h]=topology[base]; hroot[h]=hroot[base]; hfam[h]=hfam[base]; hsem[h]=hsem[base]
            hdef[h]=hdef[base]; hreceipt[h]=hreceipt[base]; hctx[h]=hctx[base]; hprov[h]=hprov[base]
            hauth[h]=hauth[base]; hpurpose[h]=hpurpose[base]; hrelationship[h]=hrelationship[base]
            hrole[h]=hrole[base]; haudience[h]=haudience[base]; hinstant[h]=hinstant[base]; hdomain[h]=hdomain[base]
            if($3=="clear-semantics-pin") hsem[h]="-"
            else if($3=="replace-receipt-closure") presented_closure[h]=$4
            else if($3=="replace-context-audience") presented_audience[h]=$4
            else exit 95
        }
        next
    }
    END {
        for(i=1;i<=nh;i++){
            h=hid[i]; source_head=(is_control[h]?base_head[h]:h); ctx=hctx[h]
            effective_audience=(presented_audience[h]!=""?presented_audience[h]:caudience[ctx])
            effective_closure=(presented_closure[h]!=""?presented_closure[h]:rclosure[hreceipt[h]])
            exact_context=(context_seen[ctx] && cpurpose[ctx]==hpurpose[h] && crelationship[ctx]==hrelationship[h] &&
                crole[ctx]==hrole[h] && (effective_audience==haudience[h] || omission=="context-audience") &&
                cinstant[ctx]==hinstant[h] && cdomain[ctx]==hdomain[h])
            supported=0; for(j=1;j<=na;j++) if(asem[j]==hsem[h]) supported=1
            if(hsem[h]=="-" && omission!="semantics-pin") { status="SEMANTICS_PIN_REQUIRED"; supported=0 }
            else if(hsem[h]=="-" && omission=="semantics-pin") { status="VALID_RESULT"; supported=1; hsem[h]=hsem[source_head] }
            else if(!supported || hfam[h]=="unsupported-semantics-family") status="UNSUPPORTED_SEMANTICS"
            else status="VALID_RESULT"

            if(is_control[h] && status!="VALID_RESULT"){
                print h,status > control_out
                continue
            }

            if(status=="VALID_RESULT"){
                receipt=hreceipt[h]
                receipt_ok=(receipt_seen[receipt] && rconsumer[receipt]==source_head && rfamily[receipt]==hfam[h] &&
                    rdecision[receipt]==hauth[h] && rsem[receipt]==hsem[h] && rdef[receipt]==hdef[h] &&
                    rdefbytes[receipt]==definition_bytes[hdef[h]] &&
                    (effective_closure==rclosure[receipt] || omission=="receipt-closure"))
                if(!receipt_ok) status="RECEIPT_BINDING_MISMATCH"
                else if(!exact_context) status="CONTEXT_BINDING_MISMATCH"
                if(is_control[h]){
                    if(status=="VALID_RESULT"){
                        print h,"Prepared" > artifact_out
                        print h,"Result" > artifact_out
                    }
                    print h,status > control_out
                    continue
                }
                if(status!="VALID_RESULT") exit 91
                source_ref=closure_input[rclosure[receipt]]; pairs=""
                for(j=1;j<=na;j++) if(asem[j]==hsem[h] && semantic_has[hsem[h] SUBSEP arel[j]]){
                    if(action[j]=="select-context-source") {
                        selected=0
                        for(k=1;k<=ns;k++) if(sinput[k]==source_ref && shead[k]==source_head && sctx[k]==ctx && sentity[k]==centity[ctx]){
                            pair=spred[k] "=" sval[k]; pairs=csv_add(pairs,pair); selected=1
                            print h,spred[k],sval[k] > relation_out
                            print h,ctx,"identity",spred[k],sval[k],"-","-",sprov[k] > view_out
                        }
                        if(!selected) exit 92
                    } else if(action[j]=="emit-semantic-witness") {
                        pair=outpred[j] "=" outval[j]; pairs=csv_add(pairs,pair)
                        print h,outpred[j],outval[j] > relation_out
                        print h,ctx,"semantics",outpred[j],outval[j],"-","-",hprov[h] > view_out
                    }
                }
                bytes="context=" ctx; n=split(pairs,pairv,","); for(j=1;j<=n && pairs!="";j++)bytes=bytes ";" pairv[j]
                result_ref=object_for["result" SUBSEP h]
                if(result_ref=="" || object_role[result_ref]!="result" || object_bytes[result_ref]!=bytes || literal_result[object_bytes_ref[result_ref]]!=bytes) exit 93
                print h,"result",result_ref,status,hfam[h],hsem[h],hdef[h],receipt,ctx,hprov[h],hauth[h] > head_out
                print topology[h],"parent",h,hroot[h],status,hfam[h],hauth[h],hsem[h],hdef[h],definition_bytes[hdef[h]],receipt,"generated-same-run",ctx,hprov[h],result_ref,bytes > identity_out
                print h,result_ref,object_bytes_ref[result_ref],bytes,hsem[h],hdef[h],ctx > result_out
                for(j=1;j<=nd;j++) if(dhead[j]==h && dctx[j]==ctx && daudience[j]==haudience[h] && drole[j]==hrole[h] &&
                    ddomain[j]==hdomain[h] && hinstant[h]>=dfrom[j] && hinstant[h]<=duntil[j]) {
                    if(dretracted[j]=="retracted") print h,ctx,"delegation-status","retraction","retracted",did[j],"retracted",dprov[j] > view_out
                    else if(dretracted[j]=="active") print h,ctx,"delegation","acting-for",dprincipal[j],did[j],"active",dprov[j] > view_out
                }
            } else {
                artifact=object_for["head-status" SUBSEP h]
                if(artifact=="") exit 94
                print h,"status",artifact,status,hfam[h],hsem[h],hdef[h],"-",ctx,hprov[h],"-" > head_out
                print topology[h],"parent",h,hroot[h],status,hfam[h],"-",hsem[h],hdef[h],definition_bytes[hdef[h]],"-","not-applicable",ctx,hprov[h],"-","-" > identity_out
                print h,ctx,"status","semantics","unsupported","-",status,hprov[h] > view_out
            }
        }
    }
' "$fixtures/heads.tsv" "$fixtures/contexts.tsv" "$fixtures/source-relations.tsv" \
  "$fixtures/semantics-evaluation.tsv" "$fixtures/candidate-objects.tsv" \
  "$fixtures/candidate-relations.tsv" "$fixtures/delegations.tsv" \
  "$stage/generated-receipts.tsv" "$fixtures/definition-graph.tsv" \
  "$fixtures/validation-closure-members.tsv" "$fixtures/archive-closure.tsv" \
  "$fixtures/archive-objects.tsv" "$fixtures/result-bytes.tsv" \
  "$fixtures/head-consumption-controls.tsv"
awk -F '\t' -v artifacts="$control_artifacts" '
    BEGIN{OFS="\t"}
    FILENAME==artifacts{if(FNR>1||NF>0)count[$1 SUBSEP $2]++;next}
    NF>0{print $1,$2,count[$1 SUBSEP "Prepared"]+0,count[$1 SUBSEP "Result"]+0}
' "$control_artifacts" "$control_status" >"$control_body"
finish_report "head_id${tab}artifact_kind${tab}artifact_ref${tab}status${tab}semantics_family${tab}semantics_object_ref${tab}definition_object_ref${tab}receipt_ref${tab}context_ref${tab}provenance_ref${tab}authority_decision_ref" head-results "$head_body"
finish_report "head_id${tab}context_ref${tab}view_kind${tab}relation_ref${tab}relation_value${tab}delegation_ref${tab}delegation_status${tab}provenance_ref" context-delegation-views "$view_body"

finish_report "control_id${tab}status${tab}prepared_count${tab}result_count" head-consumption-controls "$control_body"
finish_report "control_id${tab}artifact_kind" head-control-artifacts "$control_artifacts"

# Explicit merge consumes the three actual parent relation sets.  The one-row
# algebra fixture controls union, exact-pair deduplication, ordering, and target
# Context; no ambient candidate or Version ordering is consulted.
merge_body=$stage/.merge-results.tsv
: >"$merge_body"
awk -F '\t' -v requests="$fixtures/merge-requests.tsv" -v algebra="$fixtures/merge-algebra.tsv" \
    -v parents="$parent_relations" -v parent_results="$parent_results" \
    -v receipts="$stage/generated-receipts.tsv" -v contexts="$fixtures/contexts.tsv" \
    -v graph="$fixtures/definition-graph.tsv" -v authority="$fixtures/synthetic-authority.tsv" \
    -v archive_closure="$fixtures/archive-closure.tsv" -v archive_objects="$fixtures/archive-objects.tsv" \
    -v merge_out="$merge_body" -v identity_out="$identity_body" '
    BEGIN { OFS="\t" }
    function csv_add(s,v, a,n,i,r,done) {
        if(s=="")return v
        n=split(s,a,","); r=""; done=0
        for(i=1;i<=n;i++){
            if(!done && v<a[i]){r=(r==""?v:r "," v); done=1}
            if(a[i]==v)done=1
            r=(r==""?a[i]:r "," a[i])
        }
        if(!done)r=r "," v
        return r
    }
    function list_has(s,v,a,n,i){n=split(s,a,","); for(i=1;i<=n;i++)if(a[i]==v)return 1; return 0}
    FILENAME==requests {
        if(FNR>1){nr++; mid[nr]=$1; mtop[$1]=$2; mmode[$1]=$3; mauth[$1]=$4; mfam[$1]=$5; msem[$1]=$6; mdef[$1]=$7; mctx[$1]=$8; mheads[$1]=$9; mresults[$1]=$10}
        next
    }
    FILENAME==algebra {
        if(FNR>1){algebra_rows++; algebra_mode=$1; algebra_scope=$2; algebra_operation=$3; algebra_order=$4; algebra_duplicate=$5; algebra_context=$6}
        next
    }
    FILENAME==parents { if(FNR>0){np++; phead[np]=$1; ppred[np]=$2; pval[np]=$3}; next }
    FILENAME==parent_results { if(FNR>0){result_for_head[$1]=$2; result_bytes[$2]=$4}; next }
    FILENAME==receipts { if(FNR>1){receipt_for_consumer[$16]=$1; rdecision[$1]=$5; rfamily[$1]=$4; rsem[$1]=$7; rdef[$1]=$8; rdefbytes[$1]=$9}; next }
    FILENAME==contexts { if(FNR>1) context_seen[$1]=1; next }
    FILENAME==graph { if(FNR>1) definition_bytes[$1]=$2; next }
    FILENAME==authority { if(FNR>1){afamily[$1]=$4; asem[$1]=$6; astate[$1]=$3}; next }
    FILENAME==archive_closure {
        if(FNR>1){n=split($4,a,","); for(i=1;i<=n;i++)object_for[$2 SUBSEP a[i]]=$3}
        next
    }
    FILENAME==archive_objects { if(FNR>1){object_bytes_ref[$1]=$3; object_bytes[$1]=$4}; next }
    END {
        if(algebra_rows!=1 || algebra_mode!="explicit" || algebra_operation!="set-union" ||
           algebra_order!="predicate-value-c-order" || algebra_duplicate!="deduplicate-exact-pairs" ||
           algebra_context!="merge-request-target-context") exit 101
        for(i=1;i<=nr;i++){
            id=mid[i]; receipt=receipt_for_consumer[id]
            if(mmode[id]!="explicit" || mmode[id]!=algebra_mode || !context_seen[mctx[id]] || receipt=="" ||
               astate[mauth[id]]!="synthetic-eligible" || afamily[mauth[id]]!=mfam[id] || asem[mauth[id]]!=msem[id] ||
               rdecision[receipt]!=mauth[id] || rfamily[receipt]!=mfam[id] || rsem[receipt]!=msem[id] || rdef[receipt]!=mdef[id]) exit 102
            pairs=""; nheads=split(mheads[id],headv,","); nresults=split(mresults[id],resultv,",")
            if(nheads!=3 || nresults!=3) exit 103
            for(j=1;j<=nheads;j++) if(result_for_head[headv[j]]!=resultv[j]) exit 104
            for(j=1;j<=np;j++) if(list_has(mheads[id],phead[j])) pairs=csv_add(pairs,ppred[j] "=" pval[j])
            bytes="context=" mctx[id]; n=split(pairs,pairv,","); for(j=1;j<=n && pairs!="";j++)bytes=bytes ";" pairv[j]
            result_ref=object_for["merge-result" SUBSEP id]; root_ref=object_for["root" SUBSEP id]; provenance=object_for["provenance" SUBSEP id]
            if(result_ref=="" || root_ref=="" || provenance=="" || object_bytes[result_ref]!=bytes) exit 105
            print id,"merged","EXPLICIT_MERGE_RESULT",result_ref,mauth[id],mfam[id],msem[id],mdef[id],mctx[id],mresults[id] > merge_out
            print mtop[id],"merge",id,root_ref,"EXPLICIT_MERGE_RESULT",mfam[id],mauth[id],msem[id],mdef[id],definition_bytes[mdef[id]],receipt,"generated-same-run",mctx[id],provenance,result_ref,bytes >> identity_out
        }
    }
' "$fixtures/merge-requests.tsv" "$fixtures/merge-algebra.tsv" \
  "$parent_relations" "$parent_results" "$stage/generated-receipts.tsv" \
  "$fixtures/contexts.tsv" "$fixtures/definition-graph.tsv" \
  "$fixtures/synthetic-authority.tsv" "$fixtures/archive-closure.tsv" \
  "$fixtures/archive-objects.tsv"
finish_report "merge_request_id${tab}outcome${tab}status${tab}merge_result_ref${tab}target_authority_decision_ref${tab}target_semantics_family${tab}target_semantics_object_ref${tab}target_definition_object_ref${tab}target_context_ref${tab}parent_result_refs" merge-results "$merge_body"
finish_report "topology_id${tab}artifact_phase${tab}head_id${tab}root_ref${tab}head_status${tab}semantics_family${tab}synthetic_decision_ref${tab}semantics_object_ref${tab}definition_object_ref${tab}definition_bytes${tab}receipt_ref${tab}receipt_consumption${tab}context_ref${tab}provenance_ref${tab}result_ref${tab}identity_view_bytes" identity-results "$identity_body"

# Detached replay resolves only the requested archive inventory.  It rebuilds
# parent bytes from archived Head/Context/Input/Semantics/Receipt closure bytes,
# then re-applies exact-pair merge union and compares archived Result objects.
# Deficient archives never substitute the Current state fixture.
awk -F '\t' -v closure="$fixtures/archive-closure.tsv" \
    -v objects="$fixtures/archive-objects.tsv" -v cases="$fixtures/replay-cases.tsv" \
    -v states="$fixtures/replay-state-bytes.tsv" '
    BEGIN { OFS="\t" }
    function csv_add(s,v, a,n,i,r,done) {
        if(s=="")return v
        n=split(s,a,","); r=""; done=0
        for(i=1;i<=n;i++){
            if(!done && v<a[i]){r=(r==""?v:r "," v); done=1}
            if(a[i]==v)done=1
            r=(r==""?a[i]:r "," a[i])
        }
        if(!done)r=r "," v
        return r
    }
    function list_has(s,v,a,n,i){n=split(s,a,","); for(i=1;i<=n;i++)if(a[i]==v)return 1; return 0}
    function available(archive,obj){return member[archive SUBSEP obj] && !(variant[current_case]=="deficient" && removed[current_case]==obj)}
    function required_object(archive,role,required, i) {
        for(i=1;i<=nclosure;i++) if(car[i]==archive && crole[i]==role && list_has(crequired[i],required)) return cref[i]
        return ""
    }
    function required_by_object(archive,role,obj, i) {
        for(i=1;i<=nclosure;i++) if(car[i]==archive && crole[i]==role && cref[i]==obj) return crequired[i]
        return ""
    }
    function first_object(archive,role, i) {
        for(i=1;i<=nclosure;i++) if(car[i]==archive && crole[i]==role) return cref[i]
        return ""
    }
    function unwrap(bytes,prefix, value){value=bytes; sub("^" prefix "\\{","",value); sub(/\}$/,"",value); return value}
    function validate_receipt_closure(archive,receipt, a,n,i,c,member_ref) {
        if(!available(archive,receipt) || orole[receipt]!="receipt") return 0
        n=split(unwrap(obytes[receipt],"receipt-v1"),a,"\\|"); if(n!=11)return 0
        c=a[11]; if(!available(archive,c) || orole[c]!="validation-closure")return 0
        n=split(unwrap(obytes[c],"closure"),a,",")
        for(i=1;i<=n;i++){member_ref=a[i]; if(!available(archive,member_ref))return 0}
        replay_closure=c
        return 1
    }
    function validate_merge_closure(archive,request, fields,receipt,rf,n,decision,df,ctx,sem,def,validator) {
        n=split(unwrap(obytes[request],"merge"),fields,"\\|"); if(n!=9)return 0
        decision=fields[3]; sem=fields[5]; def=fields[6]; ctx=fields[7]
        receipt=required_object(archive,"receipt",request)
        if(!available(archive,decision)||orole[decision]!="decision" ||
           !available(archive,sem)||orole[sem]!="semantics" ||
           !available(archive,def)||orole[def]!="definition" ||
           !available(archive,ctx)||orole[ctx]!="context" ||
           !validate_receipt_closure(archive,receipt)) return 0
        n=split(unwrap(obytes[decision],"synthetic-human-authority"),df,"\\|"); if(n!=6)return 0
        n=split(unwrap(obytes[receipt],"receipt-v1"),rf,"\\|"); if(n!=11)return 0
        validator=rf[7]
        if(df[1]!="synthetic-eligible" || df[2]!=fields[4] || df[4]!=sem ||
           rf[1]!=fields[4] || rf[2]!=decision || rf[3]!=df[3] || rf[4]!=sem || rf[5]!=def ||
           rf[6]!=obytes[def] || !available(archive,validator) || orole[validator]!="validator" ||
           rf[8]!="validator-v1" || rf[9]!="identity-view-v1" ||
           rf[10]!="output-shape,select,typed-compare" || rf[11]!=replay_closure) return 0
        n=split(unwrap(obytes[ctx],"context"),df,"\\|"); if(n!=7)return 0
        return 1
    }
    function evaluate_parent(archive,result_ref, h,head_ref,head_fields,n,input_ref,input_fields,sem_ref,sem_bytes,witness,pairs,bytes,receipt,ctx) {
        replay_error=""; replay_detail="result-object"; replay_pairs=""; replay_bytes_ref=""
        if(!available(archive,result_ref) || orole[result_ref]!="result"){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        replay_detail="result-required-by"
        h=required_by_object(archive,"result",result_ref)
        if(h==""){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        head_ref=h
        replay_detail="head-object"
        if(!available(archive,head_ref) || orole[head_ref]!="head"){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        n=split(unwrap(obytes[head_ref],"head"),head_fields,"\\|"); if(n!=16){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        replay_topology=head_fields[1]; sem_ref=head_fields[4]; receipt=head_fields[6]; ctx=head_fields[7]
        replay_detail="head-pins"
        if(!available(archive,head_fields[2]) || !available(archive,sem_ref) || !available(archive,head_fields[5]) ||
           !available(archive,ctx) || !available(archive,head_fields[8]) || !available(archive,head_fields[9])) {
            replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0
        }
        replay_detail="receipt-closure"
        if(!validate_receipt_closure(archive,receipt)){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        replay_detail="historical-input"
        input_ref=required_object(archive,"input",head_ref)
        if(input_ref=="" || !available(archive,input_ref)){replay_error="HISTORICAL_INPUT_MISSING"; return 0}
        n=split(unwrap(obytes[input_ref],"relation"),input_fields,","); if(n!=3){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        replay_detail="semantics-object"
        sem_bytes=obytes[sem_ref]; if(index(sem_bytes,"selection(")==0){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        pairs=csv_add("",input_fields[2] "=" input_fields[3])
        if(index(sem_bytes,"selection-witness(")>0){
            witness=sem_bytes; sub(/^.*selection-witness\(/,"",witness); sub(/\).*$/,"",witness)
            n=split(witness,input_fields,","); if(n!=2){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
            pairs=csv_add(pairs,"semantics-witness=" input_fields[2])
        }
        bytes="context=" ctx; n=split(pairs,input_fields,","); for(h=1;h<=n;h++)bytes=bytes ";" input_fields[h]
        replay_detail="result-bytes"
        if(bytes!=obytes[result_ref]){replay_error="ARCHIVE_CLOSURE_MISMATCH"; return 0}
        replay_pairs=pairs; replay_bytes_ref=obytesref[result_ref]
        return 1
    }
    FILENAME==closure {
        if(FNR>1){nclosure++; car[nclosure]=$1; crole[nclosure]=$2; cref[nclosure]=$3; crequired[nclosure]=$4; member[$1 SUBSEP $3]=1; member_role[$1 SUBSEP $3]=$2}
        next
    }
    FILENAME==objects { if(FNR>1){orole[$1]=$2; obytesref[$1]=$3; obytes[$1]=$4}; next }
    FILENAME==states { if(FNR>1) state_bytes[$1]=$2; next }
    FILENAME==cases {
        if(FNR>1){nc++; caseid[nc]=$1; archive[nc]=$2; variant[nc]=$3; removed[nc]=$4; parent_refs[nc]=$5; merge_ref[nc]=$6; current_before[nc]=$7; current_after_expected[nc]=$8}
        next
    }
    END {
        for(ci=1;ci<=nc;ci++){
            current_case=ci; status=""; missing="-"; parent_output="-"; merge_output="-"; replay_topology=""
            for(i=1;i<=nclosure;i++) if(car[i]==archive[ci]){
                if(orole[cref[i]]!=crole[i] || obytesref[cref[i]]=="" || obytes[cref[i]]=="") status="ARCHIVE_CLOSURE_MISMATCH"
            }
            if(variant[ci]=="deficient"){
                missing=removed[ci]
                role=member_role[archive[ci] SUBSEP missing]
                if(role=="input") status="HISTORICAL_INPUT_MISSING"
                else status="ARCHIVE_CLOSURE_MISMATCH"
            }
            merge_request=first_object(archive[ci],"merge-request")
            if(merge_request!="" && available(archive[ci],merge_request)){
                n=split(unwrap(obytes[merge_request],"merge"),merge_fields,"\\|"); if(n==9) replay_topology=merge_fields[1]
            }
            if(status==""){
                if(merge_request=="" || !available(archive[ci],merge_request) ||
                   !validate_merge_closure(archive[ci],merge_request,merge_fields))
                    status="ARCHIVE_CLOSURE_MISMATCH"
            }
            if(status==""){
                parent_output=""; np=split(parent_refs[ci],requested_parent,","); all_pairs=""
                for(i=1;i<=np;i++){
                    if(!evaluate_parent(archive[ci],requested_parent[i])){
                        if(variant[ci]=="complete") print "E165_POSIX_ARCHIVE_PARENT_REPLAY_MISMATCH: " requested_parent[i] " " replay_detail > "/dev/stderr"
                        status=replay_error; break
                    }
                    parent_output=(parent_output=="" ? replay_bytes_ref : parent_output "," replay_bytes_ref)
                    replayed_pairs[requested_parent[i]]=replay_pairs
                }
                if(status==""){
                    if(!available(archive[ci],merge_ref[ci]) || orole[merge_ref[ci]]!="merge-result"){status="ARCHIVE_CLOSURE_MISMATCH"}
                    else {
                        requested_results=merge_fields[9]
                        for(i=1;i<=np;i++) if(!list_has(requested_results,requested_parent[i])) status="ARCHIVE_CLOSURE_MISMATCH"
                        for(i=1;i<=np;i++){
                            count=split(replayed_pairs[requested_parent[i]],pairv,",")
                            for(j=1;j<=count;j++) all_pairs=csv_add(all_pairs,pairv[j])
                        }
                        merge_bytes="context=" merge_fields[7]; count=split(all_pairs,pairv,","); for(j=1;j<=count;j++)merge_bytes=merge_bytes ";" pairv[j]
                        if(merge_bytes!=obytes[merge_ref[ci]]) status="ARCHIVE_CLOSURE_MISMATCH"
                        else merge_output=obytesref[merge_ref[ci]]
                    }
                }
            }
            if(status=="") status="byte-identical"
            else {parent_output="-"; merge_output="-"}
            current=(state_bytes[current_before[ci]]==state_bytes[current_after_expected[ci]] ? "unchanged" : "changed")
            if(replay_topology=="") replay_topology="TOPOLOGY_NOT_RESOLVED"
            print caseid[ci],archive[ci],status,parent_output,merge_output,missing,current,replay_topology,"unchanged"
        }
    }
' "$fixtures/archive-closure.tsv" "$fixtures/archive-objects.tsv" \
  "$fixtures/replay-state-bytes.tsv" "$fixtures/replay-cases.tsv" >"$body"
finish_report "case_id${tab}archive_ref${tab}replay_status${tab}parent_result_bytes${tab}merge_result_bytes${tab}missing_object_ref${tab}current_after${tab}headset_after${tab}actual_version_authority_after" archive-replay "$body"

# The manifest is checked again after every derivation and before any report is
# made visible at OUTDIR.  Only the twelve normal reports survive publication.
cmp -s "$manifest_before" "$manifest" || {
    printf 'E165_POSIX_VERSION_MANIFEST_CHANGED\n' >&2
    exit 1
}
for report in archive-replay authority-decisions candidate-differences candidate-result-stability classification-proposals context-delegation-views generated-receipts head-consumption-controls head-control-artifacts head-results identity-results merge-results validation-results; do
    [ -f "$stage/$report.tsv" ] || { printf 'E165_POSIX_REPORT_MISSING: %s\n' "$report" >&2; exit 1; }
done

rm -f "$manifest_before" "$body" "$candidate_evaluations" "$candidate_stability" \
    "$stability_details" "$candidate_differences" "$validation_body" "$receipt_body" \
    "$head_body" "$identity_body" "$view_body" "$parent_relations" "$parent_results" "$merge_body" \
    "$control_body" "$control_artifacts" "$control_status"
[ ! -e "$out_path" ] || { printf 'E165_POSIX_OUTDIR_NOT_FRESH\n' >&2; exit 73; }
mv "$stage" "$out_path"
published=1
trap - EXIT HUP INT TERM
printf 'E165_E168_POSIX_VALID reports=13\n'
