#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: join the retained 14-suite authority by reference with the E156-E164 capstone addition
# Globals: none
# Arguments: none
# Outputs: exact inventory counts and E164_LIVING_TESTS_VALID
# Returns: zero only for a closed 14-reference plus one-addition inventory
# State Effects: creates and removes one temporary joined inventory
# Idempotency: repeated joins of the same manifests are byte-identical
set -eu

[ "$#" -eq 0 ] || { printf 'E164_LIVING_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_dir=$(CDPATH='' cd -- "$project_dir/../.." && pwd)
source_manifest=$repo_dir/model/core-v1-integration/fixtures/living-tests.tsv
addition=$project_dir/fixtures/living-test-addition.tsv
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e164-living.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

[ "$(awk 'END{print NR-1}' "$source_manifest")" -eq 14 ]
[ "$(awk -F '\t' 'NR>1 && $1=="reference" {n++} END{print n+0}' "$addition")" -eq 14 ]
[ "$(awk -F '\t' 'NR>1 && $1=="addition" {n++} END{print n+0}' "$addition")" -eq 1 ]

awk -F '\t' 'NR>1 {print $1}' "$source_manifest" | LC_ALL=C sort >"$work/source.ids"
awk -F '\t' 'NR>1 && $1=="reference" {print $4}' "$addition" | LC_ALL=C sort >"$work/reference.ids"
cmp "$work/source.ids" "$work/reference.ids"

awk -F '\t' '
    NR==FNR && NR>1 {source[$1]=$0; next}
    FNR==1 {next}
    $1=="reference" {
        if (!($4 in source) || $2!=$4 || $3!="model/core-v1-integration/fixtures/living-tests.tsv" ||
            $5!="@source" || $6!="@source" || $7!="@source" || $8!="@source" ||
            $9!="@source" || $10!="@source" || $11!="@source" || $12!="inherited-by-reference") exit 1
        seen[$4]++
    }
    $1=="addition" {
        if ($2!="public-candidate-semantics" || $5!="model/public-candidate-semantics/verify-all.sh" ||
            $6!="E156-E164" || $11!="integration" || $12!="expected-first") exit 1
        additions++
    }
    END {
        for (id in source) if (seen[id]!=1) exit 1
        if (additions!=1) exit 1
    }
' "$source_manifest" "$addition"

[ -f "$repo_dir/model/public-candidate-semantics/verify-all.sh" ]
awk -F '\t' 'NR>1 {count[$3]++} END {
    if(count["quick"]!=1 || count["integration"]!=2 || count["extended"]!=10 || count["extended-heavy"]!=2) exit 1
}' "$project_dir/fixtures/impact-roots.tsv"

printf 'E164_LIVING_TESTS_VALID\tretained-references=14\tcapstone=1\theavy-runs=0\n'
