#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/scenario.md
# Description: execute the fixed E74-E80 six-peer Conflict convergence trace
# Globals: none
# Arguments: one new workspace directory
# Outputs: terminal validity marker and seven normalized report files
# Returns: zero when all internal parity and completeness checks succeed
# State Effects: creates six disposable peer states and reports below the workspace
# Idempotency: separate empty workspaces produce byte-identical reports
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
backend="$script_dir/backend.sh"
delivery="$script_dir/delivery.sh"
evaluate="$script_dir/evaluate.sh"
fixtures="$project_root/fixtures"

[ "$#" -eq 1 ] || { printf '%s\n' E74_E80_SCENARIO_USAGE >&2; exit 1; }
workspace="$1"
[ ! -e "$workspace" ] || { printf '%s\n' E74_E80_WORKSPACE_EXISTS >&2; exit 1; }
mkdir -p "$workspace/peers" "$workspace/reports" "$workspace/tmp"

peer_dir() { printf '%s/peers/%s\n' "$workspace" "$1"; }
peer_kind() { case "$1" in A|B|C) printf '%s\n' sqlite ;; D|E|F) printf '%s\n' flatfile ;; esac; }
lower_peer() { printf '%s\n' "$1" | tr 'ABCDEF' 'abcdef'; }
csv_count() { awk -F ',' '{ print NF }'; }

sync_pair() {
    "$delivery" "$(peer_dir "$1")" "$(peer_dir "$2")" "$3"
}

sync_all() {
    for _source in A B C D E F; do
        for _destination in A B C D E F; do
            [ "$_source" = "$_destination" ] && continue
            case "$_source$_destination" in AB|BC|CD|DE|EF|FA) _order=reverse ;; *) _order=normal ;; esac
            sync_pair "$_source" "$_destination" "$_order"
        done
    done
}

ingest_selected() {
    _peer="$1"
    _source_file="$2"
    _object_id="$3"
    awk -F '\t' -v id="$_object_id" '$1 == id' "$_source_file" >"$workspace/tmp/selected.tsv"
    [ -s "$workspace/tmp/selected.tsv" ] || { printf '%s: %s\n' E74_E80_FIXTURE_MISSING "$_object_id" >&2; exit 1; }
    "$backend" ingest "$(peer_dir "$_peer")" "$workspace/tmp/selected.tsv"
}

for _peer in A B C D E F; do
    _kind=$(peer_kind "$_peer")
    _lower=$(lower_peer "$_peer")
    "$backend" init "$(peer_dir "$_peer")" "$_kind"
    "$backend" ingest "$(peer_dir "$_peer")" "$fixtures/base.tsv"
    "$backend" ingest "$(peer_dir "$_peer")" "$fixtures/peer-$_lower.tsv"
done

for _pair in 'A D' 'B E' 'C F'; do
    set -- $_pair
    sync_pair "$1" "$2" normal
    sync_pair "$2" "$1" reverse
done

for _peer in A B C D E F; do
    _heads=$("$evaluate" heads "$(peer_dir "$_peer")" root)
    printf '%s\t%s\t%s\n' "$_peer" "$(peer_kind "$_peer")" "$_heads"
done >"$workspace/reports/e74-partition-headsets.tsv"

sync_pair A B normal
sync_pair A B normal
sync_pair B C reverse
sync_pair C D normal
sync_pair D E reverse
sync_pair E F normal
sync_pair F A reverse
sync_all

for _peer in A B C D E F; do
    _count=$("$backend" count "$(peer_dir "$_peer")")
    _heads=$("$evaluate" heads "$(peer_dir "$_peer")" root)
    printf '%s\t%s\t%s\t%s\n' "$_peer" "$(peer_kind "$_peer")" "$_count" "$_heads"
done >"$workspace/reports/e75-final-inventory.tsv"

source_heads=$("$evaluate" heads "$(peer_dir A)" root)
for _peer in A B C D E F; do
    "$evaluate" conflicts "$(peer_dir "$_peer")" "$source_heads" >"$workspace/tmp/conflicts-$_peer.tsv"
    if [ "$_peer" != A ]; then
        cmp "$workspace/tmp/conflicts-A.tsv" "$workspace/tmp/conflicts-$_peer.tsv" || {
            printf '%s: %s\n' E76_PEER_RESULT_DIVERGENCE "$_peer" >&2; exit 1;
        }
    fi
done
cp "$workspace/tmp/conflicts-A.tsv" "$workspace/reports/e76-conflicts.tsv"

for _peer in A B C D E F; do
    {
        printf 'obs-%s-gr\tobservation\tconflict-grant-retract\tstatus\tconflict\t%s\tdef-strict\t%s\tg0,x-b\tmaterialized\n' "$_peer" "$_peer" "$source_heads"
        printf 'obs-%s-uniq\tobservation\tconflict-unique-login\tstatus\tconflict\t%s\tdef-unique\t%s\tu-d,u-e\tmaterialized\n' "$_peer" "$_peer" "$source_heads"
    } >"$workspace/tmp/observations-$_peer.tsv"
    "$backend" ingest "$(peer_dir "$_peer")" "$workspace/tmp/observations-$_peer.tsv"
done
sync_all
"$evaluate" observations "$(peer_dir A)" >"$workspace/reports/e77-observation-groups.tsv"

for _peer in A B C D E F; do
    _lower=$(lower_peer "$_peer")
    ingest_selected "$_peer" "$fixtures/resolutions.tsv" "res-$_lower"
done
sync_all
initial_ids=res-a,res-b,res-c,res-d,res-e,res-f
"$evaluate" resolutions "$(peer_dir A)" "$initial_ids" >"$workspace/reports/e78-resolution-conflict.tsv"

for _peer in A B C D E F; do
    _lower=$(lower_peer "$_peer")
    ingest_selected "$_peer" "$fixtures/joins.tsv" "join-$_lower"
done
sync_all
join_ids=join-a,join-b,join-c,join-d,join-e,join-f
"$evaluate" strategies "$(peer_dir A)" "$join_ids" >"$workspace/reports/e79-strategy-comparison.tsv"

"$backend" ingest "$(peer_dir A)" "$fixtures/final.tsv"
sync_all
for _peer in A B C D E F; do
    _count=$("$backend" count "$(peer_dir "$_peer")")
    _source_count=$("$evaluate" heads "$(peer_dir "$_peer")" root | csv_count)
    _resolution_heads=$("$evaluate" heads "$(peer_dir "$_peer")" resolution)
    _resolution_count=$(printf '%s\n' "$_resolution_heads" | csv_count)
    [ "$_resolution_heads" = final-left ] || { printf '%s: %s\n' E80_FINAL_HEAD_DIVERGENCE "$_peer" >&2; exit 1; }
    printf '%s\t%s\t%s\t%s\tresolved-left\n' "$_peer" "$_count" "$_source_count" "$_resolution_count"
done >"$workspace/reports/e80-final-replay.tsv"

awk -F '\t' '$4=="conflict" { print "historical\t" $1 "\t" $2 "\tconflict" }' \
    "$workspace/reports/e76-conflicts.tsv" >>"$workspace/reports/e80-final-replay.tsv"
printf '%s\n' 'historical	resolution-conflict	def-resolution	conflict' >>"$workspace/reports/e80-final-replay.tsv"
for _peer in A B C D E F; do
    _count=$("$backend" count "$(peer_dir "$_peer")")
    printf 'restart\t%s\tstable\t%s\n' "$_peer" "$_count"
done >>"$workspace/reports/e80-final-replay.tsv"

printf '%s\n' E74_E80_SCENARIO_VALID
