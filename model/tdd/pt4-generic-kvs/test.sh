#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt4-backend-mapping
implementation=$case_dir/implement-kvs.sql
tmp=${TMPDIR:-/tmp}/licium-pt4-kvs-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -f "$implementation"
then
    echo "not ok pt4-generic-kvs: implementation missing" >&2
    exit 1
fi

mkdir -p "$tmp"

for order in pair-first tuple-first
do
    database=$tmp/$order.db
    actual=$tmp/$order.actual
    if test "$order" = pair-first
    then
        model_order="VALUES ('pair', 1), ('tuple', 2)"
    else
        model_order="VALUES ('tuple', 1), ('pair', 2)"
    fi

    {
        printf 'CREATE TABLE kvs_model_order(model TEXT PRIMARY KEY, insertion_order INTEGER NOT NULL);\n'
        printf 'INSERT INTO kvs_model_order %s;\n' "$model_order"
        cat "$implementation"
    } | sqlite3 -batch -bail "$database"

    sqlite3 -batch -noheader -tabs "$database" \
        < "$case_dir/evaluate-kvs-contract.sql" > "$actual"
    diff -u "$case_dir/expected-kvs-contract.tsv" "$actual"
    printf 'ok pt4-generic-kvs %s\n' "$order"
done

cmp "$tmp/pair-first.actual" "$tmp/tuple-first.actual"
echo "ok pt4-generic-kvs-model-order-determinism"
echo "3 pt4-generic-kvs checks passed"
