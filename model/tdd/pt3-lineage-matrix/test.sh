#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt3-context-delegation
pt1_dir=$root/experiments/pt1-canonical-atomic-form
logical_fixture=$root/fixtures/pair-tuple/logical-records.tsv
context_fixture=$root/fixtures/pair-tuple/context-definitions.tsv
evaluation_fixture=$root/fixtures/pair-tuple/grant-evaluations.tsv
implementation=$case_dir/implement-matrix.sql
tmp=${TMPDIR:-/tmp}/licium-pt3-matrix-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

for prerequisite in implement-f8.sql implement-f9.sql
do
    if ! test -f "$case_dir/$prerequisite"
    then
        echo "not ok pt3-lineage-matrix: prerequisite missing" >&2
        exit 2
    fi
done

if ! test -f "$implementation"
then
    echo "not ok pt3-lineage-matrix: implementation missing" >&2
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
        cat "$case_dir/fixture-context-schema.sql"
        cat "$case_dir/fixture-grant-evaluation-schema.sql"
        printf '.import --skip 1 %s logical_import\n' "$logical_fixture"
        printf '.import --skip 1 %s context_import\n' "$context_fixture"
        printf '.import --skip 1 %s grant_evaluation_import\n' "$evaluation_fixture"
        cat "$pt1_dir/load-order-$order.sql"
        cat "$case_dir/load-context-$order.sql"
        cat "$case_dir/load-grant-evaluation-$order.sql"
        cat "$case_dir/implement-f8.sql"
        cat "$case_dir/implement-f9.sql"
        cat "$implementation"
    } | sqlite3 -batch -bail "$database"
}

count=0
for order in a b
do
    database=$tmp/order-$order.db
    actual=$tmp/matrix-$order.actual
    build_database "$order" "$database"
    sqlite3 -batch -noheader -tabs "$database" \
        < "$case_dir/evaluate-pt3-matrix.sql" > "$actual"
    diff -u "$case_dir/expected-pt3-matrix.tsv" "$actual"
    printf 'ok pt3-lineage-matrix order-%s\n' "$order"
    count=$((count + 1))
done

cmp "$tmp/matrix-a.actual" "$tmp/matrix-b.actual"
echo "ok pt3-lineage-matrix-load-order-determinism"
count=$((count + 1))

printf '%s pt3-matrix checks passed\n' "$count"
