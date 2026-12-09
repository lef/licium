#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/epoch-rotation
implementation=$case_dir/er1.sh
tmp=${TMPDIR:-/tmp}/licium-er1-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! test -f "$implementation"
then
    echo 'not ok er1-seal-checkpoint-bootstrap: implementation missing' >&2
    exit 1
fi

mkdir -p "$tmp/normal"
sh "$implementation" normal "$tmp/normal"

diff -u "$case_dir/expected-er1-cut-view.tsv" "$tmp/normal/actual-cut-view.tsv"
diff -u "$case_dir/expected-er1-current-view.tsv" "$tmp/normal/actual-current-view.tsv"
diff -u "$case_dir/expected-er1-events.tsv" "$tmp/normal/actual-events.tsv"
diff -u "$case_dir/expected-er1-state.tsv" "$tmp/normal/actual-state.tsv"

awk -F '\t' '
    NR != 1 { exit 1 }
    $1 != "epoch-1" { exit 1 }
    $2 !~ /^[0-9a-f][0-9a-f]*$/ || length($2) != 64 { exit 1 }
    $3 !~ /^[0-9]+$/ || $3 + 0 < 1 { exit 1 }
    $4 !~ /^[0-9]+$/ || $4 + 0 < 1 { exit 1 }
' "$tmp/normal/actual-manifest.tsv"

cmp "$tmp/normal/archive-hash-before" "$tmp/normal/archive-hash-after"
test ! -e "$tmp/normal/repository/active/epoch-1.sqlite"
test -f "$tmp/normal/repository/archive/epoch-1/epoch.sqlite"
test -f "$tmp/normal/repository/active/epoch-2.sqlite"
if grep -F "$tmp/normal/repository/active/epoch-1.sqlite" "$tmp/normal/checkpoint.tsv" >/dev/null
then
    echo 'not ok er1-seal-checkpoint-bootstrap: checkpoint contains old path' >&2
    exit 1
fi

run_negative()
{
    mode=$1
    marker=$2
    work=$tmp/$mode
    mkdir -p "$work"
    set +e
    output=$(sh "$implementation" "$mode" "$work" 2>&1)
    status=$?
    set -e
    if test "$status" -eq 0
    then
        echo "not ok er1-negative-$mode: mutation survived" >&2
        exit 1
    fi
    printf '%s\n' "$output" | grep -F "$marker" >/dev/null
    echo "ok er1-negative-$mode"
}

run_negative missing-checkpoint checkpoint-incomplete
run_negative manifest-mismatch manifest-mismatch
run_negative release-before-receipt archive-receipt-required
run_negative foreign-reference checkpoint-not-self-contained
run_negative incomplete-genesis genesis-incomplete
run_negative hidden-old-open old-epoch-accessed
run_negative release-archive canonical-archive-protected

echo '1 ER1 positive and 7 negative identities passed'
