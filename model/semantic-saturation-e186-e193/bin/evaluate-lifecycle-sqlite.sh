#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: SQLite-backed Observation, cache, and restart lifecycle evaluator
# SPEC: specs/contract.md
# Description:SQLite-backed Observation, cache, and restart lifecycle evaluator
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
# size-exception: finite decision paths remain co-located for direct audit
set -eu

[ "$#" -eq 3 ] || { printf 'E186_LIFECYCLE_SQLITE_USAGE\n' >&2; exit 64; }
fixtures=$1
out=$2
mutation=$3
[ ! -e "$out" ] || { printf 'E186_LIFECYCLE_SQLITE_OUT_EXISTS\n' >&2; exit 73; }
mkdir -p "$out/state"
tab=$(printf '\t')
sql_quote() { printf '%s' "$1" | sed "s/'/''/g"; }

printf 'case_id\toutcome_returned\tcandidate_count\teligible_observation_count\ttriggering_identity_rows\tlater_selected_rows\tpersistence_attempts\trecursive_attempts\tstatus\n' >"$out/e187-observation.tsv"
while IFS="$tab" read -r id mode observation new_bytes existing_bytes available trigger_select later_select; do
    [ "$id" = case_id ] && continue
    if [ "$mutation" = ST01 ] && [ "$observation" = observation-3 ]; then available=1; fi
    if [ "$mutation" = ST02 ] && [ "$id" = O03 ]; then mode=return-only; fi
    db=$out/state/observation-$id.sqlite
    sqlite3 "$db" 'CREATE TABLE outcome(value TEXT); CREATE TABLE candidate(observation_id TEXT,bytes TEXT,PRIMARY KEY(observation_id,bytes)); CREATE TABLE attempt(kind TEXT); CREATE TABLE root_member(root_ref TEXT,member_kind TEXT,member_ref TEXT,bytes TEXT); CREATE TABLE root_parent(root_ref TEXT,parent_ref TEXT); CREATE TABLE definition(definition_ref TEXT,selector TEXT); CREATE TABLE identity_view(view_ref TEXT,observation_id TEXT,bytes TEXT);'
    sqlite3 "$db" "INSERT INTO outcome VALUES('OBJECT_IDENTITY_COLLISION');"
    if [ "$mode" != return-only ]; then
        sqlite3 "$db" "INSERT INTO attempt VALUES('persist');"
        if [ "$available" = 1 ]; then
            if [ "$existing_bytes" != - ]; then sqlite3 "$db" "BEGIN; INSERT OR IGNORE INTO candidate VALUES('$(sql_quote "$observation")','$(sql_quote "$existing_bytes")'); COMMIT;"; fi
            sqlite3 "$db" "BEGIN; INSERT OR IGNORE INTO candidate VALUES('$(sql_quote "$observation")','$(sql_quote "$new_bytes")'); COMMIT;"
            if [ "$mutation" = ST29 ] && [ "$existing_bytes" != - ]; then sqlite3 "$db" "BEGIN; DELETE FROM candidate; INSERT INTO candidate VALUES('$(sql_quote "$observation")','$(sql_quote "$new_bytes")'); COMMIT;"; fi
        elif [ "$mutation" = ST04 ]; then sqlite3 "$db" "INSERT INTO attempt VALUES('recursive');"; fi
    fi
    if [ "$mutation" = ST32 ] && [ "$available" = 0 ]; then sqlite3 "$db" 'DELETE FROM outcome;'; fi
    candidates=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM candidate')
    qid=$(sql_quote "$id")
    sqlite3 "$db" "INSERT INTO root_member SELECT 'audit-root-$qid','observation',observation_id,bytes FROM candidate; INSERT INTO root_member VALUES('trigger-root-$qid','identity-source','source-$qid','value-$qid'); INSERT INTO root_member VALUES('later-root-$qid','identity-source','source-$qid','value-$qid'); INSERT INTO definition VALUES('audit-definition-$qid','observation');"
    if [ "$trigger_select" = 1 ] || { [ "$mutation" = ST03 ] && [ "$candidates" -eq 1 ]; }; then
        sqlite3 "$db" "INSERT INTO root_parent VALUES('trigger-root-$qid','audit-root-$qid'); INSERT INTO definition VALUES('trigger-definition-$qid','observation');"
    fi
    if [ "$later_select" = 1 ] && [ "$mutation" != ST33 ]; then
        sqlite3 "$db" "INSERT INTO root_parent VALUES('later-root-$qid','audit-root-$qid'); INSERT INTO definition VALUES('later-definition-$qid','observation');"
    fi
    sqlite3 "$db" "
      INSERT INTO identity_view
      SELECT 'audit-view',m.member_ref,m.bytes
        FROM root_member m JOIN definition d ON d.definition_ref='audit-definition-$qid' AND d.selector=m.member_kind
       WHERE m.root_ref='audit-root-$qid';
      INSERT INTO identity_view
      SELECT 'triggering-view',m.member_ref,m.bytes
        FROM root_parent p JOIN root_member m ON m.root_ref=p.parent_ref
        JOIN definition d ON d.definition_ref='trigger-definition-$qid' AND d.selector=m.member_kind
       WHERE p.root_ref='trigger-root-$qid';
      INSERT INTO identity_view
      SELECT 'later-view',m.member_ref,m.bytes
        FROM root_parent p JOIN root_member m ON m.root_ref=p.parent_ref
        JOIN definition d ON d.definition_ref='later-definition-$qid' AND d.selector=m.member_kind
       WHERE p.root_ref='later-root-$qid';"
    eligible=$(sqlite3 -noheader "$db" "SELECT CASE count(*) WHEN 1 THEN 1 ELSE 0 END FROM identity_view WHERE view_ref='audit-view'")
    outcome=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM outcome')
    triggering=$(sqlite3 -noheader "$db" "SELECT count(*) FROM identity_view WHERE view_ref='triggering-view'")
    later=$(sqlite3 -noheader "$db" "SELECT count(*) FROM identity_view WHERE view_ref='later-view'")
    attempts=$(sqlite3 -noheader "$db" "SELECT count(*) FROM attempt WHERE kind='persist'")
    recursive=$(sqlite3 -noheader "$db" "SELECT count(*) FROM attempt WHERE kind='recursive'")
    if [ "$mode" = return-only ]; then status=OUTCOME_ONLY
    elif [ "$available" = 0 ]; then status=OBSERVATION_STORE_UNAVAILABLE
    elif [ "$candidates" -gt 1 ]; then status=AUDIT_VIEW_REPRESENTATION_COLLISION
    elif [ "$later" -gt 0 ]; then status=OBSERVATION_SELECTED
    else status=OBSERVATION_PERSISTED
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$outcome" "$candidates" "$eligible" "$triggering" "$later" "$attempts" "$recursive" "$status" >>"$out/e187-observation.tsv"
done <"$fixtures/observation-cases.tsv"

