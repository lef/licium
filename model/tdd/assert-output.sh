#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

if test "$#" -lt 4 || test "$3" != '--'
then
    echo 'usage: assert-output.sh LABEL EXPECTED -- COMMAND [ARG ...]' >&2
    exit 2
fi

label=$1
expected=$2
shift 3
actual=${TMPDIR:-/tmp}/licium-tdd-assert-$$.actual
trap 'rm -f "$actual"' 0 1 2 3 15

set +e
"$@" > "$actual"
status=$?
set -e

if test "$status" -ne 0
then
    printf 'not ok %s (runner status %s)\n' "$label" "$status" >&2
    exit 1
fi

if diff -u "$expected" "$actual"
then
    printf 'ok %s\n' "$label"
else
    printf 'not ok %s (output mismatch)\n' "$label" >&2
    exit 1
fi
