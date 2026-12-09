#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

fail()
{
    echo "er1: $1" >&2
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

init_epoch()
{
    database=$1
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
SQL
}

resolve_root()
{
    database=$1
    root_id=$2
    sql "$database" "SELECT kind,occurrence,subject,value FROM root_fact WHERE root_id='$root_id' ORDER BY kind,occurrence,subject,value;"
}

record_event()
{
    action=$1
    epoch=$2
    detail=$3
    sql "$control" "INSERT INTO audit_event(action,epoch_id,detail) VALUES ('$action','$epoch','$detail');"
}

test "$#" -eq 2 || fail usage
mode=$1
work=$2

case $mode in
    normal|missing-checkpoint|manifest-mismatch|release-before-receipt|foreign-reference|incomplete-genesis|hidden-old-open|release-archive) ;;
    *) fail unknown-mode ;;
esac

repository=$work/repository
active=$repository/active
archive=$repository/archive
mkdir -p "$active" "$archive/epoch-1"
control=$repository/control.sqlite
epoch1=$active/epoch-1.sqlite
epoch2=$active/epoch-2.sqlite
archive1=$archive/epoch-1/epoch.sqlite
checkpoint=$work/checkpoint.tsv

sqlite3 -batch -bail "$control" <<'SQL'
CREATE TABLE audit_event(sequence INTEGER PRIMARY KEY AUTOINCREMENT,action TEXT NOT NULL,epoch_id TEXT NOT NULL,detail TEXT NOT NULL);
CREATE TABLE epoch_seal(epoch_id TEXT PRIMARY KEY,final_root TEXT NOT NULL,manifest_hash TEXT NOT NULL,object_count INTEGER NOT NULL,byte_count INTEGER NOT NULL,sealed_at TEXT NOT NULL);
CREATE TABLE archive_receipt(epoch_id TEXT PRIMARY KEY,manifest_hash TEXT NOT NULL,archive_location TEXT NOT NULL,verified_at TEXT NOT NULL);
CREATE TABLE continuation(previous_epoch TEXT PRIMARY KEY,previous_final_root TEXT NOT NULL,next_epoch TEXT UNIQUE NOT NULL,next_genesis_root TEXT NOT NULL);
CREATE TABLE replica_release(epoch_id TEXT PRIMARY KEY,manifest_hash TEXT NOT NULL,released_active_location TEXT NOT NULL,released_at TEXT NOT NULL);
SQL

init_epoch "$epoch1"
sql "$epoch1" "BEGIN;
INSERT INTO root VALUES ('r1'),('r-conflict-1'),('r-cut');
INSERT INTO root_fact VALUES ('r1','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-conflict-1','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-conflict-1','occurrence','occ-status-active','alice','operational-status:active');
INSERT INTO root_fact VALUES ('r-conflict-1','occurrence','occ-status-suspended','alice','operational-status:suspended');
INSERT INTO root_fact VALUES ('r-cut','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-cut','occurrence','occ-email','alice','email:alice@example.test');
INSERT INTO root_fact VALUES ('r-cut','occurrence','occ-role','alice','role:operator');
INSERT INTO current_root VALUES (1,'r-cut');
COMMIT;"

resolve_root "$epoch1" r-cut >"$work/actual-cut-view.tsv"
if test "$mode" = missing-checkpoint
then
    sql "$epoch1" "SELECT kind,occurrence,subject,value FROM root_fact WHERE root_id='r-cut' AND occurrence!='occ-role' ORDER BY kind,occurrence,subject,value;" >"$checkpoint"
else
    resolve_root "$epoch1" r-cut >"$checkpoint"
fi
if test "$mode" = foreign-reference
then
    printf 'foreign-ref\t-\tepoch-1\t%s\n' "$epoch1" >>"$checkpoint"
fi

expected_count=$(sql "$epoch1" "SELECT COUNT(*) FROM root_fact WHERE root_id='r-cut';")
checkpoint_count=$(awk -F '\t' '$1 == "bare" || $1 == "occurrence" { count++ } END { print count + 0 }' "$checkpoint")
test "$checkpoint_count" -eq "$expected_count" || fail checkpoint-incomplete
if awk -F '\t' 'NF != 4 || ($1 != "bare" && $1 != "occurrence") { bad=1 } END { exit !bad }' "$checkpoint"
then
    fail checkpoint-not-self-contained
fi
if grep -F "$epoch1" "$checkpoint" >/dev/null
then
    fail checkpoint-not-self-contained
fi

cp "$epoch1" "$archive1"
manifest_hash=$(sha256sum "$archive1" | awk '{print $1}')
object_count=$(sql "$epoch1" 'SELECT COUNT(*) FROM root_fact;')
byte_count=$(wc -c <"$archive1" | awk '{print $1}')
sql "$control" "INSERT INTO epoch_seal VALUES ('epoch-1','r-cut','$manifest_hash',$object_count,$byte_count,'t-seal-1');"
record_event seal epoch-1 r-cut

