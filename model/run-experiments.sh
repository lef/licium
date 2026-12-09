#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiments_target=${1:-"$root/experiments"}
actual=${TMPDIR:-/tmp}/licium-experiment-$$.actual
tab=$(printf '\t')
trap 'rm -f "$actual"' 0 1 2 3 15

if ! command -v sqlite3 >/dev/null 2>&1
then
    echo "sqlite3 is required" >&2
    exit 127
fi

if ! test -d "$experiments_target"
then
    printf 'experiments target not found: %s\n' "$experiments_target" >&2
    exit 2
fi

if test -f "$experiments_target/manifest.tsv"
then
    set -- "$experiments_target/manifest.tsv"
else
    set -- "$experiments_target"/*/manifest.tsv
fi

count=0
found_manifest=0
for manifest
do
    test -f "$manifest" || continue
    found_manifest=1
    experiment_dir=${manifest%/*}

    while IFS="$tab" read -r label source evaluator expected extra
    do
        test -n "$label" || continue
        case $label in
            \#*) continue ;;
        esac

        if test -z "$source" || test -z "$evaluator" || \
           test -z "$expected" || test -n "$extra"
        then
            printf 'malformed manifest row: %s: %s\n' "$manifest" "$label" >&2
            exit 2
        fi

        for required in "$source" "$evaluator" "$expected"
        do
            if ! test -f "$experiment_dir/$required"
            then
                printf 'fixture not found: %s/%s\n' "$experiment_dir" "$required" >&2
                exit 2
            fi
        done

        count=$((count + 1))
        if ! {
            cat "$root/schema.sql"
            cat "$experiment_dir/$source"
            cat "$experiment_dir/$evaluator"
        } | sqlite3 -batch -noheader -tabs :memory: > "$actual"
        then
            printf 'not ok %s (SQL execution)\n' "$label" >&2
            exit 2
        fi

        if diff -u "$experiment_dir/$expected" "$actual"
        then
            printf 'ok %s\n' "$label"
        else
            printf 'not ok %s (output mismatch)\n' "$label" >&2
            exit 1
        fi
    done < "$manifest"
done

if test "$found_manifest" -eq 0
then
    printf 'no manifest.tsv found under: %s\n' "$experiments_target" >&2
    exit 2
fi

printf '%s evaluations passed\n' "$count"
