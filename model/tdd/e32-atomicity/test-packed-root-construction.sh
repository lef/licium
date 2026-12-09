#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e32-packed-root-$$.sqlite
actual=${TMPDIR:-/tmp}/licium-e32-packed-root-$$.actual
output=${TMPDIR:-/tmp}/licium-e32-packed-root-$$.output
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual" "$output"' 0 1 2 3 15

"$kernel" init "$db" packed
"$kernel" put-bare "$db" object-a encoding-a alice locale:ja

set +e
"$kernel" create-root "$db" broken-root object-a object-missing >"$output" 2>&1
status=$?
set -e

if test "$status" -eq 0
then
    echo 'not ok e32-packed-root-atomicity: missing member was accepted' >&2
    exit 1
fi

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'pack',COUNT(*) FROM pack WHERE pack_id='pack-broken-root'
UNION ALL SELECT 'pack-member',COUNT(*) FROM pack_member WHERE pack_id='pack-broken-root'
UNION ALL SELECT 'root',COUNT(*) FROM root WHERE root_id='broken-root'
UNION ALL SELECT 'root-pack',COUNT(*) FROM root_pack WHERE root_id='broken-root'
ORDER BY 1;" >"$actual"
diff -u "$root/tdd/e32-atomicity/expected-packed-root-rollback.tsv" "$actual"

echo 'ok e32-packed-root-construction-atomicity'