printf 'case_id\tstatus\tcache_hit\tlocal_evaluation\tcopied_foreign_result\tlogical_result\n' >"$out/e189-cache.tsv"
while IFS="$tab" read -r id request_mode entry_id cache_present request_domain cut definition profile context semantics authority receipt evaluator transport; do
    [ "$id" = case_id ] && continue
    db=$out/state/cache-$id.sqlite
    sqlite3 "$db" 'CREATE TABLE cache_entry(entry_id TEXT,authority_domain TEXT,knowledge_cut TEXT,definition_ref TEXT,profile_ref TEXT,context_ref TEXT,semantics_ref TEXT,authority_decision_ref TEXT,receipt_ref TEXT,evaluator_semantics TEXT,source_relation TEXT,result_status TEXT,result_value TEXT,storage_class TEXT); CREATE TABLE cache_history(entry_id TEXT,authority_domain TEXT,knowledge_cut TEXT,definition_ref TEXT,profile_ref TEXT,context_ref TEXT,semantics_ref TEXT,authority_decision_ref TEXT,receipt_ref TEXT,evaluator_semantics TEXT,source_relation TEXT,result_status TEXT,result_value TEXT,storage_class TEXT); CREATE TABLE source(source_relation TEXT PRIMARY KEY,result_status TEXT,result_value TEXT); CREATE TABLE decision(status TEXT,cache_hit INTEGER,local_evaluation INTEGER,copied_foreign_result INTEGER,logical_result TEXT);'
    awk -F '\t' 'NR>1{printf "INSERT INTO source VALUES(\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3}' "$fixtures/evaluation-sources.tsv" | sqlite3 "$db"
    entry=$(awk -F '\t' -v key="$entry_id" 'NR>1&&$1==key{print;found=1}END{if(!found)exit 1}' "$fixtures/cache-entries.tsv")
    IFS="$tab" read -r stored_id stored_domain stored_cut stored_definition stored_profile stored_context stored_semantics stored_authority stored_receipt stored_evaluator stored_source stored_status stored_value <<EOF