if test "$mode" = manifest-mismatch
then
    printf 'changed-after-seal' >>"$archive1"
fi
verified_hash=$(sha256sum "$archive1" | awk '{print $1}')
test "$verified_hash" = "$manifest_hash" || fail manifest-mismatch

release_active()
{
    target=$1
    case $target in
        "$archive"/*) fail canonical-archive-protected ;;
    esac
    receipt_count=$(sql "$control" "SELECT COUNT(*) FROM archive_receipt WHERE epoch_id='epoch-1' AND manifest_hash='$manifest_hash';")
    test "$receipt_count" -eq 1 || fail archive-receipt-required
    sha256sum "$archive1" | awk '{print $1}' >"$work/archive-hash-before"
    rm -f "$target"
    sql "$control" "INSERT INTO replica_release VALUES ('epoch-1','$manifest_hash','$target','t-release-1');"
    record_event replica-release epoch-1 verified
    sha256sum "$archive1" | awk '{print $1}' >"$work/archive-hash-after"
}

if test "$mode" = release-before-receipt
then
    release_active "$epoch1"
fi

sql "$control" "INSERT INTO archive_receipt VALUES ('epoch-1','$manifest_hash','$archive1','t-verified-1');"
record_event archive-receipt epoch-1 verified

init_epoch "$epoch2"
sql "$epoch2" "INSERT INTO root VALUES ('r-genesis-2');"
while IFS="$(printf '\t')" read -r kind occurrence subject value
do
    token "$kind"; token "$occurrence"; token "$subject"; token "$value"
    if test "$mode" = incomplete-genesis && test "$occurrence" = occ-role
    then
        continue
    fi
    sql "$epoch2" "INSERT INTO root_fact VALUES ('r-genesis-2','$kind','$occurrence','$subject','$value');"
done <"$checkpoint"

genesis_count=$(sql "$epoch2" "SELECT COUNT(*) FROM root_fact WHERE root_id='r-genesis-2';")
test "$genesis_count" -eq "$checkpoint_count" || fail genesis-incomplete
sql "$epoch2" "INSERT INTO current_root VALUES (1,'r-genesis-2');"
resolve_root "$epoch2" r-genesis-2 >"$work/genesis-view.tsv"
cmp "$work/actual-cut-view.tsv" "$work/genesis-view.tsv" || fail genesis-incomplete

sql "$control" "INSERT INTO continuation VALUES ('epoch-1','r-cut','epoch-2','r-genesis-2');"
record_event continuation epoch-1 epoch-2

sql "$epoch2" "BEGIN;
INSERT INTO root VALUES ('r-current-2');
INSERT INTO root_fact SELECT 'r-current-2',kind,occurrence,subject,value FROM root_fact WHERE root_id='r-genesis-2';
INSERT INTO root_fact VALUES ('r-current-2','occurrence','occ-dept','alice','department:security');
UPDATE current_root SET root_id='r-current-2' WHERE singleton=1;
COMMIT;"

if test "$mode" = release-archive
then
    release_active "$archive1"
else
    release_active "$epoch1"
fi

if test "$mode" = hidden-old-open
then
    printf '%s\n' "$epoch1" >"$work/access-log"
    fail old-epoch-accessed
fi

resolve_root "$epoch2" r-current-2 >"$work/actual-current-view.tsv"
sql "$control" "SELECT sequence,action,epoch_id,detail FROM audit_event ORDER BY sequence;" >"$work/actual-events.tsv"
printf 'epoch-1\t%s\t%s\t%s\n' "$manifest_hash" "$object_count" "$byte_count" >"$work/actual-manifest.tsv"

archive_match=0
if cmp "$work/archive-hash-before" "$work/archive-hash-after"
then
    archive_match=1
fi
{
    printf 'archive-byte-match\t%s\n' "$archive_match"
    printf 'archive-receipt-count\t%s\n' "$(sql "$control" "SELECT COUNT(*) FROM archive_receipt;")"
    printf 'continuation-count\t%s\n' "$(sql "$control" "SELECT COUNT(*) FROM continuation;")"
    if test -e "$epoch1"; then value=1; else value=0; fi
    printf 'epoch-1-active-present\t%s\n' "$value"
    if test -e "$archive1"; then value=1; else value=0; fi
    printf 'epoch-1-archive-present\t%s\n' "$value"
    if test -e "$epoch2"; then value=1; else value=0; fi
    printf 'epoch-2-active-present\t%s\n' "$value"
    printf 'release-count\t%s\n' "$(sql "$control" "SELECT COUNT(*) FROM replica_release;")"
} >"$work/actual-state.tsv"
