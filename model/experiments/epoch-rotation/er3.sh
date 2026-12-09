#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

fail()
{
    echo "er3: $1" >&2
    exit 1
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
    kind TEXT NOT NULL,
    occurrence TEXT NOT NULL,
    subject TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY(root_id,kind,occurrence,subject,value)
) WITHOUT ROWID;
CREATE TABLE current_root(singleton INTEGER PRIMARY KEY CHECK(singleton=1),root_id TEXT NOT NULL REFERENCES root(root_id));
SQL
}

record_event()
{
    action=$1
    epoch=$2
    detail=$3
    sql "$control" "INSERT INTO audit_event(action,epoch_id,detail) VALUES ('$action','$epoch','$detail');"
}

resolve_root()
{
    database=$1
    root_id=$2
    sql "$database" "SELECT kind,occurrence,subject,value FROM root_fact WHERE root_id='$root_id' ORDER BY kind,occurrence,subject,value;"
}

test "$#" -eq 2 || fail usage
mode=$1
work=$2
case $mode in
    normal|wrong-archive|ignore-manifest|substitute-current|mutate-current|location-only) ;;
    *) fail unknown-mode ;;
esac

repository=$work/repository
active=$repository/active
archive=$repository/archive
restore=$work/restore
mkdir -p "$active" "$archive/epoch-1" "$restore"
epoch1=$active/epoch-1.sqlite
epoch2=$active/epoch-2.sqlite
archive1=$archive/epoch-1/epoch.sqlite
restore1=$restore/epoch-1.sqlite
control=$repository/control.sqlite

sqlite3 -batch -bail "$control" <<'SQL'
CREATE TABLE audit_event(sequence INTEGER PRIMARY KEY AUTOINCREMENT,action TEXT NOT NULL,epoch_id TEXT NOT NULL,detail TEXT NOT NULL);
CREATE TABLE epoch_seal(epoch_id TEXT PRIMARY KEY,final_root TEXT NOT NULL,manifest_hash TEXT NOT NULL);
CREATE TABLE archive_receipt(epoch_id TEXT PRIMARY KEY,manifest_hash TEXT NOT NULL,archive_location TEXT NOT NULL);
CREATE TABLE continuation(previous_epoch TEXT PRIMARY KEY,previous_final_root TEXT NOT NULL,next_epoch TEXT NOT NULL,next_genesis_root TEXT NOT NULL);
CREATE TABLE replica_release(epoch_id TEXT PRIMARY KEY,manifest_hash TEXT NOT NULL,released_location TEXT NOT NULL);
CREATE TABLE restore_event(restore_id TEXT PRIMARY KEY,epoch_id TEXT NOT NULL,manifest_hash TEXT NOT NULL,root_id TEXT NOT NULL,result TEXT NOT NULL);
SQL

init_epoch "$epoch1"
sql "$epoch1" "BEGIN;
INSERT INTO root VALUES ('r1'),('r-cut'),('r-conflict-1');
INSERT INTO root_fact VALUES ('r1','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-cut','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-cut','occurrence','occ-email','alice','email:alice@example.test');
INSERT INTO root_fact VALUES ('r-cut','occurrence','occ-role','alice','role:operator');
INSERT INTO root_fact VALUES ('r-conflict-1','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-conflict-1','occurrence','occ-status-active','alice','operational-status:active');
INSERT INTO root_fact VALUES ('r-conflict-1','occurrence','occ-status-suspended','alice','operational-status:suspended');
INSERT INTO current_root VALUES (1,'r-cut');
COMMIT;"

cp "$epoch1" "$archive1"
manifest_hash=$(sha256sum "$archive1" | awk '{print $1}')
sql "$control" "INSERT INTO epoch_seal VALUES ('epoch-1','r-cut','$manifest_hash');"
record_event seal epoch-1 r-cut
sql "$control" "INSERT INTO archive_receipt VALUES ('epoch-1','$manifest_hash','$archive1');"
record_event archive-receipt epoch-1 verified