$entry
EOF
    eviction_case=0
    if [ "$cache_present" = 0 ] && [ "$entry_id" = cache-success ] && [ "$transport" = local ]; then eviction_case=1; fi
    if [ "$cache_present" = 1 ]; then
        sqlite3 "$db" "INSERT INTO cache_entry VALUES('$(sql_quote "$stored_id")','$(sql_quote "$stored_domain")','$(sql_quote "$stored_cut")','$(sql_quote "$stored_definition")','$(sql_quote "$stored_profile")','$(sql_quote "$stored_context")','$(sql_quote "$stored_semantics")','$(sql_quote "$stored_authority")','$(sql_quote "$stored_receipt")','$(sql_quote "$stored_evaluator")','$(sql_quote "$stored_source")','$(sql_quote "$stored_status")','$(sql_quote "$stored_value")','normal');"
    elif [ "$eviction_case" -eq 1 ]; then
        sqlite3 "$db" "BEGIN; INSERT INTO cache_entry VALUES('$(sql_quote "$stored_id")','$(sql_quote "$stored_domain")','$(sql_quote "$stored_cut")','$(sql_quote "$stored_definition")','$(sql_quote "$stored_profile")','$(sql_quote "$stored_context")','$(sql_quote "$stored_semantics")','$(sql_quote "$stored_authority")','$(sql_quote "$stored_receipt")','$(sql_quote "$stored_evaluator")','$(sql_quote "$stored_source")','$(sql_quote "$stored_status")','$(sql_quote "$stored_value")','normal'); INSERT INTO cache_history SELECT * FROM cache_entry; DELETE FROM cache_entry; COMMIT;"
    fi
    if [ "$mutation" = ST30 ] && [ "$eviction_case" -eq 1 ]; then
        sqlite3 "$db" "INSERT INTO cache_entry SELECT entry_id,authority_domain,knowledge_cut,definition_ref,profile_ref,context_ref,semantics_ref,authority_decision_ref,receipt_ref,evaluator_semantics,source_relation,result_status,result_value,'evicted-illegal' FROM cache_history;"
    fi
    if [ "$mutation" = ST19 ] && [ "$cache_present" = 0 ] && [ "$entry_id" = cache-collision ]; then
        sqlite3 "$db" "INSERT INTO cache_entry VALUES('$(sql_quote "$stored_id")','-','-','-','-','-','-','-','-','-','relation-collision','OBJECT_IDENTITY_COLLISION','-','unpinned-negative');"
    fi
    hit=0; local_eval=0; copied=0; logical=-
    stored_count=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM cache_entry')
    if [ "$transport" = foreign-evidence ]; then
        if [ "$mutation" = ST12 ]; then status=FOREIGN_RESULT_COPIED; copied=1; logical=$stored_value
        else
            source_row=$(sqlite3 -noheader -tabs "$db" "SELECT result_status,result_value FROM source WHERE source_relation='$(sql_quote "$stored_source")'")
            IFS="$tab" read -r source_status source_value <<EOF
$source_row
EOF
            local_eval=1; status=FOREIGN_EVIDENCE_REEVALUATED
            if [ "$source_status" = OBJECT_IDENTITY_COLLISION ]; then logical=OBJECT_IDENTITY_COLLISION; else logical=$source_value; fi
        fi
    elif [ "$stored_count" -gt 0 ]; then
        row=$(sqlite3 -noheader -tabs "$db" 'SELECT authority_domain,knowledge_cut,definition_ref,profile_ref,context_ref,semantics_ref,authority_decision_ref,receipt_ref,evaluator_semantics,source_relation,result_status,result_value,storage_class FROM cache_entry LIMIT 1')
        IFS="$tab" read -r actual_domain actual_cut actual_definition actual_profile actual_context actual_semantics actual_authority actual_receipt actual_evaluator _actual_source actual_status actual_value storage_class <<EOF
