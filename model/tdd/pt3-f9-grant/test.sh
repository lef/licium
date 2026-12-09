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
f8_implementation=$case_dir/implement-f8.sql
implementation=$case_dir/implement-f9.sql
tmp=${TMPDIR:-/tmp}/licium-pt3-f9-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -f "$f8_implementation"
then
    echo "not ok pt3-f9-grant: F8 prerequisite missing" >&2
    exit 2
fi

if ! test -f "$implementation"
then
    echo "not ok pt3-f9-grant: implementation missing" >&2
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
        cat "$f8_implementation"
        cat "$implementation"
    } | sqlite3 -batch -bail "$database"
}

run_evaluation()
{
    database=$1
    evaluator=$2
    actual=$3

    sqlite3 -batch -noheader -tabs "$database" < "$case_dir/$evaluator" > "$actual"
}

count=0
for order in a b
do
    database=$tmp/order-$order.db
    build_database "$order" "$database"

    for label in f9-envelope f9-evaluation
    do
        actual=$tmp/$label-$order.actual
        run_evaluation "$database" "evaluate-$label.sql" "$actual"
        diff -u "$case_dir/expected-$label.tsv" "$actual"
        printf 'ok pt3-%s order-%s\n' "$label" "$order"
        count=$((count + 1))
    done

    for mutation in unlimited collapse
    do
        actual=$tmp/f9-$mutation-broken-$order.actual
        run_evaluation "$database" "evaluate-f9-$mutation-broken.sql" "$actual"
        diff -u "$case_dir/expected-f9-$mutation-broken.tsv" "$actual"
        if cmp -s "$case_dir/expected-f9-envelope.tsv" "$actual"
        then
            printf 'not ok pt3-f9-%s (mutation survived)\n' "$mutation" >&2
            exit 1
        fi
        printf 'ok pt3-f9-%s order-%s\n' "$mutation" "$order"
        count=$((count + 1))
    done
done

printf '%s pt3-f9 checks passed\n' "$count"
