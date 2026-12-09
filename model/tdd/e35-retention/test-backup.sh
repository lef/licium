#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e35-backup-$$-source.sqlite
backup=${TMPDIR:-/tmp}/licium-e35-backup-$$-audit.sqlite
actual_old=${TMPDIR:-/tmp}/licium-e35-backup-$$.old
actual_state=${TMPDIR:-/tmp}/licium-e35-backup-$$.state
trap 'rm -f "$db" "$db-wal" "$db-shm" "$backup" "$backup-wal" "$backup-shm" "$actual_old" "$actual_state"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-current encoding-current alice locale:ja
"$kernel" put-bare "$db" object-old encoding-old alice locale:en
"$kernel" create-root "$db" r-current object-current
"$kernel" create-root "$db" r-old object-old
"$kernel" bootstrap-current "$db" scope-main r-current
"$kernel" pin "$db" pin-old r-old

if ! "$kernel" backup "$db" "$backup" backup-1
then
    echo 'not ok e35-backup: backup operation unavailable' >&2
    exit 1
fi

"$kernel" forget "$db" pin-old
"$kernel" gc-apply "$db" gc-after-backup

"$kernel" resolve-root "$backup" r-old >"$actual_old"
diff -u "$root/tdd/e35-retention/expected-backup-old.tsv" "$actual_old"

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'backup-succeeded',COUNT(*) FROM backup_event WHERE backup_id='backup-1' AND status='succeeded'
UNION ALL SELECT 'gc-deletions',COUNT(*) FROM gc_deletion WHERE run_id='gc-after-backup'
UNION ALL SELECT 'old-root-source',COUNT(*) FROM root WHERE root_id='r-old'
UNION ALL SELECT 'retention-events',COUNT(*) FROM retention_event
ORDER BY 1;" >"$actual_state"
diff -u "$root/tdd/e35-retention/expected-backup-state.tsv" "$actual_state"

echo 'ok e35-backup-preserves-forgotten-history'
