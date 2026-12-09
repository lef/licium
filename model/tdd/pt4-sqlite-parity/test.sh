#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt4-backend-mapping
pt1_dir=$root/experiments/pt1-canonical-atomic-form
pt3_dir=$root/experiments/pt3-context-delegation
logical_fixture=$root/fixtures/pair-tuple/logical-records.tsv
context_fixture=$root/fixtures/pair-tuple/context-definitions.tsv
pair_implementation=$case_dir/implement-pair.sql
tuple_implementation=$case_dir/implement-tuple.sql
tmp=${TMPDIR:-/tmp}/licium-pt4-sqlite-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -f "$pair_implementation" || ! test -f "$tuple_implementation"
then
    echo "not ok pt4-sqlite-parity: implementations missing" >&2
    exit 1
fi

mkdir -p "$tmp"

build_database()
{
    backend=$1
    order=$2
    database=$3

    {
        printf '.mode tabs\n'
        cat "$pt1_dir/fixture-schema.sql"
        cat "$pt3_dir/fixture-context-schema.sql"
        printf '.import --skip 1 %s logical_import\n' "$logical_fixture"
        printf '.import --skip 1 %s context_import\n' "$context_fixture"
        cat "$pt1_dir/load-order-$order.sql"
        cat "$pt3_dir/load-context-$order.sql"
        cat "$case_dir/implement-$backend.sql"
    } | sqlite3 -batch -bail "$database"
}

run_evaluation()
{
    database=$1
    label=$2
    actual=$3

    sqlite3 -batch -noheader -tabs "$database" \
        < "$case_dir/evaluate-$label.sql" > "$actual"
}

queries='subject-current predicate-subjects reverse-relations root-identity source-attestations targeted-retraction contradiction-diagnostics grant-envelope'
count=0
for order in a b
do
    pair_db=$tmp/pair-$order.db
    tuple_db=$tmp/tuple-$order.db
    build_database pair "$order" "$pair_db"
    build_database tuple "$order" "$tuple_db"

    test "$pair_db" != "$tuple_db"
    if sqlite3 -batch -noheader "$pair_db" \
        "SELECT name FROM sqlite_schema WHERE name LIKE 'tuple_%' LIMIT 1" | grep . >/dev/null
    then
        echo "not ok pt4-pair-db-contains-tuple-primary" >&2
        exit 1
    fi
    if sqlite3 -batch -noheader "$tuple_db" \
        "SELECT name FROM sqlite_schema WHERE name LIKE 'pair_%' LIMIT 1" | grep . >/dev/null
    then
        echo "not ok pt4-tuple-db-contains-pair-primary" >&2
        exit 1
    fi

    for label in $queries
    do
        pair_actual=$tmp/$label-pair-$order.actual
        tuple_actual=$tmp/$label-tuple-$order.actual
        run_evaluation "$pair_db" "$label" "$pair_actual"
        run_evaluation "$tuple_db" "$label" "$tuple_actual"
        diff -u "$case_dir/expected-$label.tsv" "$pair_actual"
        diff -u "$case_dir/expected-$label.tsv" "$tuple_actual"
        cmp "$pair_actual" "$tuple_actual"
        printf 'ok pt4-%s pair/tuple order-%s\n' "$label" "$order"
        count=$((count + 1))
    done
done

printf '%s pt4-sqlite parity checks passed\n' "$count"
