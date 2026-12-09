#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt1-canonical-atomic-form
fixture=$root/fixtures/pair-tuple/logical-records.tsv
implementation=$case_dir/implement.sql
tab=$(printf '\t')
tmp=${TMPDIR:-/tmp}/licium-pt1-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -f "$implementation"
then
    echo "not ok pt1-canonical-atomic-form: implementation missing" >&2
    exit 1
fi

mkdir -p "$tmp"

build_database()
{
    order=$1
    database=$2

    {
        printf '.mode tabs\n'
        cat "$case_dir/fixture-schema.sql"
        printf '.import --skip 1 %s logical_import\n' "$fixture"
        cat "$case_dir/load-order-$order.sql"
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

build_database a "$tmp/order-a.db"
build_database b "$tmp/order-b.db"

count=0
while IFS="$tab" read -r label evaluator expected extra
do
    if test -z "$label" || test -z "$evaluator" || test -z "$expected" || test -n "$extra"
    then
        echo "malformed PT1 test manifest" >&2
        exit 2
    fi

    for order in a b
    do
        actual=$tmp/$label-$order.actual
        run_evaluation "$tmp/order-$order.db" "$evaluator" "$actual"
        if diff -u "$case_dir/$expected" "$actual"
        then
            printf 'ok %s order-%s\n' "$label" "$order"
            count=$((count + 1))
        else
            printf 'not ok %s order-%s (output mismatch)\n' "$label" "$order" >&2
            exit 1
        fi
    done
done < "$case_dir/test-manifest.tsv"

run_evaluation "$tmp/order-a.db" evaluate-determinism.sql "$tmp/order-a.state"
run_evaluation "$tmp/order-b.db" evaluate-determinism.sql "$tmp/order-b.state"
if cmp "$tmp/order-a.state" "$tmp/order-b.state"
then
    echo "ok pt1-insertion-field-order-determinism"
    count=$((count + 1))
else
    echo "not ok pt1-insertion-field-order-determinism" >&2
    exit 1
fi

run_evaluation "$tmp/order-a.db" evaluate-untagged-broken-relations.sql "$tmp/untagged.actual"
if ! diff -u "$case_dir/expected-untagged-broken-relations.tsv" "$tmp/untagged.actual"
then
    echo "not ok pt1-negative-untagged-collision (unexpected mutant output)" >&2
    exit 1
fi
if cmp -s "$case_dir/expected-relations.tsv" "$tmp/untagged.actual"
then
    echo "not ok pt1-negative-untagged-collision (mutation survived)" >&2
    exit 1
fi
echo "ok pt1-negative-untagged-collision"
count=$((count + 1))

printf '%s pt1 checks passed\n' "$count"
