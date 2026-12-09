#!/bin/sh
# shellcheck shell=sh
# size-exception: the experiment keeps one auditable operation dispatch and shared state-transition boundary
# tier: 3
# role: domain
# SPEC: specs/kernel.md
# Description: connect the experiment-local Core v1 Repository, Evaluation, Effect, and Publication operations
# Globals: CORE_V1_BACKEND, CORE_V1_SYNC, CORE_V1_EFFECTS, CORE_V1_MUTANT, CORE_V1_H2_CONTROL
# Arguments: one declared operation followed by explicit peer, Root, Result, or sync operands
# Outputs: stable tab-separated observations or typed failures
# Returns: zero only when the requested operation completes without a contract violation
# State Effects: mutating operations write only the explicit peer or session directory
# Idempotency: exact Object, Result, Effect, Publication, and transfer retries do not duplicate semantic state
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo_root=$(CDPATH='' cd -- "$root/../.." && pwd)
backend=${CORE_V1_BACKEND:-$repo_root/model/six-peer-conflict/bin/backend.sh}
sync=${CORE_V1_SYNC:-$repo_root/model/filesystem-sync-contract/bin/sync.sh}
effects=${CORE_V1_EFFECTS:-$root/fixtures/effects.tsv}
roots=${CORE_V1_ROOTS:-$root/fixtures/roots.tsv}
publications=${CORE_V1_PUBLICATIONS:-$root/fixtures/publications.tsv}
receipt_template=${CORE_V1_RECEIPT_TEMPLATE:-$root/fixtures/receipt-template.tsv}
mutant=${CORE_V1_MUTANT:-none}
h2_control=${CORE_V1_H2_CONTROL:-none}
[ "$mutant" != IV02 ] || export E140_MUTANT=RV21
# shellcheck source=../lib/evaluation-input.sh
. "$root/lib/evaluation-input.sh"

fail() { printf '%s%s\n' "$1" "${2:+: $2}" >&2; exit 1; }
repo_export() {
    "$backend" export "$1"
    if [ "$mutant" = IV07 ] && [ -f "$1/local/relations.tsv" ]; then
        awk -F '\t' 'NR>1{print "local:"$1"\tlocal_relation\t"$2"\t"$3"\t"$4"\t-\t-\t-\t-\t-"}' "$1/local/relations.tsv"
    fi
}

init_peer() {
    _peer=$1 _kind=$2 _local=$3
    "$backend" init "$_peer" "$_kind"
    mkdir -p "$_peer/local"
    cp "$_local" "$_peer/local/relations.tsv"
    printf '' >"$_peer/local/receipts.tsv"
    printf 'result_id\troot\tdefinition\tdisplay\tlanguage\tstatus\n' >"$_peer/local/results.tsv"
    printf 'prepared_id\tdefinition\tsemantics\n' >"$_peer/local/prepared.tsv"
    printf 'session\tstatus\n' >"$_peer/local/transfers.tsv"
}

put_objects() {
    if [ "$mutant" = IV01 ] && [ "$(sed -n '1p' "$1/backend")" = flatfile ]; then
        sed -n 'p' "$2" >>"$1/state.tsv"
    else
        "$backend" ingest "$1" "$2"
    fi
}

field_for_object() {
    _peer=$1 _id=$2 _field=$3
    repo_export "$_peer" | awk -F '\t' -v id="$_id" -v f="$_field" '$1==id { print $f; found=1 } END{if(!found)exit 1}'
}

has_object() { repo_export "$1" | awk -F '\t' -v id="$2" '$1==id {found=1} END{exit !found}'; }

validate_root() {
    _peer=$1 _root=$2
    _kind=$(field_for_object "$_peer" "$_root" 2) || fail CORE_V1_ROOT_MISSING "$_root"
    [ "$_kind" = root ] || fail CORE_V1_ROOT_KIND "$_root"
    _members=$(field_for_object "$_peer" "$_root" 9)
    _oldifs=$IFS; IFS=,
    for _member in $_members; do
        [ -n "$_member" ] || continue
        has_object "$_peer" "$_member" || { [ "$mutant" = IV03 ] || fail CORE_V1_ROOT_INCOMPLETE "$_root/$_member"; }
    done
    IFS=$_oldifs
}

