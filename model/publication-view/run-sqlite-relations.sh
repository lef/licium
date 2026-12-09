#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

if test "$#" -lt 4 || test "$2" != '--'
then
    echo 'usage: run-sqlite-relations.sh SOURCE -- LABEL EVALUATOR EXPECTED ...' >&2
    exit 2
fi

source_sql=$1
shift 2

if test $(( $# % 3 )) -ne 0
then
    echo 'relation arguments must be LABEL EVALUATOR EXPECTED triples' >&2
    exit 2
fi

actual=${TMPDIR:-/tmp}/licium-publication-view-$$.actual
trap 'rm -f "$actual"' 0 1 2 3 15

count=0
while test "$#" -gt 0
do
    label=$1
    evaluator=$2
    expected=$3
    shift 3

    for required in "$source_sql" "$evaluator" "$expected"
    do
        if ! test -f "$required"
        then
            printf 'required file not found: %s\n' "$required" >&2
            exit 2
        fi
    done

    if ! { cat "$source_sql"; cat "$evaluator"; } |
        sqlite3 -batch -noheader -tabs :memory: > "$actual"
    then
        printf 'not ok %s (SQL execution)\n' "$label" >&2
        exit 2
    fi

    if diff -u "$expected" "$actual"
    then
        printf 'ok %s\n' "$label"
    else
        printf 'not ok %s (output mismatch)\n' "$label" >&2
        exit 1
    fi
    count=$((count + 1))
done

printf '%s relations passed\n' "$count"

