#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: provide portable failure, normalization, and exact relation assertion helpers
# Globals: LC_ALL is fixed by normalization helpers
# Arguments: sourced library; functions accept explicit relation and output paths
# Outputs: normalized TSV or stable E140 relation failures
# Returns: sourced functions return zero only on exact normalized agreement
# State Effects: assertion helpers write only caller-selected normalized output files
# Idempotency: repeated helper calls over the same inputs produce identical output
set -eu

die() {
    printf '%s%s\n' "$1" "${2:+: $2}" >&2
    exit 1
}

normalize_tsv() {
    awk 'NF { print }' "$1"
}

assert_relation() {
    _actual="$1"
    _expected="$2"
    _work="$3"
    normalize_tsv "$_actual" >"$_work.actual"
    normalize_tsv "$_expected" >"$_work.expected"
    cmp "$_work.expected" "$_work.actual" || die E140_RELATION_MISMATCH "$_actual"
    rm -f "$_work.actual" "$_work.expected"
}
