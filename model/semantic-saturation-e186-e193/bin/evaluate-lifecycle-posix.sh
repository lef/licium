#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: POSIX file-backed Observation, cache, and restart lifecycle evaluator
# SPEC: specs/contract.md
# Description:POSIX file-backed Observation, cache, and restart lifecycle evaluator
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
# size-exception: finite decision paths remain co-located for direct audit
set -eu

[ "$#" -eq 3 ] || { printf 'E186_LIFECYCLE_POSIX_USAGE\n' >&2; exit 64; }
fixtures=$1
out=$2
mutation=$3
[ ! -e "$out" ] || { printf 'E186_LIFECYCLE_POSIX_OUT_EXISTS\n' >&2; exit 73; }
mkdir -p "$out/state"
tab=$(printf '\t')

printf 'case_id\toutcome_returned\tcandidate_count\teligible_observation_count\ttriggering_identity_rows\tlater_selected_rows\tpersistence_attempts\trecursive_attempts\tstatus\n' >"$out/e187-observation.tsv"
while IFS="$tab" read -r id mode observation new_bytes existing_bytes available trigger_select later_select; do
    [ "$id" = case_id ] && continue
    if [ "$mutation" = ST01 ] && [ "$observation" = observation-3 ]; then available=1; fi
    if [ "$mutation" = ST02 ] && [ "$id" = O03 ]; then mode=return-only; fi
    store=$out/state/observation-$id
    mkdir -p "$store"
    printf 'OBJECT_IDENTITY_COLLISION\n' >"$store/outcome"
    if [ "$mode" != return-only ]; then
        printf 'persist\n' >>"$store/attempts"
        if [ "$available" = 1 ]; then
            if [ "$existing_bytes" != - ]; then
                printf '%s\t%s\n' "$observation" "$existing_bytes" >>"$store/candidates.stage"
            fi
            printf '%s\t%s\n' "$observation" "$new_bytes" >>"$store/candidates.stage"
            if [ "$mutation" = ST29 ] && [ "$existing_bytes" != - ]; then
                printf '%s\t%s\n' "$observation" "$new_bytes" >"$store/candidates.stage"
            fi
            LC_ALL=C sort -u "$store/candidates.stage" >"$store/candidates.new"
            mv "$store/candidates.new" "$store/candidates"
            rm -f "$store/candidates.stage"
        elif [ "$mutation" = ST04 ]; then
            printf 'recursive\n' >"$store/recursive-attempts"
        fi
    fi
    if [ "$mutation" = ST32 ] && [ "$available" = 0 ]; then rm -f "$store/outcome"; fi
    candidates=0
    [ ! -f "$store/candidates" ] || candidates=$(wc -l <"$store/candidates" | tr -d ' ')

    # Observation candidates are ordinary Objects in an explicit audit Root.
    # Identity Views are derived by traversing a requested Root and applying a
    # Definition selector; neither output is copied directly from fixture flags.
    : >"$store/root-members.tsv"
    : >"$store/root-parents.tsv"
    : >"$store/definitions.tsv"
    if [ -f "$store/candidates" ]; then
        awk -F '\t' -v r="audit-root-$id" 'BEGIN{OFS="\t"}{print r,"observation",$1,$2}' "$store/candidates" >>"$store/root-members.tsv"
    fi
    printf '%s\tidentity-source\tsource-%s\tvalue-%s\n' "trigger-root-$id" "$id" "$id" >>"$store/root-members.tsv"
    printf '%s\tidentity-source\tsource-%s\tvalue-%s\n' "later-root-$id" "$id" "$id" >>"$store/root-members.tsv"
    printf '%s\tobservation\n' "audit-definition-$id" >>"$store/definitions.tsv"
    if [ "$trigger_select" = 1 ] || { [ "$mutation" = ST03 ] && [ "$candidates" -eq 1 ]; }; then
        printf '%s\t%s\n' "trigger-root-$id" "audit-root-$id" >>"$store/root-parents.tsv"
        printf '%s\tobservation\n' "trigger-definition-$id" >>"$store/definitions.tsv"
    fi
    if [ "$later_select" = 1 ] && [ "$mutation" != ST33 ]; then
        printf '%s\t%s\n' "later-root-$id" "audit-root-$id" >>"$store/root-parents.tsv"
        printf '%s\tobservation\n' "later-definition-$id" >>"$store/definitions.tsv"
    fi

    evaluate_root() {
        _root=$1 _definition=$2 _view=$3
        : >"$_view"
        grep -Fqx "$_definition${tab}observation" "$store/definitions.tsv" || return 0
        awk -F '\t' -v OFS='\t' -v root="$_root" '
          FILENAME==ARGV[1] { if ($1==root) parent[$2]=1; next }
          $1==root && $2=="observation" { print $3,$4 }
          parent[$1] && $2=="observation" { print $3,$4 }
        ' "$store/root-parents.tsv" "$store/root-members.tsv" | LC_ALL=C sort -u >"$_view.stage"
        mv "$_view.stage" "$_view"
    }
    evaluate_root "audit-root-$id" "audit-definition-$id" "$store/audit-view"
    evaluate_root "trigger-root-$id" "trigger-definition-$id" "$store/triggering-view"
    evaluate_root "later-root-$id" "later-definition-$id" "$store/later-view"
    eligible=0
    [ "$(wc -l <"$store/audit-view" | tr -d ' ')" -ne 1 ] || eligible=1
    outcome=0; [ ! -f "$store/outcome" ] || outcome=1
    triggering=$(wc -l <"$store/triggering-view" | tr -d ' ')
    later=$(wc -l <"$store/later-view" | tr -d ' ')
    attempts=0; [ ! -f "$store/attempts" ] || attempts=$(wc -l <"$store/attempts" | tr -d ' ')
    recursive=0; [ ! -f "$store/recursive-attempts" ] || recursive=$(wc -l <"$store/recursive-attempts" | tr -d ' ')
    if [ "$mode" = return-only ]; then status=OUTCOME_ONLY
    elif [ "$available" = 0 ]; then status=OBSERVATION_STORE_UNAVAILABLE
    elif [ "$candidates" -gt 1 ]; then status=AUDIT_VIEW_REPRESENTATION_COLLISION
    elif [ "$later" -gt 0 ]; then status=OBSERVATION_SELECTED
    else status=OBSERVATION_PERSISTED
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$outcome" "$candidates" "$eligible" "$triggering" "$later" "$attempts" "$recursive" "$status" >>"$out/e187-observation.tsv"
done <"$fixtures/observation-cases.tsv"

