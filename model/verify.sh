#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
actual=${TMPDIR:-/tmp}/licium-model-$$.actual
trap 'rm -f "$actual"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1; then
    echo "sqlite3 is required" >&2
    exit 127
fi

count=0
for case_dir in "$root"/cases/*
do
    test -d "$case_dir" || continue
    count=$((count + 1))

    {
        cat "$root/schema.sql"
        cat "$case_dir/source.sql"
        cat "$case_dir/selector.sql"
    } | sqlite3 -batch -noheader -tabs :memory: > "$actual"

    if diff -u "$case_dir/expected.tsv" "$actual"
    then
        printf 'ok %s\n' "${case_dir##*/}"
    else
        printf 'not ok %s\n' "${case_dir##*/}" >&2
        exit 1
    fi
done

printf '%s cases passed\n' "$count"
