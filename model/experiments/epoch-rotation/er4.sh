#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

fail()
{
    echo "er4: $1" >&2
    exit 1
}

bytes_of()
{
    wc -c <"$1" | awk '{print $1}'
}

test "$#" -eq 2 || fail usage
mode=$1
work=$2
case $mode in
    normal|missing-link|cycle|old-access|view-mismatch) ;;
    *) fail unknown-mode ;;
esac

repository=$work/repository
active=$repository/active
archive=$repository/archive
checkpoints=$work/checkpoints
prearchive=$work/pre-archive
restore=$work/restore
scratch=$work/scratch
mkdir -p "$active/epoch-3" "$archive/epoch-1" "$archive/epoch-2" "$archive/epoch-3" "$checkpoints" "$prearchive" "$restore" "$scratch"

printf 'bare\t-\talice\tlocale:ja\n' >"$prearchive/epoch-1.tsv"
{
    printf 'bare\t-\talice\tlocale:ja\n'
    printf 'occurrence\tocc-email\talice\temail:alice@example.test\n'
} >"$prearchive/epoch-2.tsv"
{
    printf 'bare\t-\talice\tlocale:ja\n'
    printf 'occurrence\tocc-email\talice\temail:alice@example.test\n'
    printf 'occurrence\tocc-role\talice\trole:operator\n'
} >"$prearchive/epoch-3.tsv"

cp "$prearchive/epoch-1.tsv" "$archive/epoch-1/state.tsv"
cp "$prearchive/epoch-2.tsv" "$archive/epoch-2/state.tsv"
cp "$prearchive/epoch-3.tsv" "$archive/epoch-3/state.tsv"

cp "$prearchive/epoch-1.tsv" "$checkpoints/epoch-1.tsv"
cp "$prearchive/epoch-1.tsv" "$checkpoints/epoch-2.tsv"
cp "$prearchive/epoch-2.tsv" "$checkpoints/epoch-3.tsv"
cp "$checkpoints/epoch-3.tsv" "$active/epoch-3/checkpoint.tsv"
printf 'occurrence\tocc-role\talice\trole:operator\n' >"$active/epoch-3/delta.tsv"

{
    printf 'epoch-1\tr-cut-1\tepoch-2\tr-genesis-2\n'
    printf 'epoch-2\tr-cut-2\tepoch-3\tr-genesis-3\n'
} >"$work/actual-continuations.tsv"

case $mode in
    missing-link)
        sed -n '1p' "$work/actual-continuations.tsv" >"$scratch/continuations.tsv"
        mv "$scratch/continuations.tsv" "$work/actual-continuations.tsv"
        ;;
    cycle)
        printf 'epoch-3\tr-cut-3\tepoch-1\tr-genesis-1\n' >>"$work/actual-continuations.tsv"
        ;;
esac

if awk -F '\t' '$1 == "epoch-3" && $3 == "epoch-1" { found=1 } END { exit !found }' "$work/actual-continuations.tsv"
then
    fail continuation-cycle
fi
continuation_count=$(wc -l <"$work/actual-continuations.tsv" | awk '{print $1}')
test "$continuation_count" -eq 2 || fail continuation-missing
awk -F '\t' '
    NR == 1 && ($1 != "epoch-1" || $3 != "epoch-2") { exit 1 }
    NR == 2 && ($1 != "epoch-2" || $3 != "epoch-3") { exit 1 }
' "$work/actual-continuations.tsv" || fail continuation-missing

if test "$mode" = old-access
then
    printf '%s\n' "$active/epoch-1" >"$work/access-log"
    fail old-epoch-accessed
fi

for epoch in epoch-1 epoch-2 epoch-3
do
    state=$archive/$epoch/state.tsv
    hash=$(sha256sum "$state" | awk '{print $1}')
    bytes=$(bytes_of "$state")
    printf '%s\t%s\t%s\n' "$epoch" "$hash" "$bytes" >>"$work/actual-manifests.tsv"
done

if test "$mode" = view-mismatch
then
    printf 'occurrence\tocc-corrupt\talice\tcorrupt:value\n' >>"$archive/epoch-2/state.tsv"
fi

: >"$work/actual-restored-views.tsv"
restore_match_count=0
for spec in 'epoch-1:r-cut-1' 'epoch-2:r-cut-2' 'epoch-3:r-cut-3'
do
    epoch=${spec%%:*}
    root_id=${spec#*:}
    cp "$archive/$epoch/state.tsv" "$restore/$epoch.tsv"
    if ! cmp "$prearchive/$epoch.tsv" "$restore/$epoch.tsv" >/dev/null
    then
        fail historical-view-mismatch
    fi
    restore_match_count=$((restore_match_count + 1))
    awk -v epoch="$epoch" -v root_id="$root_id" 'BEGIN { FS=OFS="\t" } { print epoch,root_id,$1,$2,$3,$4 }' "$restore/$epoch.tsv" >>"$work/actual-restored-views.tsv"
done

printf 'epoch_id\tactive_bytes\tarchive_bytes\tcheckpoint_bytes\tunique_content_bytes\tduplicated_bytes\trestore_command_count\n' >"$work/actual-measurements.tsv"
archive_total=0
checkpoint_total=0
unique_total=0
duplicated_total=0
for epoch in epoch-1 epoch-2 epoch-3
do
    archive_bytes=$(bytes_of "$archive/$epoch/state.tsv")
    checkpoint_bytes=$(bytes_of "$checkpoints/$epoch.tsv")
    {
        cat "$archive/$epoch/state.tsv"
        cat "$checkpoints/$epoch.tsv"
    } | sort -u >"$scratch/$epoch-unique.tsv"
    unique_bytes=$(bytes_of "$scratch/$epoch-unique.tsv")
    duplicated_bytes=$((archive_bytes + checkpoint_bytes - unique_bytes))
    if test "$epoch" = epoch-3
    then
        active_bytes=$(( $(bytes_of "$active/epoch-3/checkpoint.tsv") + $(bytes_of "$active/epoch-3/delta.tsv") ))
    else
        active_bytes=0
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t1\n' "$epoch" "$active_bytes" "$archive_bytes" "$checkpoint_bytes" "$unique_bytes" "$duplicated_bytes" >>"$work/actual-measurements.tsv"
    archive_total=$((archive_total + archive_bytes))
    checkpoint_total=$((checkpoint_total + checkpoint_bytes))
    unique_total=$((unique_total + unique_bytes))
    duplicated_total=$((duplicated_total + duplicated_bytes))
done

{
    printf 'checkpoint_duplication_ratio\tunique_content_ratio\n'
    awk -v duplicated="$duplicated_total" -v checkpoint="$checkpoint_total" -v unique="$unique_total" -v total="$((archive_total + checkpoint_total))" 'BEGIN { printf "%.6f\t%.6f\n", duplicated/checkpoint, unique/total }'
} >"$work/actual-ratios.tsv"

old_active_count=0
test -e "$active/epoch-1" && old_active_count=$((old_active_count + 1))
test -e "$active/epoch-2" && old_active_count=$((old_active_count + 1))
{
    printf 'archive-count\t3\n'
    printf 'continuation-count\t%s\n' "$continuation_count"
    printf 'continuation-valid\t1\n'
    printf 'current-epoch\tepoch-3\n'
    printf 'old-active-count\t%s\n' "$old_active_count"
    printf 'restore-match-count\t%s\n' "$restore_match_count"
} >"$work/actual-state.tsv"
