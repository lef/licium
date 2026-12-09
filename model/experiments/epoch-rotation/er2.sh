#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

fail()
{
    echo "er2: $1" >&2
    exit 1
}

token()
{
    case ${1-} in
        ''|*[!A-Za-z0-9._:@-]*) fail invalid-token ;;
    esac
}

sql()
{
    database=$1
    statement=$2
    {
        echo '.timeout 5000'
        echo 'PRAGMA foreign_keys=ON;'
        echo "$statement"
    } | sqlite3 -batch -bail -noheader -tabs "$database"
}

setup_repository()
{
    work=$1
    database=$work/repository.sqlite
    test ! -e "$database" || fail repository-exists
    sqlite3 -batch -bail "$database" <<'SQL'
PRAGMA foreign_keys=ON;
CREATE TABLE root(root_id TEXT PRIMARY KEY) WITHOUT ROWID;
CREATE TABLE root_fact(
    root_id TEXT NOT NULL REFERENCES root(root_id),
    kind TEXT NOT NULL CHECK(kind IN ('bare','occurrence')),
    occurrence TEXT NOT NULL,
    subject TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY(root_id,kind,occurrence,subject,value)
) WITHOUT ROWID;
CREATE TABLE current_root(singleton INTEGER PRIMARY KEY CHECK(singleton=1),root_id TEXT NOT NULL REFERENCES root(root_id));
CREATE TABLE prepared_operation(
    operation_id TEXT PRIMARY KEY,
    source_epoch TEXT NOT NULL,
    base_root TEXT NOT NULL,
    effect_kind TEXT NOT NULL,
    occurrence TEXT NOT NULL,
    subject TEXT NOT NULL,
    predicate TEXT NOT NULL,
    value TEXT NOT NULL,
    cardinality TEXT NOT NULL
) WITHOUT ROWID;
CREATE TABLE operation_result(
    operation_id TEXT PRIMARY KEY REFERENCES prepared_operation(operation_id),
    source_epoch TEXT NOT NULL,
    base_root TEXT NOT NULL,
    target_epoch TEXT NOT NULL,
    result TEXT NOT NULL,
    result_root TEXT NOT NULL
) WITHOUT ROWID;
CREATE TABLE diagnostic(
    root_id TEXT NOT NULL,
    subject TEXT NOT NULL,
    predicate TEXT NOT NULL,
    candidate_count INTEGER NOT NULL,
    candidates TEXT NOT NULL,
    reason TEXT NOT NULL,
    PRIMARY KEY(root_id,subject,predicate)
) WITHOUT ROWID;
CREATE TABLE publication_event(
    sequence INTEGER PRIMARY KEY AUTOINCREMENT,
    operation_id TEXT NOT NULL UNIQUE,
    expected_root TEXT NOT NULL,
    new_root TEXT NOT NULL,
    result TEXT NOT NULL
);
BEGIN;
INSERT INTO root VALUES ('r-genesis-2');
INSERT INTO root_fact VALUES ('r-genesis-2','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-genesis-2','occurrence','occ-email','alice','email:alice@example.test');
INSERT INTO root_fact VALUES ('r-genesis-2','occurrence','occ-role','alice','role:operator');
INSERT INTO root_fact VALUES ('r-genesis-2','occurrence','occ-status-suspended','alice','operational-status:suspended');
INSERT INTO current_root VALUES (1,'r-genesis-2');
INSERT INTO prepared_operation VALUES ('op-late-add','epoch-1','r-cut','add','occ-dept','alice','department','department:security','many');
INSERT INTO prepared_operation VALUES ('op-late-status','epoch-1','r-cut','add','occ-status-active','alice','operational-status','operational-status:active','one');
COMMIT;
SQL
}

apply_operation()
{
    work=$1
    operation_id=$2
    token "$operation_id"
    database=$work/repository.sqlite
    test -f "$database" || fail repository-missing

    existing=$(sql "$database" "SELECT result || char(9) || result_root FROM operation_result WHERE operation_id='$operation_id';")
    if test -n "$existing"
    then
        result_root=$(printf '%s\n' "$existing" | awk -F '\t' '{print $2}')
        printf 'already-applied\t%s\n' "$result_root"
        return
    fi

    case $operation_id in
        op-late-add)
            new_root=r-er2-rebased
            result=rebased
            ;;
        op-late-status)
            new_root=r-er2-conflict
            result=conflict
            ;;
        *) fail unknown-operation ;;
    esac

    expected_root=$(sql "$database" 'SELECT root_id FROM current_root WHERE singleton=1;')
    row=$(sql "$database" "SELECT effect_kind,occurrence,subject,predicate,value,source_epoch,base_root FROM prepared_operation WHERE operation_id='$operation_id';")
    test -n "$row" || fail operation-not-prepared
    effect_kind=$(printf '%s\n' "$row" | awk -F '\t' '{print $1}')
    occurrence=$(printf '%s\n' "$row" | awk -F '\t' '{print $2}')
    subject=$(printf '%s\n' "$row" | awk -F '\t' '{print $3}')
    value=$(printf '%s\n' "$row" | awk -F '\t' '{print $5}')
    source_epoch=$(printf '%s\n' "$row" | awk -F '\t' '{print $6}')
    base_root=$(printf '%s\n' "$row" | awk -F '\t' '{print $7}')
    test "$effect_kind" = add || fail unsupported-effect

    diagnostic_sql=
    if test "$result" = conflict
    then
        diagnostic_sql="INSERT INTO diagnostic VALUES ('$new_root','alice','operational-status',2,'active|suspended','unresolved-operation-conflict');"
    fi

    sql "$database" "BEGIN IMMEDIATE;
