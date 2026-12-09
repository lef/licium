#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
output=${TMPDIR:-/tmp}/licium-determinism-self-test-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
sh "$root/run-experiments.sh" "$root/determinism-self-test" > "$output" 2>&1
status=$?
set -e

cat "$output"

if test "$status" -ne 1
then
    printf 'not ok determinism-negative-control: expected status 1, got %s\n' "$status" >&2
    exit 1
fi

if ! grep -q 'not ok e5-intentional-unordered-mismatch (output mismatch)' "$output"
then
    echo 'not ok determinism-negative-control: expected mismatch marker absent' >&2
    exit 1
fi

echo 'ok determinism-negative-control'