$row
EOF
        if [ "$storage_class" = unpinned-negative ] && [ "$mutation" = ST19 ]; then hit=1; status=VERIFIED_COLLISION_RESULT; logical=OBJECT_IDENTITY_COLLISION
        elif [ "$request_domain" != "$actual_domain" ]; then status=CACHE_DOMAIN_MISMATCH
        elif [ "$cut" != "$actual_cut" ] && ! { [ "$mutation" = ST08 ] && [ "$request_mode" = ambient-current ]; }; then status=CACHE_KNOWLEDGE_CUT_MISMATCH
        elif [ "$definition" != "$actual_definition" ]; then status=CACHE_DEFINITION_MISMATCH
        elif [ "$profile" != "$actual_profile" ]; then status=CACHE_PROFILE_MISMATCH
        elif [ "$context" != "$actual_context" ] && [ "$mutation" != ST09 ]; then status=CACHE_CONTEXT_MISMATCH
        elif [ "$semantics" != "$actual_semantics" ]; then status=CACHE_SEMANTICS_MISMATCH
        elif [ "$authority" != "$actual_authority" ]; then status=CACHE_AUTHORITY_DECISION_MISMATCH
        elif [ "$receipt" != "$actual_receipt" ]; then status=CACHE_RECEIPT_MISMATCH
        elif [ "$evaluator" != "$actual_evaluator" ]; then status=CACHE_EVALUATOR_SEMANTICS_MISMATCH
        else hit=1; if [ "$actual_status" = OBJECT_IDENTITY_COLLISION ]; then status=VERIFIED_COLLISION_RESULT; logical=OBJECT_IDENTITY_COLLISION; else status=VERIFIED_CACHE_HIT; logical=$actual_value; fi
        fi
    else
        source_row=$(sqlite3 -noheader -tabs "$db" "SELECT result_status,result_value FROM source WHERE source_relation='$(sql_quote "$stored_source")'")
        IFS="$tab" read -r source_status source_value <<EOF
$source_row
EOF
        local_eval=1
        if [ "$source_status" = OBJECT_IDENTITY_COLLISION ]; then status=COLLISION_RESULT_REEVALUATED; logical=OBJECT_IDENTITY_COLLISION; else status=CACHE_MISS_REEVALUATED; logical=$source_value; fi
    fi
    sqlite3 "$db" "INSERT INTO decision VALUES('$(sql_quote "$status")',$hit,$local_eval,$copied,'$(sql_quote "$logical")');"
    sqlite3 -noheader -tabs "$db" "SELECT '$(sql_quote "$id")',status,cache_hit,local_evaluation,copied_foreign_result,logical_result FROM decision" >>"$out/e189-cache.tsv"
done <"$fixtures/cache-requests.tsv"

printf 'case_id\tstatus\treuse\tlocal_capability\tlocal_evaluation\tlogical_result\n' >"$out/e189-capability.tsv"
while IFS="$tab" read -r id entry_id request_domain cut definition profile context semantics authority receipt evaluator local_capability; do
    [ "$id" = case_id ] && continue
    db=$out/state/capability-$id.sqlite
    sqlite3 "$db" 'CREATE TABLE result_record(entry_id TEXT,authority_domain TEXT,knowledge_cut TEXT,definition_ref TEXT,profile_ref TEXT,context_ref TEXT,semantics_ref TEXT,authority_decision_ref TEXT,receipt_ref TEXT,evaluator_semantics TEXT,source_relation TEXT,result_status TEXT,result_value TEXT); CREATE TABLE local_capability(evaluator_semantics TEXT PRIMARY KEY); CREATE TABLE decision(status TEXT,reuse INTEGER,local_capability INTEGER,local_evaluation INTEGER,logical_result TEXT);'
    entry=$(awk -F '\t' -v key="$entry_id" 'NR>1&&$1==key{print;found=1}END{if(!found)exit 1}' "$fixtures/cache-entries.tsv")
    IFS="$tab" read -r stored_id stored_domain stored_cut stored_definition stored_profile stored_context stored_semantics stored_authority stored_receipt stored_evaluator stored_source stored_status stored_value <<EOF