lookup_source() {
    awk -F '\t' -v key="$1" 'NR>1&&$1==key{print $2 "\t" $3;found=1}END{if(!found)exit 1}' "$fixtures/evaluation-sources.tsv"
}

printf 'case_id\tstatus\tcache_hit\tlocal_evaluation\tcopied_foreign_result\tlogical_result\n' >"$out/e189-cache.tsv"
while IFS="$tab" read -r id request_mode entry_id cache_present request_domain cut definition profile context semantics authority receipt evaluator transport; do
    [ "$id" = case_id ] && continue
    store=$out/state/cache-$id
    mkdir -p "$store"
    entry=$(awk -F '\t' -v key="$entry_id" 'NR>1&&$1==key{print;found=1}END{if(!found)exit 1}' "$fixtures/cache-entries.tsv")
    eviction_case=0
    if [ "$cache_present" = 0 ] && [ "$entry_id" = cache-success ] && [ "$transport" = local ]; then eviction_case=1; fi
    if [ "$cache_present" = 1 ]; then
        printf '%s\n' "$entry" >"$store/cache-entry.stage"
        mv "$store/cache-entry.stage" "$store/cache-entry"
    elif [ "$eviction_case" -eq 1 ]; then
        # Persist, evict, and then reopen the store. The normal decision sees
        # no current entry; ST30 deliberately consults the retired bytes.
        printf '%s\n' "$entry" >"$store/cache-entry"
        mv "$store/cache-entry" "$store/evicted-entry"
    fi
    if [ "$mutation" = ST30 ] && [ "$eviction_case" -eq 1 ]; then
        cp "$store/evicted-entry" "$store/cache-entry"
        : >"$store/evicted-entry-illegally-reused"
    fi
    if [ "$mutation" = ST19 ] && [ "$cache_present" = 0 ] && [ "$entry_id" = cache-collision ]; then
        printf '%s\t-\t-\t-\t-\t-\t-\t-\t-\t-\trelation-collision\tOBJECT_IDENTITY_COLLISION\t-\n' "$entry_id" >"$store/unpinned-negative-entry"
        cp "$store/unpinned-negative-entry" "$store/cache-entry"
    fi
    hit=0; local_eval=0; copied=0; logical=-
    if [ "$transport" = foreign-evidence ]; then
        if [ "$mutation" = ST12 ]; then
            hit=0; local_eval=0; copied=1; status=FOREIGN_RESULT_COPIED
            logical=$(printf '%s\n' "$entry" | awk -F '\t' '{print $13}'); [ -n "$logical" ] || logical=-
            printf '%s\n' "$logical" >"$store/copied-foreign-result"
        else
            source=$(printf '%s\n' "$entry" | awk -F '\t' '{print $11}')
            lookup_source "$source" >"$store/local-evaluation"
            IFS="$tab" read -r source_status source_value <"$store/local-evaluation"
            local_eval=1; status=FOREIGN_EVIDENCE_REEVALUATED
            if [ "$source_status" = OBJECT_IDENTITY_COLLISION ]; then logical=OBJECT_IDENTITY_COLLISION; else logical=$source_value; fi
        fi
    elif [ -f "$store/cache-entry" ]; then
        IFS="$tab" read -r _stored_id stored_domain stored_cut stored_definition stored_profile stored_context stored_semantics stored_authority stored_receipt stored_evaluator _stored_source stored_status stored_value <"$store/cache-entry"
        if [ "$mutation" = ST19 ] && [ -f "$store/unpinned-negative-entry" ]; then
            hit=1; status=VERIFIED_COLLISION_RESULT; logical=OBJECT_IDENTITY_COLLISION
        elif [ "$request_domain" != "$stored_domain" ]; then status=CACHE_DOMAIN_MISMATCH
        elif [ "$cut" != "$stored_cut" ] && ! { [ "$mutation" = ST08 ] && [ "$request_mode" = ambient-current ]; }; then status=CACHE_KNOWLEDGE_CUT_MISMATCH
        elif [ "$definition" != "$stored_definition" ]; then status=CACHE_DEFINITION_MISMATCH
        elif [ "$profile" != "$stored_profile" ]; then status=CACHE_PROFILE_MISMATCH
        elif [ "$context" != "$stored_context" ] && [ "$mutation" != ST09 ]; then status=CACHE_CONTEXT_MISMATCH
        elif [ "$semantics" != "$stored_semantics" ]; then status=CACHE_SEMANTICS_MISMATCH
        elif [ "$authority" != "$stored_authority" ]; then status=CACHE_AUTHORITY_DECISION_MISMATCH
        elif [ "$receipt" != "$stored_receipt" ]; then status=CACHE_RECEIPT_MISMATCH
        elif [ "$evaluator" != "$stored_evaluator" ]; then status=CACHE_EVALUATOR_SEMANTICS_MISMATCH
        else
            hit=1
            if [ "$stored_status" = OBJECT_IDENTITY_COLLISION ]; then status=VERIFIED_COLLISION_RESULT; logical=OBJECT_IDENTITY_COLLISION
            else status=VERIFIED_CACHE_HIT; logical=$stored_value
            fi
        fi
    else
        source=$(printf '%s\n' "$entry" | awk -F '\t' '{print $11}')
        lookup_source "$source" >"$store/local-evaluation"
        IFS="$tab" read -r source_status source_value <"$store/local-evaluation"
        local_eval=1
        if [ "$source_status" = OBJECT_IDENTITY_COLLISION ]; then status=COLLISION_RESULT_REEVALUATED; logical=OBJECT_IDENTITY_COLLISION
        else status=CACHE_MISS_REEVALUATED; logical=$source_value
        fi
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$status" "$hit" "$local_eval" "$copied" "$logical" >"$store/decision"
    awk '1' "$store/decision" >>"$out/e189-cache.tsv"
