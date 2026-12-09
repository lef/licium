#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
normalized=${TMPDIR:-/tmp}/licium-e34-$$-normalized.sqlite
packed=${TMPDIR:-/tmp}/licium-e34-$$-packed.sqlite
actual_n=${TMPDIR:-/tmp}/licium-e34-$$.normalized
actual_p=${TMPDIR:-/tmp}/licium-e34-$$.packed
actual_physical=${TMPDIR:-/tmp}/licium-e34-$$.physical
trap 'rm -f "$normalized" "$normalized-wal" "$normalized-shm" "$packed" "$packed-wal" "$packed-shm" "$actual_n" "$actual_p" "$actual_physical"' 0 1 2 3 15

build()
{
    db=$1
    layout=$2
    "$kernel" init "$db" "$layout" || return
    "$kernel" put-bare "$db" object-a encoding-a alice locale:ja || return
    "$kernel" put-occurrence "$db" object-b encoding-b occ-a alice role:operator || return
    "$kernel" create-root "$db" r1 object-a object-b || return
}

build "$normalized" normalized
if ! build "$packed" packed
then
    echo 'not ok e34-layout-replacement: packed layout unavailable' >&2
    exit 1
fi

"$kernel" resolve-root "$normalized" r1 >"$actual_n"
"$kernel" resolve-root "$packed" r1 >"$actual_p"
diff -u "$root/tdd/e34-layout/expected-logical.tsv" "$actual_n"
diff -u "$root/tdd/e34-layout/expected-logical.tsv" "$actual_p"
diff -u "$actual_n" "$actual_p"

{
    sqlite3 -batch -noheader -tabs "$normalized" "SELECT 'normalized','direct-members',COUNT(*) FROM root_object;"
    sqlite3 -batch -noheader -tabs "$packed" "SELECT 'packed','pack-members',COUNT(*) FROM pack_member UNION ALL SELECT 'packed','packs',COUNT(*) FROM pack ORDER BY 2;"
} >"$actual_physical"
diff -u "$root/tdd/e34-layout/expected-physical.tsv" "$actual_physical"

echo 'ok e34-physical-layout-replacement'
