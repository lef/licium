#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: evidence-generator
# SPEC: specs/testing.md
# Description: generate the exact inherited-suite Git-object inventory from frozen baseline bindings
# Globals: none
# Arguments: REPOSITORY BINDINGS_FIXTURE ROOTS_FIXTURE OUTFILE
# Outputs: OUTFILE containing every declared inherited-suite leaf path and object ID
# Returns: zero only when all binding rows expand successfully
# State Effects: creates and removes a fresh temporary directory and replaces OUTFILE
# Idempotency: unchanged bindings, roots, and Git objects produce byte-identical output
set -eu

[ "$#" -eq 4 ] || { printf 'E164_IMPACT_FREEZE_USAGE\n' >&2; exit 2; }
repo=$1
bindings=$2
roots=$3
outfile=$4
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
helper=$bin_dir/verify-impact-inventory.sh
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e164-freeze.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
tab=$(printf '\t')

awk -F '\t' '
    NR == 1 {
        if ($0 != "suite_id\tbaseline_revision\tevidence_revision\tevidence_path\tevidence_marker\tevidence_sid") exit 2
        next
    }
    NF != 6 || seen[$1]++ { exit 3 }
    { print $1 "\t" $2 }
' "$bindings" >"$work/bindings" || {
    printf 'E164_IMPACT_BINDINGS_INVALID\n' >&2
    exit 1
}

while IFS="$tab" read -r suite baseline; do
    "$helper" "$repo" "$baseline" "$suite" "$roots" "$work/$suite.tsv"
done <"$work/bindings"

{
    printf 'suite_id\tpath\tmode\tobject_type\tobject_id\n'
    for inventory in "$work"/*.tsv; do
        sed '1d' "$inventory"
    done | LC_ALL=C sort
} >"$work/report.tsv"
mv "$work/report.tsv" "$outfile"
printf 'E164_IMPACT_INVENTORY_FROZEN\trows=%s\n' "$(awk 'END { print NR - 1 }' "$outfile")"
