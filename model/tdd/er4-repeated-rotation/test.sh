#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/epoch-rotation
implementation=$case_dir/er4.sh
tmp=${TMPDIR:-/tmp}/licium-er4-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! test -f "$implementation"
then
    echo 'not ok er4-repeated-rotation: implementation missing' >&2
    exit 1
fi

mkdir -p "$tmp/normal"
sh "$implementation" normal "$tmp/normal"

diff -u "$case_dir/expected-er4-continuations.tsv" "$tmp/normal/actual-continuations.tsv"
diff -u "$case_dir/expected-er4-restored-views.tsv" "$tmp/normal/actual-restored-views.tsv"
diff -u "$case_dir/expected-er4-state.tsv" "$tmp/normal/actual-state.tsv"

awk -F '\t' '
    NR == 1 {
        if ($0 != "epoch_id\tactive_bytes\tarchive_bytes\tcheckpoint_bytes\tunique_content_bytes\tduplicated_bytes\trestore_command_count") exit 1
        next
    }
    NF != 7 { exit 1 }
    $1 !~ /^epoch-[123]$/ { exit 1 }
    {
        for (i=2; i<=7; i++) if ($i !~ /^[0-9]+$/) exit 1
        if ($3 + 0 < 1 || $4 + 0 < 1 || $7 + 0 < 1) exit 1
        if (($3 + $4 - $5) != $6) exit 1
        if ($1 != "epoch-3" && $2 != 0) exit 1
        if ($1 == "epoch-3" && $2 + 0 < 1) exit 1
        seen[$1]++
    }
    END { if (seen["epoch-1"] != 1 || seen["epoch-2"] != 1 || seen["epoch-3"] != 1) exit 1 }
' "$tmp/normal/actual-measurements.tsv"

awk -F '\t' '
    NR == 1 {
        if ($0 != "checkpoint_duplication_ratio\tunique_content_ratio") exit 1
        next
    }
    NR == 2 {
        if ($1 !~ /^[0-9]+\.[0-9]+$/ || $2 !~ /^[0-9]+\.[0-9]+$/) exit 1
        rows++
    }
    END { if (rows != 1) exit 1 }
' "$tmp/normal/actual-ratios.tsv"

test "$(wc -l <"$tmp/normal/actual-manifests.tsv")" -eq 3
awk -F '\t' 'NF != 3 || $1 !~ /^epoch-[123]$/ || length($2) != 64 || $2 !~ /^[0-9a-f]+$/ || $3 !~ /^[0-9]+$/ { exit 1 }' "$tmp/normal/actual-manifests.tsv"
test ! -e "$tmp/normal/repository/active/epoch-1"
test ! -e "$tmp/normal/repository/active/epoch-2"
test -d "$tmp/normal/repository/active/epoch-3"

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
        echo "not ok er4-negative-$mode: mutation survived" >&2
        exit 1
    fi
    printf '%s\n' "$output" | grep -F "$marker" >/dev/null
    echo "ok er4-negative-$mode"
}

run_negative missing-link continuation-missing
run_negative cycle continuation-cycle
run_negative old-access old-epoch-accessed
run_negative view-mismatch historical-view-mismatch

echo '1 ER4 positive and 4 negative identities passed'