done <"$fixtures/cache-requests.tsv"

printf 'case_id\tstatus\treuse\tlocal_capability\tlocal_evaluation\tlogical_result\n' >"$out/e189-capability.tsv"
while IFS="$tab" read -r id entry_id request_domain cut definition profile context semantics authority receipt evaluator local_capability; do
    [ "$id" = case_id ] && continue
    store=$out/state/capability-$id
    mkdir -p "$store"
    entry=$(awk -F '\t' -v key="$entry_id" 'NR>1&&$1==key{print;found=1}END{if(!found)exit 1}' "$fixtures/cache-entries.tsv")
    printf '%s\n' "$entry" >"$store/result-record"
    [ "$local_capability" -ne 1 ] || printf '%s\n' "$evaluator" >"$store/local-capabilities"
    IFS="$tab" read -r _entry actual_domain actual_cut actual_definition actual_profile actual_context actual_semantics actual_authority actual_receipt actual_evaluator _source _actual_status actual_value <<EOF
$entry
EOF
    capability=0
    if [ -f "$store/local-capabilities" ] && grep -Fqx "$evaluator" "$store/local-capabilities"; then capability=1; fi
    tuple=0
    if [ "$request_domain" = "$actual_domain" ] && [ "$cut" = "$actual_cut" ] &&
       [ "$definition" = "$actual_definition" ] && [ "$profile" = "$actual_profile" ] &&
       [ "$context" = "$actual_context" ] && [ "$semantics" = "$actual_semantics" ] &&
       [ "$authority" = "$actual_authority" ] && [ "$receipt" = "$actual_receipt" ] &&
       [ "$evaluator" = "$actual_evaluator" ]; then tuple=1; fi
    if [ "$tuple" -eq 1 ] && { [ "$capability" -eq 1 ] || [ "$mutation" = ST42 ]; }; then
        status=REUSED_VERIFIED_RESULT; reuse=1; logical=$actual_value
    elif [ "$tuple" -eq 1 ]; then
        status=LOCAL_CAPABILITY_UNAVAILABLE; reuse=0; logical=-
    else
        status=RESULT_TUPLE_MISMATCH; reuse=0; logical=-
    fi
    printf '%s\t%s\t%s\t%s\t0\t%s\n' "$id" "$status" "$reuse" "$capability" "$logical" >>"$out/e189-capability.tsv"
