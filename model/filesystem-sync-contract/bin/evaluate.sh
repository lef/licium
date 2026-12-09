#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/evaluation.md
# Description: evaluate complete Root views and explicit Publication acceptance input
# Globals: SYNC_BACKEND may select the E74-E80 backend command
# Arguments: root-view PEER ROOT_ID or publication-status PEER PUBLICATION_ID ACCEPTED_FILE
# Outputs: selected member rows or a normalized Publication status
# Returns: zero only for a complete Root or stored Publication with explicit status input
# State Effects: creates and removes temporary read-only evaluation files
# Idempotency: identical Repository state and explicit inputs yield identical output
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
backend=${SYNC_BACKEND:-"$project_root/../six-peer-conflict/bin/backend.sh"}

fail() {
    printf '%s%s\n' "$1" "${2:+: $2}" >&2
    exit 1
}

root_view() {
    _evaluate_peer="$1"
    _evaluate_root="$2"
    _evaluate_work=$(mktemp -d)
    trap 'rm -rf "$_evaluate_work"' EXIT HUP INT TERM
    "$backend" export "$_evaluate_peer" >"$_evaluate_work/objects.tsv"
    _evaluate_members=$(awk -F '\t' -v id="$_evaluate_root" \
        '$1==id && $2=="root" { print $9; exit }' "$_evaluate_work/objects.tsv")
    [ -n "$_evaluate_members" ] || fail SYNC_ROOT_UNAVAILABLE "$_evaluate_root"
    printf '%s\n' "$_evaluate_members" | tr ',' '\n' >"$_evaluate_work/members.ids"
    while IFS= read -r _evaluate_member; do
        awk -F '\t' -v id="$_evaluate_member" '$1==id { found=1 } END { exit found ? 0 : 1 }' \
            "$_evaluate_work/objects.tsv" || fail SYNC_ROOT_UNAVAILABLE "$_evaluate_root"
    done <"$_evaluate_work/members.ids"
    awk -F '\t' '
        FILENAME == ARGV[1] { member[$1]=1; next }
        ($1 in member) && $2=="fact" { print $1 "\t" $5 }
    ' "$_evaluate_work/members.ids" "$_evaluate_work/objects.tsv" | LC_ALL=C sort
    rm -rf "$_evaluate_work"
    trap - EXIT HUP INT TERM
}

publication_status() {
    _evaluate_peer="$1"
    _evaluate_publication="$2"
    _evaluate_accepted="$3"
    [ -f "$_evaluate_accepted" ] || fail SYNC_ACCEPTANCE_INPUT_MISSING
    _evaluate_work=$(mktemp -d)
    trap 'rm -rf "$_evaluate_work"' EXIT HUP INT TERM
    "$backend" export "$_evaluate_peer" >"$_evaluate_work/objects.tsv"
    awk -F '\t' -v id="$_evaluate_publication" \
        '$1==id && $2=="publication" { found=1 } END { exit found ? 0 : 1 }' \
        "$_evaluate_work/objects.tsv" ||
        fail SYNC_PUBLICATION_MISSING "$_evaluate_publication"
    if grep -Fqx "$_evaluate_publication" "$_evaluate_accepted"; then
        printf '%s\n' accepted
    else
        printf '%s\n' stored-not-accepted
    fi
    rm -rf "$_evaluate_work"
    trap - EXIT HUP INT TERM
}

case "${1:-}" in
    root-view) [ "$#" -eq 3 ] || fail SYNC_EVALUATE_USAGE root-view; root_view "$2" "$3" ;;
    publication-status)
        [ "$#" -eq 4 ] || fail SYNC_EVALUATE_USAGE publication-status
        publication_status "$2" "$3" "$4"
        ;;
    *) fail SYNC_EVALUATE_USAGE 'root-view|publication-status' ;;
esac
