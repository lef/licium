#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt2-attestation
pt1_dir=$root/experiments/pt1-canonical-atomic-form
fixture=$root/fixtures/pair-tuple/logical-records.tsv
f5_implementation=$case_dir/implement-f5.sql
f6_implementation=$case_dir/implement-f6.sql
implementation=$case_dir/implement-f7.sql
tmp=${TMPDIR:-/tmp}/licium-pt2-f7-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -f "$f5_implementation" || ! test -f "$f6_implementation"
then
    echo "not ok pt2-f7-valid-contradiction: prerequisite missing" >&2
    exit 2
fi

if ! test -f "$implementation"
then
    echo "not ok pt2-f7-valid-contradiction: implementation missing" >&2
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
        cat "$f5_implementation"
        cat "$f6_implementation"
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

    for specification in \
        'f7-current expected-f7-current.tsv' \
        'f7-diagnostics expected-f7-diagnostics.tsv'
    do
        set -- $specification
        label=$1
        expected=$2
        actual=$tmp/$label-$order.actual
        run_evaluation "$database" "evaluate-$label.sql" "$actual"
        diff -u "$case_dir/$expected" "$actual"
        printf 'ok pt2-%s order-%s\n' "$label" "$order"
        count=$((count + 1))
    done

    broken=$tmp/f7-lww-broken-$order.actual
    run_evaluation "$database" evaluate-f7-lww-broken.sql "$broken"
    diff -u "$case_dir/expected-f7-lww-broken.tsv" "$broken"
    if cmp -s "$case_dir/expected-f7-current.tsv" "$broken"
    then
        echo "not ok pt2-f7-lww (mutation survived)" >&2
        exit 1
    fi
    printf 'ok pt2-f7-lww order-%s\n' "$order"
    count=$((count + 1))
done

printf '%s pt2-f7 checks passed\n' "$count"
