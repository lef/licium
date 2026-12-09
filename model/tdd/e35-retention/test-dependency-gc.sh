#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e35-dependency-$$.sqlite
actual_candidates=${TMPDIR:-/tmp}/licium-e35-dependency-$$.candidates
actual_state=${TMPDIR:-/tmp}/licium-e35-dependency-$$.state
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual_candidates" "$actual_state"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-base encoding-base alice locale:ja
"$kernel" put-occurrence "$db" object-head encoding-head occ-a alice role:operator
"$kernel" put-bare "$db" object-garbage encoding-garbage alice locale:de
"$kernel" put-bare "$db" object-provenance encoding-provenance alice locale:fr
"$kernel" create-root "$db" r-base object-base
"$kernel" create-root "$db" r-head object-head
"$kernel" create-root "$db" r-garbage object-garbage
"$kernel" create-root "$db" r-provenance object-provenance

if ! "$kernel" link-root "$db" r-head r-base dependency
then
    echo 'not ok e35-dependency-gc: Root dependency operation unavailable' >&2
    exit 1
fi
"$kernel" link-root "$db" r-head r-provenance provenance
"$kernel" bootstrap-current "$db" scope-main r-head

"$kernel" gc-dry-run "$db" >"$actual_candidates"
diff -u "$root/tdd/e35-retention/expected-dependency-candidates.tsv" "$actual_candidates"
"$kernel" gc-apply "$db" gc-dependency

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'base-root',COUNT(*) FROM root WHERE root_id='r-base'
UNION ALL SELECT 'dependency-edge',COUNT(*) FROM root_edge WHERE child_root='r-head' AND parent_root='r-base' AND edge_kind='dependency'
UNION ALL SELECT 'garbage-root',COUNT(*) FROM root WHERE root_id='r-garbage'
UNION ALL SELECT 'head-root',COUNT(*) FROM root WHERE root_id='r-head'
UNION ALL SELECT 'provenance-edge',COUNT(*) FROM root_edge WHERE child_root='r-head' AND parent_root='r-provenance' AND edge_kind='provenance'
UNION ALL SELECT 'provenance-root',COUNT(*) FROM root WHERE root_id='r-provenance'
ORDER BY 1;" >"$actual_state"
diff -u "$root/tdd/e35-retention/expected-dependency-state.tsv" "$actual_state"

echo 'ok e35-dependency-closure-retained'
