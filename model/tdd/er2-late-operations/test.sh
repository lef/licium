#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/epoch-rotation
implementation=$case_dir/er2.sh
tmp=${TMPDIR:-/tmp}/licium-er2-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! test -f "$implementation"
then
    echo 'not ok er2-cutover-late-operations: implementation missing' >&2
    exit 1
fi

mkdir -p "$tmp/normal"
sh "$implementation" setup "$tmp/normal"
{
    result=$(sh "$implementation" apply "$tmp/normal" op-late-add)
    printf 'op-late-add\t%s\n' "$result"
    result=$(sh "$implementation" apply "$tmp/normal" op-late-status)
    printf 'op-late-status\t%s\n' "$result"
    result=$(sh "$implementation" apply "$tmp/normal" op-late-status)
    printf 'op-late-status-replay\t%s\n' "$result"
} >"$tmp/normal/actual-operation-results.tsv"
sh "$implementation" report "$tmp/normal"

diff -u "$case_dir/expected-er2-operation-results.tsv" "$tmp/normal/actual-operation-results.tsv"
diff -u "$case_dir/expected-er2-current-view.tsv" "$tmp/normal/actual-current-view.tsv"
diff -u "$case_dir/expected-er2-diagnostics.tsv" "$tmp/normal/actual-diagnostics.tsv"
diff -u "$case_dir/expected-er2-audit.tsv" "$tmp/normal/actual-audit.tsv"

test "$(sqlite3 "$tmp/normal/repository.sqlite" 'SELECT COUNT(*) FROM operation_result;')" -eq 2
test "$(sqlite3 "$tmp/normal/repository.sqlite" 'SELECT COUNT(*) FROM publication_event;')" -eq 2
test "$(sqlite3 "$tmp/normal/repository.sqlite" "SELECT COUNT(*) FROM prepared_operation WHERE source_epoch='epoch-1' AND base_root='r-cut';")" -eq 2

run_negative()
{
    mode=$1
    marker=$2
    work=$tmp/$mode
    mkdir -p "$work"
    set +e
    output=$(sh "$implementation" scenario "$mode" "$work" 2>&1)
    status=$?
    set -e
    if test "$status" -eq 0
    then
        echo "not ok er2-negative-$mode: mutation survived" >&2
        exit 1
    fi
    printf '%s\n' "$output" | grep -F "$marker" >/dev/null
    echo "ok er2-negative-$mode"
}

run_negative drop-late late-operation-lost
run_negative phantom-success phantom-success
run_negative lww conflict-hidden
run_negative collapse-provenance operation-provenance-lost
run_negative unrecorded-head unrecorded-head-selection

echo '1 ER2 positive and 5 negative identities passed'
