#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e32-normalized-root-$$.sqlite
actual=${TMPDIR:-/tmp}/licium-e32-normalized-root-$$.actual
output=${TMPDIR:-/tmp}/licium-e32-normalized-root-$$.output
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual" "$output"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-a encoding-a alice locale:ja

set +e
"$kernel" create-root "$db" broken-root object-a object-missing >"$output" 2>&1
status=$?
set -e

if test "$status" -eq 0
then
    echo 'not ok e32-normalized-root-completeness: missing member was accepted' >&2
    exit 1
fi

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'root',COUNT(*) FROM root WHERE root_id='broken-root'
UNION ALL SELECT 'root-object',COUNT(*) FROM root_object WHERE root_id='broken-root'
ORDER BY 1;" >"$actual"
diff -u "$root/tdd/e32-atomicity/expected-normalized-root-rollback.tsv" "$actual"

echo 'ok e32-normalized-root-completeness'
