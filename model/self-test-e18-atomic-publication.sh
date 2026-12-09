#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
case_dir=$dir/tdd/e18-atomic-publication
actual=${TMPDIR:-/tmp}/licium-e18-negative-$$.actual
trap 'rm -f "$actual"' 0 1 2 3 15

set +e
sh "$dir/tdd/assert-output.sh" \
    e18-negative-partial-publication "$case_dir/expected.tsv" -- \
    sh "$case_dir/run-broken-partial.sh" > "$actual" 2>&1
status=$?
set -e

if test "$status" -ne 1
then
    printf 'not ok e18-atomic-publication-self-test (inner status %s)\n' "$status" >&2
    exit 1
fi

marker='not ok e18-negative-partial-publication (output mismatch)'
if grep -F -x "$marker" "$actual" >/dev/null
then
    echo 'ok e18-atomic-publication-self-test'
else
    echo 'not ok e18-atomic-publication-self-test (marker missing)' >&2
    exit 1
fi