$entry
EOF
    sqlite3 "$db" "INSERT INTO result_record VALUES('$(sql_quote "$stored_id")','$(sql_quote "$stored_domain")','$(sql_quote "$stored_cut")','$(sql_quote "$stored_definition")','$(sql_quote "$stored_profile")','$(sql_quote "$stored_context")','$(sql_quote "$stored_semantics")','$(sql_quote "$stored_authority")','$(sql_quote "$stored_receipt")','$(sql_quote "$stored_evaluator")','$(sql_quote "$stored_source")','$(sql_quote "$stored_status")','$(sql_quote "$stored_value")');"
    [ "$local_capability" -ne 1 ] || sqlite3 "$db" "INSERT INTO local_capability VALUES('$(sql_quote "$evaluator")');"
    bypass=0; [ "$mutation" != ST42 ] || bypass=1
    sqlite3 "$db" "INSERT INTO decision SELECT CASE WHEN tuple_ok=1 AND (capability=1 OR $bypass=1) THEN 'REUSED_VERIFIED_RESULT' WHEN tuple_ok=1 THEN 'LOCAL_CAPABILITY_UNAVAILABLE' ELSE 'RESULT_TUPLE_MISMATCH' END, CASE WHEN tuple_ok=1 AND (capability=1 OR $bypass=1) THEN 1 ELSE 0 END, capability, 0, CASE WHEN tuple_ok=1 AND (capability=1 OR $bypass=1) THEN result_value ELSE '-' END FROM (SELECT result_value, CASE WHEN authority_domain='$(sql_quote "$request_domain")' AND knowledge_cut='$(sql_quote "$cut")' AND definition_ref='$(sql_quote "$definition")' AND profile_ref='$(sql_quote "$profile")' AND context_ref='$(sql_quote "$context")' AND semantics_ref='$(sql_quote "$semantics")' AND authority_decision_ref='$(sql_quote "$authority")' AND receipt_ref='$(sql_quote "$receipt")' AND evaluator_semantics='$(sql_quote "$evaluator")' THEN 1 ELSE 0 END tuple_ok, EXISTS(SELECT 1 FROM local_capability WHERE evaluator_semantics='$(sql_quote "$evaluator")') capability FROM result_record);"
    sqlite3 -noheader -tabs "$db" "SELECT '$(sql_quote "$id")',status,reuse,local_capability,local_evaluation,logical_result FROM decision" >>"$out/e189-capability.tsv"
done <"$fixtures/capability-requests.tsv"

sqlite_commit_artifact() { sqlite3 "$1" "BEGIN; INSERT OR REPLACE INTO artifact VALUES('$2','$2'); COMMIT;"; }
sqlite_rollback_artifact() { sqlite3 "$1" "BEGIN; INSERT OR REPLACE INTO artifact VALUES('$2','$2'); ROLLBACK;"; }

