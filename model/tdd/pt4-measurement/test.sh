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
tmp=${TMPDIR:-/tmp}/licium-pt4-measurement-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

for backend in pair tuple
do
    if ! test -f "$case_dir/implement-$backend.sql"
    then
        echo "not ok pt4-measurement: backend prerequisite missing" >&2
        exit 2
    fi
    if ! test -f "$case_dir/implement-measurement-$backend.sql"
    then
        echo "not ok pt4-measurement: implementations missing" >&2
        exit 1
    fi
done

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
        cat "$case_dir/implement-measurement-$backend.sql"
    } | sqlite3 -batch -bail "$database"
}

count=0
for order in a b
do
    for backend in pair tuple
    do
        database=$tmp/$backend-$order.db
        measurement=$tmp/$backend-$order.measurement
        checkpoint=$tmp/$backend-$order.checkpoint
        build_database "$backend" "$order" "$database"
        sqlite3 -batch -noheader -tabs "$database" \
            < "$case_dir/evaluate-measurement.sql" > "$measurement"
        sqlite3 -batch -noheader -tabs "$database" \
            < "$case_dir/evaluate-checkpoint.sql" > "$checkpoint"

        awk -F '\t' '
            NF != 8 { exit 1 }
            $1 != "pair" && $1 != "tuple" { exit 1 }
            { for (i = 2; i <= 8; i++) if ($i !~ /^[0-9]+$/) exit 1 }
            END { if (NR != 1) exit 1 }
        ' "$measurement"

        file_bytes=$(wc -c < "$database" | tr -d ' ')
        page_size=$(sqlite3 -batch -noheader "$database" 'PRAGMA page_size;')
        page_count=$(sqlite3 -batch -noheader "$database" 'PRAGMA page_count;')
        checkpoint_bytes=$(wc -c < "$checkpoint" | tr -d ' ')
        test "$file_bytes" -ge 0
        test "$page_size" -gt 0
        test "$page_count" -gt 0
        test $((page_size * page_count)) -ge "$file_bytes"
        test "$checkpoint_bytes" -gt 0

        printf 'ok pt4-measurement-%s order-%s file=%s pages=%sx%s checkpoint=%s\n' \
            "$backend" "$order" "$file_bytes" "$page_size" "$page_count" "$checkpoint_bytes"
        count=$((count + 1))
    done

    cmp "$tmp/pair-$order.checkpoint" "$tmp/tuple-$order.checkpoint"
    echo "ok pt4-checkpoint-pair-tuple-parity order-$order"
    count=$((count + 1))

    operation_counts=$tmp/logical-operation-count-$order.actual
    awk -F '\t' '{ print $1 "\t" $8 }' \
        "$tmp/pair-$order.measurement" "$tmp/tuple-$order.measurement" \
        | sort > "$operation_counts"
    if ! diff -u "$case_dir/expected-measurement-logical-operation-count.tsv" \
        "$operation_counts"
    then
        echo "not ok pt4-measurement-logical-operation-count order-$order" >&2
        exit 1
    fi
    echo "ok pt4-measurement-logical-operation-count order-$order"
    count=$((count + 1))
done

cmp "$tmp/pair-a.measurement" "$tmp/pair-b.measurement"
cmp "$tmp/tuple-a.measurement" "$tmp/tuple-b.measurement"
cmp "$tmp/pair-a.checkpoint" "$tmp/pair-b.checkpoint"
cmp "$tmp/tuple-a.checkpoint" "$tmp/tuple-b.checkpoint"
echo "ok pt4-measurement-load-order-determinism"
count=$((count + 1))

printf '%s pt4-measurement checks passed\n' "$count"