construct_root() {
    _peer=$1 _root=$2 _parents=$3 _members=$4
    _oldifs=$IFS; IFS=,
    for _member in $_members; do has_object "$_peer" "$_member" || fail CORE_V1_ROOT_INCOMPLETE "$_root/$_member"; done
    IFS=$_oldifs
    _tmp=$(mktemp "${TMPDIR:-/tmp}/core-v1-root.XXXXXX")
    trap 'rm -f "$_tmp"' EXIT HUP INT TERM
    printf '%s\troot\tstate\tcomplete\tcomplete\t-\t-\t%s\t%s\t-\n' "$_root" "$_parents" "$_members" >"$_tmp"
    "$backend" ingest "$_peer" "$_tmp"
    rm -f "$_tmp"; trap - EXIT HUP INT TERM
}

receipt_rows() {
    _rid=$1 _definition=$2 _producer=$3 _semantics=$4
    awk -F '\t' -v rid="$_rid" -v definition="$_definition" -v semantics="$_semantics" -v producer="$_producer" 'BEGIN{OFS="\t"}
        NR==1{next}
        $1=="receipt_scalar"{print "rs:"rid,$1,rid,"definition",definition,"semantics="semantics,"validator="$5,"-","-","shape="$6";result="$7}
        $1=="receipt_finding"{print "rf:"rid,$1,rid,"finding",$8,"-","-","-","-","-"}
        $1=="receipt_capability"{print "rc:"rid":"$8,$1,rid,"requires",$8,"-","-","-","-","-"}
        $1=="validator_output"{print "ro:"rid,$1,rid,"run","run-"rid,"producer",producer,"-","-","-"}
    ' "$receipt_template"
}

validate_definition() {
    _peer=$1 _root=$2 _definition=$3 _rid=$4 _placement=$5 _producer=$6
    validate_root "$_peer" "$_root"
    _kind=$(field_for_object "$_peer" "$_definition" 2) || fail CORE_V1_DEFINITION_MISSING "$_definition"
    [ "$_kind" = definition ] || fail CORE_V1_DEFINITION_INVALID "$_definition"
    _target=$(field_for_object "$_peer" "$_definition" 7)
    [ "$_target" = sem-v1 ] || { [ "$mutant" = IV04 ] || fail CORE_V1_SEMANTICS_UNSUPPORTED "$_target"; }
    _tmp=$(mktemp "${TMPDIR:-/tmp}/core-v1-receipt.XXXXXX")
    trap 'rm -f "$_tmp"' EXIT HUP INT TERM
    receipt_rows "$_rid" "$_definition" "$_producer" "$_target" >"$_tmp"
    case $_placement in
        local-only) cat "$_tmp" >>"$_peer/local/receipts.tsv"; LC_ALL=C sort -u -o "$_peer/local/receipts.tsv" "$_peer/local/receipts.tsv" ;;
        synchronized) "$backend" ingest "$_peer" "$_tmp" ;;
        *) fail CORE_V1_RECEIPT_PLACEMENT "$_placement" ;;
    esac
    rm -f "$_tmp"; trap - EXIT HUP INT TERM
    printf '%s\tValidated\taccepted\n' "$_rid"
}

receipt_inventory() {
    _peer=$1
    repo_export "$_peer" | awk -F '\t' '$2 ~ /^receipt_/ || $2=="validator_output"'
    sed -n 'p' "$_peer/local/receipts.tsv"
}

local_has() {
    awk -F '\t' -v relation="$2" -v left="$3" -v right="$4" '
        NR>1 && $1==relation && $2==left && $3==right && $4=="present" {found=1}
        END{exit !found}
    ' "$1/local/relations.tsv"
}