init_epoch "$epoch2"
sql "$epoch2" "BEGIN;
INSERT INTO root VALUES ('r-er2-conflict'),('r-er2-after-restore');
INSERT INTO root_fact VALUES ('r-er2-conflict','bare','-','alice','locale:ja');
INSERT INTO root_fact VALUES ('r-er2-conflict','occurrence','occ-dept','alice','department:security');
INSERT INTO root_fact VALUES ('r-er2-conflict','occurrence','occ-email','alice','email:alice@example.test');
INSERT INTO root_fact VALUES ('r-er2-conflict','occurrence','occ-role','alice','role:operator');
INSERT INTO root_fact VALUES ('r-er2-conflict','occurrence','occ-status-active','alice','operational-status:active');
INSERT INTO root_fact VALUES ('r-er2-conflict','occurrence','occ-status-suspended','alice','operational-status:suspended');
INSERT INTO root_fact SELECT 'r-er2-after-restore',kind,occurrence,subject,value FROM root_fact WHERE root_id='r-er2-conflict';
INSERT INTO root_fact VALUES ('r-er2-after-restore','occurrence','occ-after-restore','alice','audit:continued');
INSERT INTO current_root VALUES (1,'r-er2-after-restore');
COMMIT;"
sql "$control" "INSERT INTO continuation VALUES ('epoch-1','r-cut','epoch-2','r-er2-conflict');"
record_event continuation epoch-1 epoch-2

verified_hash=$(sha256sum "$archive1" | awk '{print $1}')
test "$verified_hash" = "$manifest_hash" || fail restore-integrity-failed
rm -f "$epoch1"
sql "$control" "INSERT INTO replica_release VALUES ('epoch-1','$manifest_hash','$epoch1');"
record_event replica-release epoch-1 verified

sql "$epoch2" "SELECT root_id FROM current_root WHERE singleton=1;" >"$work/current-before-restore"

case $mode in
    wrong-archive)
        cp "$epoch2" "$restore1"
        candidate_hash=$(sha256sum "$restore1" | awk '{print $1}')
        test "$candidate_hash" = "$manifest_hash" || fail epoch-manifest-mismatch
        ;;
    ignore-manifest)
        cp "$archive1" "$restore1"
        printf 'corrupt-restore' >>"$restore1"
        candidate_hash=$(sha256sum "$restore1" | awk '{print $1}')
        test "$candidate_hash" = "$manifest_hash" || fail restore-integrity-failed
        ;;
    substitute-current)
        mv "$archive1" "$archive1.missing"
        if test ! -f "$archive1"
        then
            resolve_root "$epoch2" r-er2-conflict >/dev/null
            fail historical-substitution
        fi
        ;;
    location-only)
        sql "$control" "UPDATE archive_receipt SET manifest_hash='' WHERE epoch_id='epoch-1';"
        receipt_hash=$(sql "$control" "SELECT manifest_hash FROM archive_receipt WHERE epoch_id='epoch-1';")
        test -n "$receipt_hash" || fail archive-closure-unproven
        ;;
esac

cp "$archive1" "$restore1"
candidate_hash=$(sha256sum "$restore1" | awk '{print $1}')
test "$candidate_hash" = "$manifest_hash" || fail restore-integrity-failed

resolve_root "$restore1" r1 >"$work/actual-r1-view.tsv"
resolve_root "$restore1" r-cut >"$work/actual-cut-view.tsv"
resolve_root "$restore1" r-conflict-1 >"$work/actual-conflict-view.tsv"

for pair in 'restore-1:r1' 'restore-2:r-cut' 'restore-3:r-conflict-1'
do
    restore_id=${pair%%:*}
    root_id=${pair#*:}
    sql "$control" "INSERT INTO restore_event VALUES ('$restore_id','epoch-1','$manifest_hash','$root_id','restored');"
    record_event restore epoch-1 "$root_id"
done

if test "$mode" = mutate-current
then
    sql "$epoch2" "UPDATE current_root SET root_id='r-er2-conflict' WHERE singleton=1;"
fi
sql "$epoch2" "SELECT root_id FROM current_root WHERE singleton=1;" >"$work/current-after-restore"
cmp "$work/current-before-restore" "$work/current-after-restore" >/dev/null || fail restore-mutated-current

{
    printf 'epoch-1\tr-cut\tarchived:epoch-1\n'
    printf 'epoch-2\tr-er2-conflict\tactive\n'
    printf 'missing\tr-missing\tunavailable\n'
} >"$work/actual-availability.tsv"
sql "$control" "SELECT sequence,action,epoch_id,detail FROM audit_event ORDER BY sequence;" >"$work/actual-audit-chain.tsv"
