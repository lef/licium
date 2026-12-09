#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: freeze normal connected separation and detect producer/binding collapse at the adapter decision
# Globals: none
# Arguments: VERIFIED_EVIDENCE MAPPING_POLICY NORMAL_MAPPING_OUTPUT
# Outputs: exact control report and E162 connected-mapping markers
# Returns: zero only when normal separation holds and both actual collapse observations are detected
# State Effects: creates and removes private mapping observations; creates NORMAL_MAPPING_OUTPUT
# Idempotency: identical verified Evidence and policy produce identical observations
set -eu

[ "$#" -eq 3 ] || { printf 'E162_MAPPING_CONTROL_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
evidence=$1
policy=$2
normal_mapping=$3
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e162-mapping-controls.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
tab=$(printf '\t')

sh "$bin_dir/adapt-protocol-evidence.sh" "$evidence" "$policy" "$normal_mapping"
sh "$bin_dir/observe-protocol-mapping.sh" "$normal_mapping" "$work/normal.tsv"
sh "$bin_dir/assert.sh" "$project_dir/expected/e162-connected-mapping.tsv" "$work/normal.tsv"
grep -Fxq "lef${tab}authenticated-as${tab}lef${tab}1${tab}adapter-a,adapter-b${tab}2${tab}binding-a,binding-b${tab}2${tab}occurrence-a,occurrence-b${tab}2${tab}provenance-a,provenance-b${tab}2${tab}0" "$work/normal.tsv"

# Producer identity is an explicit policy binding over Evidence occurrence and
# Binding, not a value inferred from the Evidence identifier. A near-miss in
# that tuple must therefore fail before a mapping is emitted.
sed "s/${tab}binding-a${tab}/${tab}binding-not-bound${tab}/" "$evidence" >"$work/wrong-binding-evidence.tsv"
if sh "$bin_dir/adapt-protocol-evidence.sh" "$work/wrong-binding-evidence.tsv" "$policy" \
    "$work/wrong-binding.mapping.tsv" >"$work/wrong-binding.out" 2>"$work/wrong-binding.err"; then
    printf 'E162_WRONG_BINDING_POLICY_ACCEPTED\n' >&2
    exit 1
fi
[ ! -s "$work/wrong-binding.mapping.tsv" ]
grep -Fxq 'E162_CAPSTONE_MAPPING_UNAVAILABLE' "$work/wrong-binding.err"

rows=$work/control-rows.tsv
: >"$rows"
for control in collapse-binding collapse-producer; do
    LICIUM_E162_MAPPING_MUTATION=$control \
        sh "$bin_dir/adapt-protocol-evidence.sh" "$evidence" "$policy" "$work/$control.mapping.tsv" >/dev/null
    sh "$bin_dir/observe-protocol-mapping.sh" "$work/$control.mapping.tsv" "$work/$control.tsv"
    case $control in
        collapse-binding)
            grep -Fxq "lef${tab}authenticated-as${tab}lef${tab}1${tab}adapter-a,adapter-b${tab}2${tab}binding-collapsed${tab}1${tab}occurrence-a,occurrence-b${tab}2${tab}provenance-a,provenance-b${tab}2${tab}0" "$work/$control.tsv"
            illegal=binding-ref-count-1
            ;;
        collapse-producer)
            grep -Fxq "lef${tab}authenticated-as${tab}lef${tab}1${tab}adapter-collapsed${tab}1${tab}binding-a,binding-b${tab}2${tab}occurrence-a,occurrence-b${tab}2${tab}provenance-a,provenance-b${tab}2${tab}0" "$work/$control.tsv"
            illegal=producer-identity-count-1
            ;;
    esac
    awk -F '\t' -v OFS='\t' -v control="$control" -v illegal="$illegal" 'NR==2 {print control,$6,$8,$10,$12,$4,$13,illegal}' "$work/$control.tsv" >>"$rows"
done

{
    printf 'control_id\tproducer_identity_count\tbinding_ref_count\toccurrence_count\tprovenance_count\tsemantic_associations\tprotocol_vocabulary_in_core\tillegal_observation\n'
    LC_ALL=C sort "$rows"
} >"$work/controls.tsv"
sh "$bin_dir/assert.sh" "$project_dir/expected/e162-connected-mapping-controls.tsv" "$work/controls.tsv"
printf 'E162_CONNECTED_MAPPING_VALID semantic_associations=1 producers=2 bindings=2 occurrences=2 provenance=2 protocol_vocabulary=0\n'
printf 'E162_CONNECTED_MAPPING_CONTROLS_VALID controls=2\n'