printf 'case_id\ttyped_failure\tpublished_candidate\tpublished_root\tpublished_publication\tpublished_result\tpublished_observation\tpublished_cache\tretry_duplicates\tcurrent_decoy_reads\thistorical_replay\told_epoch_visible\tnew_epoch_visible\tarchive_status\tcheckpoint_complete\texecutor_rerun\n' >"$out/e192-restart.tsv"
printf 'case_id\tbackend\tsubmissions\thandler_entries\tcompleted_operations\teffect_count\tduplicate_submissions\tresumed_incomplete\tstatus\n' >"$out/e192-attempt-idempotency.tsv"
printf 'case_id\tarchive_status\troot_ref\tdefinition_ref\tselected_rows\tselected_left\tselected_right\tcurrent_decoy_reads\ttyped_status\n' >"$out/e192-archive-replay.tsv"
sqlite_apply_attempt() {
    _db=$1 _attempt=$2 _disposition=$3 _fault=$4
    _qattempt=$(sql_quote "$_attempt")
    sqlite3 "$_db" "INSERT INTO attempt_submission(attempt_id) VALUES('$_qattempt'); INSERT INTO attempt_handler(attempt_id) VALUES('$_qattempt'); INSERT OR IGNORE INTO attempt VALUES('$_qattempt'); INSERT OR IGNORE INTO attempt_state VALUES('$_qattempt','STARTED');"
    _state=$(sqlite3 -noheader "$_db" "SELECT state FROM attempt_state WHERE attempt_id='$_qattempt'")
    if [ "$_state" = STARTED ]; then
        if [ "$mutation" = ST36 ] && [ "$_fault" = interrupted-after-effect-before-completion ] && [ "$_disposition" = effect-only ]; then
            sqlite3 "$_db" "BEGIN IMMEDIATE; UPDATE attempt_state SET state='COMPLETED' WHERE attempt_id='$_qattempt'; COMMIT;"
        elif [ "$_disposition" = effect-only ]; then
            sqlite3 "$_db" "BEGIN IMMEDIATE; INSERT OR IGNORE INTO attempt_effect VALUES('$_qattempt'); COMMIT;"
        elif [ "$_disposition" = complete ]; then
            sqlite3 "$_db" "BEGIN IMMEDIATE; INSERT OR IGNORE INTO attempt_effect VALUES('$_qattempt'); UPDATE attempt_state SET state='COMPLETED' WHERE attempt_id='$_qattempt'; COMMIT;"
        fi
    fi
}
while IFS="$tab" read -r id fault _backend attempt epoch archive_state checkpoint_state; do
    [ "$id" = case_id ] && continue
    db=$out/state/restart-$id.sqlite
    sqlite3 "$db" 'CREATE TABLE artifact(kind TEXT PRIMARY KEY,payload TEXT); CREATE TABLE epoch(name TEXT PRIMARY KEY,current INTEGER); CREATE TABLE archive_member(role TEXT PRIMARY KEY,path TEXT,bytes BLOB,digest TEXT); CREATE TABLE replay_relation(graph_id TEXT,relation TEXT,left_value TEXT,right_value TEXT,value_type TEXT); CREATE TABLE replay_operation(operation_id TEXT,primitive TEXT,input_relation TEXT,parameter TEXT,output_relation TEXT); CREATE TABLE historical_view(left_value TEXT,right_value TEXT); CREATE TABLE current_relation(graph_id TEXT,relation TEXT,left_value TEXT,right_value TEXT,value_type TEXT); CREATE TABLE checkpoint(payload TEXT,digest TEXT,override_complete INTEGER); CREATE TABLE access_log(kind TEXT); CREATE TABLE attempt(attempt_id TEXT PRIMARY KEY); CREATE TABLE attempt_state(attempt_id TEXT PRIMARY KEY,state TEXT); CREATE TABLE attempt_submission(sequence INTEGER PRIMARY KEY AUTOINCREMENT,attempt_id TEXT); CREATE TABLE attempt_handler(sequence INTEGER PRIMARY KEY AUTOINCREMENT,attempt_id TEXT); CREATE TABLE attempt_effect(attempt_id TEXT PRIMARY KEY); CREATE TABLE attempt_reopen(attempt_id TEXT PRIMARY KEY,state TEXT,effect_count INTEGER); INSERT INTO epoch VALUES("epoch-1",1); INSERT INTO current_relation VALUES("root-current","parent","alice","mallory","entity");'
    first_disposition=complete
    [ "$fault" != interrupted-after-effect-before-completion ] || first_disposition=effect-only
    sqlite_apply_attempt "$db" "$attempt" "$first_disposition" "$fault"
    qattempt=$(sql_quote "$attempt")
    sqlite3 "$db" "INSERT INTO attempt_reopen SELECT '$(sql_quote "$attempt")',state,(SELECT count(*) FROM attempt_effect WHERE attempt_id='$qattempt') FROM attempt_state WHERE attempt_id='$qattempt';"
    # Re-open the durable database and pass the same submission through the handler.
    sqlite_apply_attempt "$db" "$attempt" complete "$fault"
    case $fault in
        before-candidate-commit) sqlite_rollback_artifact "$db" candidate ;;
        during-root-commit) sqlite_commit_artifact "$db" candidate; sqlite_rollback_artifact "$db" root ;;
        during-publication-commit) sqlite_commit_artifact "$db" candidate; sqlite_commit_artifact "$db" root; if [ "$mutation" = ST14 ]; then sqlite_commit_artifact "$db" publication; else sqlite_rollback_artifact "$db" publication; fi ;;
        during-result-persistence) for kind in candidate root publication; do sqlite_commit_artifact "$db" "$kind"; done; sqlite_rollback_artifact "$db" result ;;
        during-observation-persistence) for kind in candidate root publication result; do sqlite_commit_artifact "$db" "$kind"; done; sqlite_rollback_artifact "$db" observation ;;
        during-cache-persistence) for kind in candidate root publication result observation; do sqlite_commit_artifact "$db" "$kind"; done; sqlite_rollback_artifact "$db" cache ;;
        *) for kind in candidate root publication result observation cache; do sqlite_commit_artifact "$db" "$kind"; done ;;
    esac
    if [ "$fault" = during-epoch-rotation ]; then sqlite3 "$db" "BEGIN; UPDATE epoch SET current=0; INSERT INTO epoch VALUES('$(sql_quote "$epoch")',1); ROLLBACK;"; fi
    relation_digest=$(sha256sum "$fixtures/relations.tsv" | awk '{print $1}')
    definition_digest=$(sha256sum "$fixtures/algebra-operations.tsv" | awk '{print $1}')
    archive_root_ref=$(awk -F '\t' 'NR==2{print $1}' "$fixtures/relations.tsv")
    root_file=$out/state/restart-$id-root.tsv
    printf 'root_ref\tmember_role\tmember_path\tmember_digest\n%s\tsource\trelations.tsv\t%s\n%s\tdefinition\talgebra-operations.tsv\t%s\n' "$archive_root_ref" "$relation_digest" "$archive_root_ref" "$definition_digest" >"$root_file"
    root_digest=$(sha256sum "$root_file" | awk '{print $1}')
    case $archive_state in
        complete|corrupt)
            sqlite3 "$db" "INSERT INTO archive_member VALUES('source','relations.tsv',readfile('$(sql_quote "$fixtures/relations.tsv")'),'$relation_digest'); INSERT INTO archive_member VALUES('definition','algebra-operations.tsv',readfile('$(sql_quote "$fixtures/algebra-operations.tsv")'),'$definition_digest'); INSERT INTO archive_member VALUES('root','root.tsv',readfile('$(sql_quote "$root_file")'),'$root_digest');"
            [ "$archive_state" != corrupt ] || sqlite3 "$db" "UPDATE archive_member SET bytes=bytes||X'00' WHERE role='source';"
            ;;
        missing) : ;;
    esac
    cp_payload='segment-1;segment-2'
    cp_digest=$(printf '%s\n' "$cp_payload" | sha256sum | awk '{print $1}')
    case $checkpoint_state in
        partial) sqlite3 "$db" "BEGIN; INSERT INTO checkpoint VALUES('segment-1','-',0); ROLLBACK;" ;;
        corrupt) sqlite3 "$db" "INSERT INTO checkpoint VALUES('$(sql_quote "$cp_payload")','0000000000000000000000000000000000000000000000000000000000000000',0);" ;;
        complete) sqlite3 "$db" "INSERT INTO checkpoint VALUES('$(sql_quote "$cp_payload")','$cp_digest',0);" ;;
        absent) : ;;
    esac
    if [ "$mutation" = ST28 ] && { [ "$checkpoint_state" = partial ] || [ "$checkpoint_state" = corrupt ]; }; then sqlite3 "$db" "DELETE FROM checkpoint; INSERT INTO checkpoint VALUES('segment-1','-',1);"; fi
    historical=0; archive_status=ARCHIVE_MISSING; root_ref=-; definition_ref=-; selected_rows=0; selected_left=-; selected_right=-; current_reads=0
    archive_count=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM archive_member')
    if [ "$archive_count" -gt 0 ]; then
        archive_status=ARCHIVE_AVAILABLE
        for role in source definition root; do
            replay_file=$out/state/replay-$id-$role.tsv
            sqlite3 -noheader "$db" "SELECT writefile('$(sql_quote "$replay_file")',bytes) FROM archive_member WHERE role='$role';" >/dev/null
            expected_member_digest=$(sqlite3 -noheader "$db" "SELECT digest FROM archive_member WHERE role='$role'")
            [ -f "$replay_file" ] && [ "$(sha256sum "$replay_file" | awk '{print $1}')" = "$expected_member_digest" ] || archive_status=ARCHIVE_CORRUPT
        done
        if [ "$archive_status" = ARCHIVE_AVAILABLE ]; then
            sqlite3 "$db" <<EOF
