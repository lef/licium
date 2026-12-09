#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
output=${TMPDIR:-/tmp}/licium-runner-self-test-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
sh "$root/run-experiments.sh" "$root/harness-self-test" > "$output" 2>&1
status=$?
set -e

cat "$output"

if test "$status" -ne 1
then
    printf 'not ok runner-mismatch-detection: expected status 1, got %s\n' "$status" >&2
    exit 1
fi

if ! grep -q 'not ok harness-intentional-mismatch (output mismatch)' "$output"
then
    echo 'not ok runner-mismatch-detection: expected mismatch marker absent' >&2
    exit 1
fi

echo 'ok runner-mismatch-detection'