INSERT INTO root VALUES ('$new_root');
INSERT INTO root_fact SELECT '$new_root',kind,occurrence,subject,value FROM root_fact WHERE root_id='$expected_root';
INSERT INTO root_fact VALUES ('$new_root','occurrence','$occurrence','$subject','$value');
$diagnostic_sql
UPDATE current_root SET root_id='$new_root' WHERE singleton=1 AND root_id='$expected_root';
INSERT INTO operation_result VALUES ('$operation_id','$source_epoch','$base_root','epoch-2','$result','$new_root');
INSERT INTO publication_event(operation_id,expected_root,new_root,result) VALUES ('$operation_id','$expected_root','$new_root','$result');
COMMIT;"
    printf '%s\t%s\n' "$result" "$new_root"
}

report_repository()
{
    work=$1
    database=$work/repository.sqlite
    test -f "$database" || fail repository-missing
    sql "$database" "SELECT kind,occurrence,subject,value FROM root_fact WHERE root_id=(SELECT root_id FROM current_root WHERE singleton=1) ORDER BY kind,occurrence,subject,value;" >"$work/actual-current-view.tsv"
    sql "$database" "SELECT subject,predicate,candidate_count,candidates,reason FROM diagnostic WHERE root_id=(SELECT root_id FROM current_root WHERE singleton=1) ORDER BY subject,predicate;" >"$work/actual-diagnostics.tsv"
    sql "$database" "SELECT operation_id,source_epoch,base_root,target_epoch,result,result_root FROM operation_result ORDER BY operation_id;" >"$work/actual-audit.tsv"
}

run_mutation()
{
    mode=$1
    work=$2
    setup_repository "$work"
    database=$work/repository.sqlite
    case $mode in
        drop-late)
            apply_operation "$work" op-late-add >/dev/null
            processed=$(sql "$database" 'SELECT COUNT(*) FROM operation_result;')
            prepared=$(sql "$database" 'SELECT COUNT(*) FROM prepared_operation;')
            test "$processed" -eq "$prepared" || fail late-operation-lost
            ;;
        phantom-success)
            sql "$database" "INSERT INTO operation_result VALUES ('op-late-add','epoch-1','r-cut','epoch-2','rebased','r-genesis-2');"
            effect_count=$(sql "$database" "SELECT COUNT(*) FROM root_fact WHERE root_id='r-genesis-2' AND occurrence='occ-dept';")
            test "$effect_count" -eq 1 || fail phantom-success
            ;;
        lww)
            apply_operation "$work" op-late-status >/dev/null
            sql "$database" "DELETE FROM root_fact WHERE root_id='r-er2-conflict' AND occurrence='occ-status-suspended';"
            candidate_count=$(sql "$database" "SELECT COUNT(*) FROM root_fact WHERE root_id='r-er2-conflict' AND value LIKE 'operational-status:%';")
            test "$candidate_count" -eq 2 || fail conflict-hidden
            ;;
        collapse-provenance)
            sql "$database" "UPDATE prepared_operation SET source_epoch='epoch-2',base_root='r-genesis-2';"
            provenance_count=$(sql "$database" "SELECT COUNT(*) FROM prepared_operation WHERE source_epoch='epoch-1' AND base_root='r-cut';")
            test "$provenance_count" -eq 2 || fail operation-provenance-lost
            ;;
        unrecorded-head)
            sql "$database" "BEGIN; INSERT INTO root VALUES ('r-unrecorded'); INSERT INTO root_fact SELECT 'r-unrecorded',kind,occurrence,subject,value FROM root_fact WHERE root_id='r-genesis-2'; UPDATE current_root SET root_id='r-unrecorded'; COMMIT;"
            event_count=$(sql "$database" "SELECT COUNT(*) FROM publication_event WHERE new_root='r-unrecorded';")
            test "$event_count" -eq 1 || fail unrecorded-head-selection
            ;;
        *) fail unknown-mutation ;;
    esac
    fail mutation-not-detected
}

test "$#" -ge 2 || fail usage
operation=$1
shift
case $operation in
    setup)
        test "$#" -eq 1 || fail usage
        setup_repository "$1"
        ;;
    apply)
        test "$#" -eq 2 || fail usage
        apply_operation "$1" "$2"
        ;;
    report)
        test "$#" -eq 1 || fail usage
        report_repository "$1"
        ;;
    scenario)
        test "$#" -eq 2 || fail usage
        run_mutation "$1" "$2"
        ;;
    *) fail unknown-operation ;;
esac
