#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/epoch-rotation
implementation=$case_dir/er3.sh
tmp=${TMPDIR:-/tmp}/licium-er3-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! test -f "$implementation"
then
    echo 'not ok er3-detach-restore-audit: implementation missing' >&2
    exit 1
fi

mkdir -p "$tmp/normal"
sh "$implementation" normal "$tmp/normal"

diff -u "$case_dir/expected-er3-availability.tsv" "$tmp/normal/actual-availability.tsv"
diff -u "$case_dir/expected-er3-r1-view.tsv" "$tmp/normal/actual-r1-view.tsv"
diff -u "$case_dir/expected-er3-cut-view.tsv" "$tmp/normal/actual-cut-view.tsv"
diff -u "$case_dir/expected-er3-conflict-view.tsv" "$tmp/normal/actual-conflict-view.tsv"
diff -u "$case_dir/expected-er3-audit-chain.tsv" "$tmp/normal/actual-audit-chain.tsv"

test ! -e "$tmp/normal/repository/active/epoch-1.sqlite"
test -f "$tmp/normal/repository/active/epoch-2.sqlite"
test -f "$tmp/normal/repository/archive/epoch-1/epoch.sqlite"
test -f "$tmp/normal/restore/epoch-1.sqlite"
cmp "$tmp/normal/current-before-restore" "$tmp/normal/current-after-restore"
test "$(cat "$tmp/normal/current-after-restore")" = r-er2-after-restore
test "$(sqlite3 "$tmp/normal/repository/active/epoch-2.sqlite" "SELECT COUNT(*) FROM root_fact WHERE root_id='r-er2-after-restore' AND occurrence='occ-after-restore';")" -eq 1
test "$(sha256sum "$tmp/normal/repository/archive/epoch-1/epoch.sqlite" | awk '{print $1}')" = "$(sha256sum "$tmp/normal/restore/epoch-1.sqlite" | awk '{print $1}')"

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
        echo "not ok er3-negative-$mode: mutation survived" >&2
        exit 1
    fi
    printf '%s\n' "$output" | grep -F "$marker" >/dev/null
    echo "ok er3-negative-$mode"
}

run_negative wrong-archive epoch-manifest-mismatch
run_negative ignore-manifest restore-integrity-failed
run_negative substitute-current historical-substitution
run_negative mutate-current restore-mutated-current
run_negative location-only archive-closure-unproven

echo '1 ER3 positive and 5 negative identities passed'
