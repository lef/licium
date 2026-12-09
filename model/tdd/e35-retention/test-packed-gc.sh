#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e35-packed-gc-$$.sqlite
actual_candidates=${TMPDIR:-/tmp}/licium-e35-packed-gc-$$.candidates
actual_state=${TMPDIR:-/tmp}/licium-e35-packed-gc-$$.state
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual_candidates" "$actual_state"' 0 1 2 3 15

"$kernel" init "$db" packed
"$kernel" put-bare "$db" object-current encoding-current alice locale:ja
"$kernel" put-bare "$db" object-pinned encoding-pinned alice locale:en
"$kernel" put-bare "$db" object-garbage encoding-garbage alice locale:de
"$kernel" create-root "$db" r-current object-current
"$kernel" create-root "$db" r-pinned object-pinned
"$kernel" create-root "$db" r-garbage object-garbage
"$kernel" bootstrap-current "$db" scope-main r-current
"$kernel" pin "$db" pin-keep r-pinned

if ! "$kernel" gc-dry-run "$db" >"$actual_candidates"
then
    echo 'not ok e35-packed-gc: packed collector unavailable' >&2
    exit 1
fi
diff -u "$root/tdd/e35-retention/expected-gc-candidates.tsv" "$actual_candidates"

"$kernel" gc-apply "$db" gc-packed
sqlite3 -batch -noheader -tabs "$db" "
SELECT 'audit-deletions',COUNT(*) FROM gc_deletion WHERE run_id='gc-packed'
UNION ALL SELECT 'garbage-loose-object',COUNT(*) FROM loose_object WHERE object_id='object-garbage'
UNION ALL SELECT 'garbage-pack',COUNT(*) FROM pack WHERE pack_id='pack-r-garbage'
UNION ALL SELECT 'garbage-root',COUNT(*) FROM root WHERE root_id='r-garbage'
UNION ALL SELECT 'protected-pack-count',COUNT(*) FROM pack
ORDER BY 1;" >"$actual_state"
diff -u "$root/tdd/e35-retention/expected-packed-gc-state.tsv" "$actual_state"

"$kernel" resolve-root "$db" r-current >/dev/null
"$kernel" resolve-root "$db" r-pinned >/dev/null

echo 'ok e35-packed-retention-mark-and-gc'