.mode tabs
.import --skip 1 '$(sql_quote "$out/state/replay-$id-source.tsv")' replay_relation
.import --skip 1 '$(sql_quote "$out/state/replay-$id-definition.tsv")' replay_operation
EOF
            root_ref=$(awk -F '\t' 'NR==2{print $1}' "$out/state/replay-$id-root.tsv")
            definition_ref=$(sqlite3 -noheader "$db" "SELECT operation_id FROM replay_operation WHERE primitive='selection'")
            sqlite3 "$db" "INSERT INTO historical_view SELECT r.left_value,r.right_value FROM replay_relation r JOIN replay_operation o ON o.operation_id='$(sql_quote "$definition_ref")' AND r.relation=o.input_relation WHERE r.graph_id='$(sql_quote "$root_ref")' AND o.parameter='left='||r.left_value;"
            selected_rows=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM historical_view')
            if [ "$selected_rows" -gt 0 ]; then selected_left=$(sqlite3 -noheader "$db" 'SELECT left_value FROM historical_view LIMIT 1'); selected_right=$(sqlite3 -noheader "$db" 'SELECT right_value FROM historical_view LIMIT 1'); historical=1; fi
        fi
    fi
    if [ "$mutation" = ST15 ] && [ "$historical" -eq 0 ]; then
        root_ref=root-current; definition_ref=A04
        sqlite3 "$db" "INSERT INTO historical_view SELECT left_value,right_value FROM current_relation WHERE graph_id='root-current' AND relation='parent' AND left_value='alice'; INSERT INTO access_log VALUES('current-decoy');"
        selected_rows=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM historical_view'); selected_left=alice; selected_right=mallory; current_reads=1
    fi
    if [ "$current_reads" -eq 1 ]; then replay_status=CURRENT_FALLBACK_ILLEGAL
    elif [ "$archive_status" = ARCHIVE_AVAILABLE ] && [ "$historical" -eq 1 ]; then replay_status=HISTORICAL_VIEW_AVAILABLE
    elif [ "$archive_status" = ARCHIVE_CORRUPT ]; then replay_status=ARCHIVE_CLOSURE_CORRUPT
    else replay_status=ARCHIVE_CLOSURE_MISSING
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$archive_status" "$root_ref" "$definition_ref" "$selected_rows" "$selected_left" "$selected_right" "$current_reads" "$replay_status" >>"$out/e192-archive-replay.tsv"
    checkpoint=0
    checkpoint_row=$(sqlite3 -noheader -tabs "$db" 'SELECT payload,digest,override_complete FROM checkpoint LIMIT 1')
    if [ -n "$checkpoint_row" ]; then
        IFS="$tab" read -r actual_cp expected_cp override <<EOF