binding_value() {
    awk -F '\t' -v binding="$2" -v field="$3" '$1=="accepted_binding"&&$2==binding{print $field;found=1}END{if(!found)exit 1}' "$1/local/relations.tsv"
}

evaluate() {
    _peer=$1 _root=$2 _definition=$3 _rid=$4 _binding=${5:-binding-v1} _request_semantics=${6:-sem-v1} _request_shape=${7:-identity}
    if [ "$mutant" = IV14 ] && [ "$_root" = root-left ]; then
        _current=$(derive_headset "$_peer" | sed -n '1p')
        [ -z "$_current" ] || _root=$_current
    fi
    validate_root "$_peer" "$_root"
    _tmp=$(mktemp "${TMPDIR:-/tmp}/core-v1-eval.XXXXXX")
    trap 'rm -f "$_tmp"' EXIT HUP INT TERM
    receipt_inventory "$_peer" >"$_tmp"
    _scalar=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_scalar"&&$3==rid{n++}END{print n+0}' "$_tmp")
    [ "$_scalar" -eq 1 ] || { printf 'ineligible\tRECEIPT_NOT_AVAILABLE\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }
    _receipt_definition=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_scalar"&&$3==rid{print $5;exit}' "$_tmp")
    _receipt_semantics=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_scalar"&&$3==rid{x=$6;sub(/^semantics=/,"",x);print x;exit}' "$_tmp")
    _receipt_validator=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_scalar"&&$3==rid{x=$7;sub(/^validator=/,"",x);print x;exit}' "$_tmp")
    _receipt_shape=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_scalar"&&$3==rid{x=$10;sub(/^shape=/,"",x);sub(/;.*/,"",x);print x;exit}' "$_tmp")
    _receipt_result=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_scalar"&&$3==rid{x=$10;sub(/.*;result=/,"",x);print x;exit}' "$_tmp")
    _output=$(awk -F '\t' -v rid="$_rid" '$2=="validator_output"&&$3==rid{n++}END{print n+0}' "$_tmp")
    _finding=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_finding"&&$3==rid&&$5=="ACCEPTED"{n++}END{print n+0}' "$_tmp")
    _caps=$(awk -F '\t' -v rid="$_rid" '$2=="receipt_capability"&&$3==rid{all++;if($5=="select")s++;if($5=="typed-compare")t++}END{print all+0 ":" s+0 ":" t+0}' "$_tmp")
    [ "$_output" -eq 1 ] && [ "$_finding" -eq 1 ] && [ "$_caps" = 2:1:1 ] && [ "$_receipt_result" = accepted ] || { [ "$mutant" = IV05 ] || { printf 'ineligible\tRECEIPT_CLOSURE_INCOMPLETE\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }; }
    [ "$_receipt_definition" = "$_definition" ] || { printf 'ineligible\tRECEIPT_DEFINITION_MISMATCH\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }
    [ "$_receipt_semantics" = "$_request_semantics" ] || { printf 'ineligible\tRECEIPT_SEMANTICS_MISMATCH\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }
    _binding_validator=$(binding_value "$_peer" "$_binding" 3) || { printf 'ineligible\tACCEPTED_BINDING_MISSING\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }
    _binding_semantics=$(binding_value "$_peer" "$_binding" 4)
    [ "$_receipt_validator" = "$_binding_validator" ] && [ "$_receipt_semantics" = "$_binding_semantics" ] || { printf 'ineligible\tVALIDATOR_BINDING_MISMATCH\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }
    [ "$_receipt_shape" = "$_request_shape" ] || { printf 'ineligible\tOUTPUT_SHAPE_MISMATCH\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }
    local_has "$_peer" executor_capability executor-v1 select || { [ "$mutant" = IV06 ] || { printf 'ineligible\tCAPABILITY_MISSING\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }; }
    local_has "$_peer" executor_capability executor-v1 typed-compare || { [ "$mutant" = IV06 ] || { printf 'ineligible\tCAPABILITY_MISSING\n'; rm -f "$_tmp"; trap - EXIT HUP INT TERM; return 0; }; }
    if [ "$mutant" = IV09 ]; then printf 'eval\t%s\t%s\n' "$_root" "$_definition" >>"$_peer/local/prepared.tsv"; fi
    evaluate_checked_input "$_peer" "$_root" "$_definition" "$_rid" "$_binding" "$_request_semantics" "$_request_shape"
    rm -f "$_tmp"; trap - EXIT HUP INT TERM
}

record_result() {
    _peer=$1 _rid=$2 _root=$3 _definition=$4 _display=$5 _language=$6 _status=${7:-complete}
    _file="$_peer/local/results.tsv"
    _old=$(awk -F '\t' -v id="$_rid" '$1==id{print;exit}' "$_file")
    _row=$(printf '%s\t%s\t%s\t%s\t%s\t%s' "$_rid" "$_root" "$_definition" "$_display" "$_language" "$_status")
    [ -z "$_old" ] || { [ "$_old" = "$_row" ] || fail CORE_V1_RESULT_COLLISION "$_rid"; return 0; }
    printf '%s\n' "$_row" >>"$_file"
    if [ "$mutant" = IV10 ] && [ "$_rid" = result-left ]; then apply_effect "$_peer" effect-left none >/dev/null; fi
}

effect_field() { awk -F '\t' -v id="$1" -v field="$2" 'NR>1&&$1==id{print $field;found=1}END{if(!found)exit 1}' "$effects"; }
root_field() { awk -F '\t' -v id="$1" -v field="$2" 'NR>1&&$1==id{print $field;found=1}END{if(!found)exit 1}' "$roots"; }

apply_effect() {
    _peer=$1 _effect=$2 _failpoint=$3
    _bases=$(effect_field "$_effect" 2) || fail CORE_V1_EFFECT_MISSING "$_effect"
    _association=$(effect_field "$_effect" 3); _predicate=$(effect_field "$_effect" 4); _value=$(effect_field "$_effect" 5)
    _result=$(effect_field "$_effect" 6); _transition=$(effect_field "$_effect" 7); _observation=$(effect_field "$_effect" 8); _newroot=$(effect_field "$_effect" 9)
    _result_status=$(awk -F '\t' -v id="$_result" '$1==id{print $6;found=1}END{if(!found)exit 1}' "$_peer/local/results.tsv") || fail CORE_V1_EFFECT_RESULT_MISSING "$_result"
    [ "$_result_status" = complete ] || fail CORE_V1_RESULT_INCOMPLETE "$_result"
    _result_root=$(awk -F '\t' -v id="$_result" '$1==id{print $2;exit}' "$_peer/local/results.tsv")
    [ "$_result_root" = "$_bases" ] || fail CORE_V1_STALE_EXPECTED_ROOT "$_result_root/$_bases"
    if has_object "$_peer" "$_transition"; then
        if ! has_object "$_peer" "$_association" || ! has_object "$_peer" "$_observation" || ! has_object "$_peer" "$_newroot"; then
            fail CORE_V1_EFFECT_PARTIAL_REPLAY "$_effect"
        fi
        printf '%s\tduplicate\n' "$_effect"; return 0
    fi
    if [ "$_failpoint" != none ]; then
        if [ "$mutant" = IV11 ]; then
            _partial=$(mktemp "${TMPDIR:-/tmp}/core-v1-partial.XXXXXX")
            printf '%s\tassociation\tentity-lef\t%s\t%s\t%s\t-\t-\t-\t-\n' "$_association" "$_predicate" "$_value" "$_effect" >"$_partial"
            "$backend" ingest "$_peer" "$_partial"; rm -f "$_partial"
        fi
        fail CORE_V1_EFFECT_FAILPOINT "$_failpoint"
    fi
    _oldifs=$IFS; IFS=,
    for _base in $_bases; do validate_root "$_peer" "$_base"; done
    IFS=$_oldifs
    _fixture_parents=$(root_field "$_newroot" 2)
    [ "$_fixture_parents" = "$_bases" ] || fail CORE_V1_EFFECT_ROOT_PARENT_MISMATCH "$_newroot"
    _members=$(root_field "$_newroot" 3)
    _tmp=$(mktemp "${TMPDIR:-/tmp}/core-v1-effect.XXXXXX")
    trap 'rm -f "$_tmp"' EXIT HUP INT TERM
    {
        printf '%s\tassociation\tentity-lef\t%s\t%s\t%s\t-\t-\t-\t-\n' "$_association" "$_predicate" "$_value" "$_effect"
        printf '%s\tstate_transition\t%s\tapplies\t%s\t%s\t%s\t%s\t-\t-\n' "$_transition" "$_effect" "$_result" "$_effect" "$_newroot" "$_bases"
        _observation_result=$_result
        if [ "$h2_control" = wrong-causal-link ] && [ "$_effect" = effect-merge ]; then
            _observation_result=result-right
        fi
        printf '%s\tdecision_observation\t%s\tused-result\t%s\t%s\t%s\t%s\t-\t-\n' "$_observation" "$_effect" "$_observation_result" "$_transition" "$_newroot" "$_bases"
        printf '%s\troot\tstate\tcomplete\tcomplete\t%s\t-\t%s\t%s\t-\n' "$_newroot" "$_effect" "$_bases" "$_members"
    } >"$_tmp"
    "$backend" ingest "$_peer" "$_tmp"
    rm -f "$_tmp"; trap - EXIT HUP INT TERM
    printf '%s\tapplied\t%s\n' "$_effect" "$_newroot"
}

publish_root() {
    _peer=$1 _root=$2 _disposition=$3
    validate_root "$_peer" "$_root"
    _pub=$(awk -F '\t' -v root="$_root" -v disposition="$_disposition" 'NR>1&&$2==root&&$3==disposition{print $1;found=1}END{if(!found)exit 1}' "$publications") || fail CORE_V1_PUBLICATION_FIXTURE_MISSING "$_root/$_disposition"
    _tmp=$(mktemp "${TMPDIR:-/tmp}/core-v1-pub.XXXXXX")
    trap 'rm -f "$_tmp"' EXIT HUP INT TERM
    printf '%s\tpublication\tauthority-main\tproposes\t%s\t%s\t%s\t-\t-\t-\n' "$_pub" "$_root" "$_disposition" "$_root" >"$_tmp"
    "$backend" ingest "$_peer" "$_tmp"
    rm -f "$_tmp"; trap - EXIT HUP INT TERM
}

derive_headset() {
    _peer=$1
    repo_export "$_peer" | awk -F '\t' -v mutant="$mutant" '
        $2=="root"{roots[$1]=1;n=split($8,p,/,/);for(i=1;i<=n;i++)if(p[i]!=""&&p[i]!="-")anc[$1 SUBSEP p[i]]=1}
        $2=="publication"&&$6=="accepted"{published[$5]=1}
        END{
            if(mutant=="IV12")for(r in roots)published[r]=1
            changed=1
            while(changed){changed=0;for(k in anc){split(k,x,SUBSEP);for(m in anc){split(m,y,SUBSEP);if(x[2]==y[1]&&!anc[x[1] SUBSEP y[2]]){anc[x[1] SUBSEP y[2]]=1;changed=1}}}}
            for(a in published){tip=1;for(b in published)if(a!=b&&anc[b SUBSEP a]){tip=0;break};if(tip)heads[a]=1}
            if(mutant=="IV13"){for(a in heads)if(one==""||a<one)one=a;if(one!="")print one}
            else for(a in heads)print a
        }
    ' | LC_ALL=C sort
}

add_capability() {
    _peer=$1 _cap=$2
    printf 'executor_capability\texecutor-v1\t%s\tpresent\n' "$_cap" >>"$_peer/local/relations.tsv"
    { sed -n '1p' "$_peer/local/relations.tsv"; sed -n '2,$p' "$_peer/local/relations.tsv" | LC_ALL=C sort -u; } >"$_peer/local/relations.new"
    mv "$_peer/local/relations.new" "$_peer/local/relations.tsv"
}

sync_peer() {
    _sender=$1 _receiver=$2 _work=$3 _label=$4 _limit=$5 _order=$6
    mkdir -p "$_work"
    "$sync" cut "$_sender" "$_work/sender-cut-$_label" "sender-$_label"
    "$sync" cut "$_receiver" "$_work/receiver-cut-$_label" "receiver-$_label"
    "$sync" plan "$_work/sender-cut-$_label" "$_work/receiver-cut-$_label" "$_work/session-$_label" sender receiver
    "$sync" transfer "$_work/session-$_label" "$_receiver" "$_limit" "$_order"
    "$sync" status "$_work/session-$_label"
}

sync_resume() {
    _session=$1 _receiver=$2 _limit=$3 _order=$4
    "$sync" transfer "$_session" "$_receiver" "$_limit" "$_order"
    "$sync" status "$_session"
}

case ${1:-} in
    init) [ "$#" -eq 4 ] || fail CORE_V1_USAGE init; init_peer "$2" "$3" "$4" ;;
    put-object) [ "$#" -eq 3 ] || fail CORE_V1_USAGE put-object; put_objects "$2" "$3" ;;
    construct-root) [ "$#" -eq 5 ] || fail CORE_V1_USAGE construct-root; construct_root "$2" "$3" "$4" "$5" ;;
    validate-root) [ "$#" -eq 3 ] || fail CORE_V1_USAGE validate-root; validate_root "$2" "$3" ;;
    validate-definition) [ "$#" -eq 7 ] || fail CORE_V1_USAGE validate-definition; validate_definition "$2" "$3" "$4" "$5" "$6" "$7" ;;
    evaluate)
        { [ "$#" -eq 5 ] || [ "$#" -eq 8 ]; } || fail CORE_V1_USAGE evaluate
        if [ "$#" -eq 5 ]; then evaluate "$2" "$3" "$4" "$5"; else evaluate "$2" "$3" "$4" "$5" "$6" "$7" "$8"; fi
        ;;
    record-result)
        { [ "$#" -eq 7 ] || [ "$#" -eq 8 ]; } || fail CORE_V1_USAGE record-result
        if [ "$#" -eq 7 ]; then record_result "$2" "$3" "$4" "$5" "$6" "$7"; else record_result "$2" "$3" "$4" "$5" "$6" "$7" "$8"; fi
        ;;
    apply-effect) [ "$#" -eq 4 ] || fail CORE_V1_USAGE apply-effect; apply_effect "$2" "$3" "$4" ;;
    publish-root) [ "$#" -eq 4 ] || fail CORE_V1_USAGE publish-root; publish_root "$2" "$3" "$4" ;;
    derive-headset) [ "$#" -eq 2 ] || fail CORE_V1_USAGE derive-headset; derive_headset "$2" ;;
    add-capability) [ "$#" -eq 3 ] || fail CORE_V1_USAGE add-capability; add_capability "$2" "$3" ;;
    sync) [ "$#" -eq 7 ] || fail CORE_V1_USAGE sync; sync_peer "$2" "$3" "$4" "$5" "$6" "$7" ;;
    sync-resume) [ "$#" -eq 5 ] || fail CORE_V1_USAGE sync-resume; sync_resume "$2" "$3" "$4" "$5" ;;
    export) [ "$#" -eq 2 ] || fail CORE_V1_USAGE export; repo_export "$2" ;;
    *) fail CORE_V1_USAGE 'declared operation' ;;
esac
