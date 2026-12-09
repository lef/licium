#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e35-publication-audit-gc-$$.sqlite
actual=${TMPDIR:-/tmp}/licium-e35-publication-audit-gc-$$.actual
output=${TMPDIR:-/tmp}/licium-e35-publication-audit-gc-$$.output
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual" "$output"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-base encoding-base alice locale:ja
"$kernel" put-occurrence "$db" object-a encoding-a occ-a alice role:a
"$kernel" put-occurrence "$db" object-b encoding-b occ-b alice role:b
"$kernel" create-root "$db" r0 object-base
"$kernel" create-root "$db" ra object-base object-a
"$kernel" create-root "$db" rb object-base object-b
"$kernel" bootstrap-current "$db" scope-main r0
"$kernel" publish-attempt "$db" scope-main r0 ra attempt-a >/dev/null
"$kernel" publish-attempt "$db" scope-main r0 rb attempt-b >/dev/null

if ! "$kernel" gc-apply "$db" gc-publication >"$output" 2>&1
then
    echo 'not ok e35-publication-audit-gc: audit foreign key became retention root' >&2
    exit 1
fi

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'base-object',COUNT(*) FROM object WHERE object_id='object-base'
UNION ALL SELECT 'base-root',COUNT(*) FROM root WHERE root_id='r0'
UNION ALL SELECT 'current-root',COUNT(*) FROM root WHERE root_id='ra'
UNION ALL SELECT 'deletion-audit',COUNT(*) FROM gc_deletion WHERE run_id='gc-publication'
UNION ALL SELECT 'losing-object',COUNT(*) FROM object WHERE object_id='object-b'
UNION ALL SELECT 'losing-root',COUNT(*) FROM root WHERE root_id='rb'
UNION ALL SELECT 'publication-events',COUNT(*) FROM publication_event
ORDER BY 1;" >"$actual"
diff -u "$root/tdd/e35-retention/expected-publication-audit-gc-state.tsv" "$actual"

echo 'ok e35-publication-audit-does-not-pin-root'