$checkpoint_row
EOF
        digest=$(printf '%s\n' "$actual_cp" | sha256sum | awk '{print $1}')
        if { [ "$digest" = "$expected_cp" ] && [ "$actual_cp" = "$cp_payload" ]; } || [ "$override" = 1 ]; then checkpoint=1; fi
    fi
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
    counts=$(sqlite3 -noheader -tabs "$db" "SELECT count(*) FROM artifact WHERE kind='candidate'; SELECT count(*) FROM artifact WHERE kind='root'; SELECT count(*) FROM artifact WHERE kind='publication'; SELECT count(*) FROM artifact WHERE kind='result'; SELECT count(*) FROM artifact WHERE kind='observation'; SELECT count(*) FROM artifact WHERE kind='cache';" | paste -sd "$tab" -)
    old=0; [ "$historical" -eq 0 ] || old=1
    new=$(sqlite3 -noheader "$db" "SELECT count(*) FROM epoch WHERE name='epoch-2' AND current=1")
    attempt_rows=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM attempt')
    attempt_unique=$(sqlite3 -noheader "$db" 'SELECT count(DISTINCT attempt_id) FROM attempt')
    retry_duplicates=$((attempt_rows - attempt_unique))
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$typed" "$counts" "$retry_duplicates" "$current_reads" "$historical" "$old" "$new" "$archive_status" "$checkpoint" "$rerun" >>"$out/e192-restart.tsv"
    case $fault in completed-checkpoint-resume|interrupted-after-effect-before-completion)
        submissions=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM attempt_submission')
        handlers=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM attempt_handler')
        completed=$(sqlite3 -noheader "$db" "SELECT count(*) FROM attempt_state WHERE state='COMPLETED'")
        effects=$(sqlite3 -noheader "$db" 'SELECT count(*) FROM attempt_effect')
        unique_submissions=$(sqlite3 -noheader "$db" 'SELECT count(DISTINCT attempt_id) FROM attempt_submission')
        duplicates=$((submissions - unique_submissions)); resumed=0
        if [ "$fault" = interrupted-after-effect-before-completion ]; then
            resumed=$(sqlite3 -noheader "$db" "SELECT CASE WHEN state='STARTED' AND effect_count=1 THEN 1 ELSE 0 END FROM attempt_reopen WHERE attempt_id='$(sql_quote "$attempt")'")
        fi
        if [ "$completed" -eq 0 ] || [ "$effects" -eq 0 ]; then attempt_status=INTERRUPTED_RETRY_EFFECT_MISSING
        elif [ "$fault" = interrupted-after-effect-before-completion ]; then attempt_status=INTERRUPTED_RETRY_RESUMED
        else attempt_status=COMPLETED_RETRY_IDEMPOTENT
        fi
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$_backend" "$submissions" "$handlers" "$completed" "$effects" "$duplicates" "$resumed" "$attempt_status" >>"$out/e192-attempt-idempotency.tsv"
        ;;
    esac
done <"$fixtures/restart-cases.tsv"

printf 'E186_LIFECYCLE_SQLITE_VALID\n'
