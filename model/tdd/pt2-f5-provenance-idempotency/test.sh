#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt2-attestation
pt1_dir=$root/experiments/pt1-canonical-atomic-form
fixture=$root/fixtures/pair-tuple/logical-records.tsv
implementation=$case_dir/implement-f5.sql
tmp=${TMPDIR:-/tmp}/licium-pt2-f5-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -f "$implementation"
then
    echo "not ok pt2-f5-provenance-idempotency: implementation missing" >&2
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
        'f5-current expected-f5-current.tsv' \
        'f5-provenance expected-f5-provenance.tsv' \
        'f5-idempotency expected-f5-idempotency.tsv'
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

    broken=$tmp/f5-content-only-broken-$order.actual
    run_evaluation "$database" evaluate-f5-content-only-broken.sql "$broken"
    diff -u "$case_dir/expected-f5-content-only-broken.tsv" "$broken"
    if cmp -s "$case_dir/expected-f5-provenance.tsv" "$broken"
    then
        echo "not ok pt2-f5-content-only-dedup (mutation survived)" >&2
        exit 1
    fi
    printf 'ok pt2-f5-content-only-dedup order-%s\n' "$order"
    count=$((count + 1))
done

printf '%s pt2-f5 checks passed\n' "$count"
