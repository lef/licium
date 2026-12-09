#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: domain
# SPEC: specs/testing.md
# Description: compare independently generated POSIX and SQLite portable relations in both declared backend directions
# Globals: LICIUM_MUTATION may select the MV07 comparison-input mutation
# Arguments: POSIX_DIR SQLITE_DIR OUTFILE
# Outputs: one sorted E161 portability summary and one success marker
# Returns: zero only when inputs are complete and the comparison relation is produced
# State Effects: creates OUTFILE and removes one private normalization directory
# Idempotency: identical actual input directories produce the same summary bytes
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 3 ] || { printf 'E161_PORTABILITY_USAGE\n' >&2; exit 2; }
posix_dir=$1
sqlite_dir=$2
outfile=$3
mutation=${LICIUM_MUTATION:-none}
case $mutation in none|MV07) ;; *) printf 'E161_PORTABILITY_MUTATION_INVALID: %s\n' "$mutation" >&2; exit 2;; esac
[ -d "$posix_dir" ] && [ -d "$sqlite_dir" ] || { printf 'E161_PORTABILITY_INPUT_DIR_MISSING\n' >&2; exit 1; }
[ ! -e "$outfile" ] || { printf 'E161_PORTABILITY_OUTPUT_NOT_FRESH\n' >&2; exit 73; }

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
cases=$project/fixtures/e161-backend-cases.tsv
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e161-portability.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
body=$work/summary.tsv

reports='e159-identities e159-context-controls e160-delegation-results e160-domain-selection e161-evolution'
for report_name in $reports; do
    [ -f "$posix_dir/$report_name.tsv" ] && [ -f "$sqlite_dir/$report_name.tsv" ] || {
        printf 'E161_PORTABILITY_REPORT_MISSING: %s\n' "$report_name" >&2
        exit 1
    }
done

normalize() {
    normalize_source=$1
    normalize_target=$2
    normalize_order=$3
    {
        sed -n '1p' "$normalize_source"
        if [ "$normalize_order" = reverse ]; then
            sed -n '2,$p' "$normalize_source" | LC_ALL=C sort -r
        else
            sed -n '2,$p' "$normalize_source" | LC_ALL=C sort
        fi
    } >"$normalize_target"
}

portable_category() {
    portable_case=$1
    portable_left=$2
    portable_right=$3
    portable_category_name=$4
    shift 4
    portable_equal=1
    for portable_report in "$@"; do
        portable_left_normal=$work/$portable_case.$portable_category_name.$portable_report.left
        portable_right_normal=$work/$portable_case.$portable_category_name.$portable_report.right
        normalize "$portable_left/$portable_report.tsv" "$portable_left_normal" normal
        portable_order=normal
        if [ "$mutation" = MV07 ] && [ "$portable_case" = flat-to-sqlite ] &&
           [ "$portable_report" = e159-identities ]; then
            portable_order=reverse
        fi
        normalize "$portable_right/$portable_report.tsv" "$portable_right_normal" "$portable_order"
        cmp -s "$portable_left_normal" "$portable_right_normal" || portable_equal=0
    done
    if [ "$portable_equal" -eq 1 ]; then
        printf 'byte-identical\n'
    else
        printf 'portable-drift\n'
    fi
}

backend_local_excluded() {
    backend_local_pattern='cache|transfer-state|transfer-receipt|backend-binding|backend-capability'
    backend_local_pattern=$backend_local_pattern'|accepted_binding|executor_capability|prepared_id|sync-session'
    if grep -Eiq "$backend_local_pattern" \
        "$posix_dir/e159-identities.tsv" "$posix_dir/e159-context-controls.tsv" \
        "$posix_dir/e160-delegation-results.tsv" "$posix_dir/e160-domain-selection.tsv" \
        "$posix_dir/e161-evolution.tsv" "$sqlite_dir/e159-identities.tsv" \
        "$sqlite_dir/e159-context-controls.tsv" "$sqlite_dir/e160-delegation-results.tsv" \
        "$sqlite_dir/e160-domain-selection.tsv" "$sqlite_dir/e161-evolution.tsv"; then
        printf '0\n'
    else
        printf '1\n'
    fi
}

sed -n '2,$p' "$cases" |
while IFS="$(printf '\t')" read -r case_id origin receiver _root _definition _context _semantics; do
    case $origin:$receiver in
        flat-file:sqlite) left=$posix_dir; right=$sqlite_dir ;;
        sqlite:flat-file) left=$sqlite_dir; right=$posix_dir ;;
        *) printf 'E161_PORTABILITY_BACKEND_DIRECTION_INVALID: %s\n' "$case_id" >&2; exit 1 ;;
    esac
    result=$(portable_category "$case_id" "$left" "$right" result \
        e159-identities e159-context-controls e160-delegation-results \
        e160-domain-selection e161-evolution)
    diagnostics=$(portable_category "$case_id" "$left" "$right" diagnostics \
        e159-context-controls e160-delegation-results e161-evolution)
    provenance=$(portable_category "$case_id" "$left" "$right" provenance \
        e159-identities e160-delegation-results e160-domain-selection)
    local_excluded=$(backend_local_excluded)
    verdict=portable-equal
    if [ "$result" != byte-identical ] || [ "$diagnostics" != byte-identical ] ||
       [ "$provenance" != byte-identical ] || [ "$local_excluded" -ne 1 ]; then
        verdict=portable-drift
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$case_id" "$result" "$diagnostics" "$provenance" "$local_excluded" "$verdict"
done >"$body"

{
    printf 'case_id\tportable_result\tportable_diagnostics\tportable_provenance\tbackend_local_excluded\tverdict\n'
    LC_ALL=C sort "$body"
} >"$outfile"

printf 'E161_PORTABILITY_VALID\n'