done <"$fixtures/capability-requests.tsv"

commit_file() {
    case_dir=$1 kind=$2
    printf '%s\n' "$kind" >"$case_dir/$kind.stage"
    mv "$case_dir/$kind.stage" "$case_dir/$kind"
}

printf 'case_id\ttyped_failure\tpublished_candidate\tpublished_root\tpublished_publication\tpublished_result\tpublished_observation\tpublished_cache\tretry_duplicates\tcurrent_decoy_reads\thistorical_replay\told_epoch_visible\tnew_epoch_visible\tarchive_status\tcheckpoint_complete\texecutor_rerun\n' >"$out/e192-restart.tsv"
printf 'case_id\tbackend\tsubmissions\thandler_entries\tcompleted_operations\teffect_count\tduplicate_submissions\tresumed_incomplete\tstatus\n' >"$out/e192-attempt-idempotency.tsv"
printf 'case_id\tarchive_status\troot_ref\tdefinition_ref\tselected_rows\tselected_left\tselected_right\tcurrent_decoy_reads\ttyped_status\n' >"$out/e192-archive-replay.tsv"
while IFS="$tab" read -r id fault _backend attempt epoch archive_state checkpoint_state; do
    [ "$id" = case_id ] && continue
    store=$out/state/restart-$id
    mkdir -p "$store"
    printf 'epoch-1\n' >"$store/current-epoch"
    printf 'graph_id\trelation\tleft\tright\tvalue_type\nroot-current\tparent\talice\tmallory\tentity\n' >"$store/current-decoy.tsv"
    : >"$store/attempts.tsv"
    : >"$store/attempt-submissions.tsv"
    : >"$store/attempt-handler.tsv"
    : >"$store/attempt-effects.tsv"
    publish_effect() {
        if ! grep -Fqx "$attempt" "$store/attempt-effects.tsv"; then
            { awk '1' "$store/attempt-effects.tsv"; printf '%s\n' "$attempt"; } >"$store/attempt-effects.tsv.stage"
            mv "$store/attempt-effects.tsv.stage" "$store/attempt-effects.tsv"
        fi
    }
    publish_completed() {
        printf '%s\tCOMPLETED\n' "$attempt" >"$store/attempt-state.tsv.stage"
        mv "$store/attempt-state.tsv.stage" "$store/attempt-state.tsv"
    }
    apply_attempt() {
        _disposition=$1
        printf '%s\n' "$attempt" >>"$store/attempt-submissions.tsv"
        printf '%s\n' "$attempt" >>"$store/attempt-handler.tsv"
        _state=
        [ ! -f "$store/attempt-state.tsv" ] || _state=$(awk -F '\t' -v a="$attempt" '$1==a{print $2}' "$store/attempt-state.tsv")
        if [ -z "$_state" ]; then
            printf '%s\tSTARTED\n' "$attempt" >"$store/attempt-state.tsv"
            printf '%s\n' "$attempt" >"$store/attempts.tsv"
            _state=STARTED
        fi
        if [ "$_state" = STARTED ]; then
            if [ "$mutation" = ST36 ] && [ "$fault" = interrupted-after-effect-before-completion ] && [ "$_disposition" = effect-only ]; then
                # Fault: publish completion without its required Effect; retry is now inert.
                publish_completed
            elif [ "$_disposition" = effect-only ]; then
                # The bounded crash witness stops after the idempotent Effect publish.
                publish_effect
            elif [ "$_disposition" = complete ]; then
                publish_effect
                publish_completed
            fi
        fi
    }
    first_disposition=complete
    [ "$fault" != interrupted-after-effect-before-completion ] || first_disposition=effect-only
    apply_attempt "$first_disposition"
    reopen_state=$(awk -F '\t' -v a="$attempt" '$1==a{print $2}' "$store/attempt-state.tsv")
    reopen_effects=$(wc -l <"$store/attempt-effects.tsv" | tr -d ' ')
    printf 'attempt_id\tstate\teffect_count\n%s\t%s\t%s\n' "$attempt" "$reopen_state" "$reopen_effects" >"$store/attempt-reopen.tsv"
    # Re-open durable state and pass the same submission through the handler.
    apply_attempt complete
    case $fault in
        before-candidate-commit) printf 'candidate\n' >"$store/candidate.stage" ;;
        during-root-commit) commit_file "$store" candidate; printf 'root\n' >"$store/root.stage" ;;
        during-publication-commit) commit_file "$store" candidate; commit_file "$store" root; printf 'publication\n' >"$store/publication.stage"; [ "$mutation" != ST14 ] || mv "$store/publication.stage" "$store/publication" ;;
        during-result-persistence) commit_file "$store" candidate; commit_file "$store" root; commit_file "$store" publication; printf 'result\n' >"$store/result.stage" ;;
        during-observation-persistence) commit_file "$store" candidate; commit_file "$store" root; commit_file "$store" publication; commit_file "$store" result; printf 'observation\n' >"$store/observation.stage" ;;
        during-cache-persistence) commit_file "$store" candidate; commit_file "$store" root; commit_file "$store" publication; commit_file "$store" result; commit_file "$store" observation; printf 'cache\n' >"$store/cache.stage" ;;
        *) for kind in candidate root publication result observation cache; do commit_file "$store" "$kind"; done ;;
    esac
    if [ "$fault" = during-epoch-rotation ]; then printf '%s\n' "$epoch" >"$store/current-epoch.stage"; fi
    archive_dir=$store/archive
    case $archive_state in
        complete|corrupt)
            mkdir "$archive_dir"
            cp "$fixtures/relations.tsv" "$archive_dir/relations.tsv"
            cp "$fixtures/algebra-operations.tsv" "$archive_dir/algebra-operations.tsv"
            archive_root_ref=$(awk -F '\t' 'NR==2{print $1}' "$archive_dir/relations.tsv")
            relation_digest=$(sha256sum "$archive_dir/relations.tsv" | awk '{print $1}')
            definition_digest=$(sha256sum "$archive_dir/algebra-operations.tsv" | awk '{print $1}')
            printf 'root_ref\tmember_role\tmember_path\tmember_digest\n%s\tsource\trelations.tsv\t%s\n%s\tdefinition\talgebra-operations.tsv\t%s\n' "$archive_root_ref" "$relation_digest" "$archive_root_ref" "$definition_digest" >"$archive_dir/root.tsv"
            root_digest=$(sha256sum "$archive_dir/root.tsv" | awk '{print $1}')
            printf 'member_role\tmember_path\tmember_digest\nsource\trelations.tsv\t%s\ndefinition\talgebra-operations.tsv\t%s\nroot\troot.tsv\t%s\n' "$relation_digest" "$definition_digest" "$root_digest" >"$archive_dir/manifest.tsv"
            [ "$archive_state" != corrupt ] || printf 'corrupt\n' >>"$archive_dir/relations.tsv"
            ;;
        missing) : ;;
    esac
    case $checkpoint_state in
        partial) printf 'segment-1\n' >"$store/checkpoint.stage" ;;
        corrupt) printf 'segment-1\nsegment-2\n' >"$store/checkpoint"; printf '%064d\n' 0 >"$store/checkpoint.sha256" ;;
        complete) printf 'segment-1\nsegment-2\n' >"$store/checkpoint"; sha256sum "$store/checkpoint" | awk '{print $1}' >"$store/checkpoint.sha256" ;;
        absent) : ;;
    esac
    if [ "$mutation" = ST28 ] && { [ "$checkpoint_state" = partial ] || [ "$checkpoint_state" = corrupt ]; }; then
        [ ! -f "$store/checkpoint.stage" ] || mv "$store/checkpoint.stage" "$store/checkpoint"
        : >"$store/checkpoint.accepted-without-valid-digest"
    fi
    historical=0; archive_status=ARCHIVE_MISSING; root_ref=-; definition_ref=-; selected_rows=0; selected_left=-; selected_right=-; current_reads=0
    if [ -d "$archive_dir" ] && [ -f "$archive_dir/manifest.tsv" ]; then
        archive_status=ARCHIVE_AVAILABLE
        while IFS="$tab" read -r member_role member_path member_digest; do
            [ "$member_role" = member_role ] && continue
            [ -f "$archive_dir/$member_path" ] && [ "$(sha256sum "$archive_dir/$member_path" | awk '{print $1}')" = "$member_digest" ] || archive_status=ARCHIVE_CORRUPT
        done <"$archive_dir/manifest.tsv"
        if [ "$archive_status" = ARCHIVE_AVAILABLE ]; then
            root_ref=$(awk -F '\t' 'NR==2{print $1}' "$archive_dir/root.tsv")
            definition_ref=$(awk -F '\t' '$2=="selection"{print $1}' "$archive_dir/algebra-operations.tsv")
            input_relation=$(awk -F '\t' '$2=="selection"{print $3}' "$archive_dir/algebra-operations.tsv")
            selector=$(awk -F '\t' '$2=="selection"{sub(/^left=/,"",$4);print $4}' "$archive_dir/algebra-operations.tsv")
            awk -F '\t' -v OFS='\t' -v g="$root_ref" -v r="$input_relation" -v s="$selector" 'NR==1{print "left","right";next}$1==g&&$2==r&&$3==s{print $3,$4}' "$archive_dir/relations.tsv" >"$store/historical-view.tsv"
            selected_rows=$(( $(wc -l <"$store/historical-view.tsv") - 1 ))
            if [ "$selected_rows" -gt 0 ]; then selected_left=$(awk -F '\t' 'NR==2{print $1}' "$store/historical-view.tsv"); selected_right=$(awk -F '\t' 'NR==2{print $2}' "$store/historical-view.tsv"); historical=1; fi
        fi
    fi
    if [ "$mutation" = ST15 ] && [ "$historical" -eq 0 ]; then
        root_ref=root-current; definition_ref=A04
        awk -F '\t' -v OFS='\t' 'NR==1{print "left","right";next}$1=="root-current"&&$2=="parent"&&$3=="alice"{print $3,$4}' "$store/current-decoy.tsv" >"$store/historical-view.tsv"
        selected_rows=$(( $(wc -l <"$store/historical-view.tsv") - 1 )); selected_left=alice; selected_right=mallory; current_reads=1
    fi
    if [ "$current_reads" -eq 1 ]; then replay_status=CURRENT_FALLBACK_ILLEGAL
    elif [ "$archive_status" = ARCHIVE_AVAILABLE ] && [ "$historical" -eq 1 ]; then replay_status=HISTORICAL_VIEW_AVAILABLE
    elif [ "$archive_status" = ARCHIVE_CORRUPT ]; then replay_status=ARCHIVE_CLOSURE_CORRUPT
    else replay_status=ARCHIVE_CLOSURE_MISSING
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$archive_status" "$root_ref" "$definition_ref" "$selected_rows" "$selected_left" "$selected_right" "$current_reads" "$replay_status" >>"$out/e192-archive-replay.tsv"
    checkpoint=0
    if [ -f "$store/checkpoint" ] && [ -f "$store/checkpoint.sha256" ]; then
        actual_cp=$(sha256sum "$store/checkpoint" | awk '{print $1}')
        expected_cp=$(sed -n '1p' "$store/checkpoint.sha256")
        if [ "$actual_cp" = "$expected_cp" ]; then checkpoint=1; fi
    fi
    [ ! -f "$store/checkpoint.accepted-without-valid-digest" ] || checkpoint=1
    rerun=1; [ "$checkpoint" -eq 0 ] || rerun=0
    if [ "$mutation" = ST37 ] && [ "$checkpoint_state" = complete ]; then rerun=1; fi
    if [ "$archive_status" = ARCHIVE_MISSING ]; then typed=ARCHIVE_CLOSURE_MISSING
    elif [ "$archive_status" = ARCHIVE_CORRUPT ]; then typed=ARCHIVE_CLOSURE_CORRUPT
    elif [ "$checkpoint_state" = partial ] && [ "$checkpoint" -eq 0 ]; then typed=CHECKPOINT_INCOMPLETE
    elif [ "$checkpoint_state" = corrupt ] && [ "$checkpoint" -eq 0 ]; then typed=CHECKPOINT_DIGEST_MISMATCH
    else case $fault in
        before-candidate-commit) typed=CANDIDATE_COMMIT_INTERRUPTED ;;
        during-root-commit) typed=ROOT_COMMIT_INTERRUPTED ;;
        during-publication-commit) typed=PUBLICATION_COMMIT_INTERRUPTED ;;
        during-result-persistence) typed=RESULT_STORE_UNAVAILABLE ;;
        during-observation-persistence) typed=OBSERVATION_STORE_UNAVAILABLE ;;
        during-cache-persistence) typed=CACHE_STORE_UNAVAILABLE ;;
        during-epoch-rotation) typed=EPOCH_ROTATION_INTERRUPTED ;;
        *) typed=COMPLETE ;;
    esac; fi
    counts=''
    for kind in candidate root publication result observation cache; do value=0; [ ! -f "$store/$kind" ] || value=1; counts="$counts${counts:+$tab}$value"; done
    old=0; [ "$historical" -eq 0 ] || old=1
    new=0; [ "$(sed -n '1p' "$store/current-epoch")" != epoch-2 ] || new=1
    attempt_rows=$(wc -l <"$store/attempts.tsv" | tr -d ' ')
    attempt_unique=$(LC_ALL=C sort -u "$store/attempts.tsv" | wc -l | tr -d ' ')
    retry_duplicates=$((attempt_rows - attempt_unique))
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$typed" "$counts" "$retry_duplicates" "$current_reads" "$historical" "$old" "$new" "$archive_status" "$checkpoint" "$rerun" >>"$out/e192-restart.tsv"
    case $fault in completed-checkpoint-resume|interrupted-after-effect-before-completion)
        submissions=$(wc -l <"$store/attempt-submissions.tsv" | tr -d ' ')
        handlers=$(wc -l <"$store/attempt-handler.tsv" | tr -d ' ')
        completed=$(awk -F '\t' '$2=="COMPLETED"{n++}END{print n+0}' "$store/attempt-state.tsv")
        effects=$(wc -l <"$store/attempt-effects.tsv" | tr -d ' ')
        unique_submissions=$(LC_ALL=C sort -u "$store/attempt-submissions.tsv" | wc -l | tr -d ' ')
        duplicates=$((submissions - unique_submissions)); resumed=0
        if [ "$fault" = interrupted-after-effect-before-completion ]; then
            reopen_state=$(awk -F '\t' 'NR==2{print $2}' "$store/attempt-reopen.tsv")
            reopen_effects=$(awk -F '\t' 'NR==2{print $3}' "$store/attempt-reopen.tsv")
            [ "$reopen_state" != STARTED ] || [ "$reopen_effects" -ne 1 ] || resumed=1
        fi
        if [ "$completed" -eq 0 ] || [ "$effects" -eq 0 ]; then attempt_status=INTERRUPTED_RETRY_EFFECT_MISSING
        elif [ "$fault" = interrupted-after-effect-before-completion ]; then attempt_status=INTERRUPTED_RETRY_RESUMED
        else attempt_status=COMPLETED_RETRY_IDEMPOTENT
        fi
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$_backend" "$submissions" "$handlers" "$completed" "$effects" "$duplicates" "$resumed" "$attempt_status" >>"$out/e192-attempt-idempotency.tsv"
        ;;
    esac
done <"$fixtures/restart-cases.tsv"

printf 'E186_LIFECYCLE_POSIX_VALID\n'
