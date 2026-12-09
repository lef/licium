#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt2-attestation
pt1_dir=$root/experiments/pt1-canonical-atomic-form
fixture=$root/fixtures/pair-tuple/logical-records.tsv
matrix_implementation=$case_dir/implement-matrix.sql
tmp=${TMPDIR:-/tmp}/licium-pt2-matrix-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

for prerequisite in implement-f5.sql implement-f6.sql implement-f7.sql
do
    if ! test -f "$case_dir/$prerequisite"
    then
        echo "not ok pt2-comparison-matrix: prerequisite missing" >&2
        exit 2
    fi
done

if ! test -f "$matrix_implementation"
then
    echo "not ok pt2-comparison-matrix: implementation missing" >&2
    exit 1
fi

mkdir -p "$tmp"

build_database()
{
    order=$1
    database=$2

    {
        printf '.mode tabs\n'
        cat "$pt1_dir/fixture-schema.sql"
        printf '.import --skip 1 %s logical_import\n' "$fixture"
        cat "$pt1_dir/load-order-$order.sql"
        cat "$case_dir/implement-f5.sql"
        cat "$case_dir/implement-f6.sql"
        cat "$case_dir/implement-f7.sql"
        cat "$matrix_implementation"
    } | sqlite3 -batch -bail "$database"
}

count=0
for order in a b
do
    database=$tmp/order-$order.db
    actual=$tmp/matrix-$order.actual
    build_database "$order" "$database"
    sqlite3 -batch -noheader -tabs "$database" \
        < "$case_dir/evaluate-pt2-matrix.sql" > "$actual"
    diff -u "$case_dir/expected-pt2-matrix.tsv" "$actual"
    printf 'ok pt2-comparison-matrix order-%s\n' "$order"
    count=$((count + 1))
done

cmp "$tmp/matrix-a.actual" "$tmp/matrix-b.actual"
echo "ok pt2-comparison-matrix-load-order-determinism"
count=$((count + 1))

printf '%s pt2-matrix checks passed\n' "$count"
