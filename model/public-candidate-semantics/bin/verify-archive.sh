#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: seal, detach, verify, restore, and replay the complete E163 fixture closure
# Globals: LICIUM_MUTATION selects MV09/MV10; LICIUM_ARCHIVE_EVIDENCE_DIR exports actual state observations
# Arguments: optional OUTPUT_FILE
# Outputs: E163 replay relation, optional state/publication evidence, and E163_ARCHIVE_VALID in normal mode
# Returns: zero only for complete detached replay and exact negative controls
# State Effects: creates and removes fresh temporary source/archive/restore trees
# Idempotency: repeated runs produce the same semantic report; integrity hashes are observations only
set -eu

[ "$#" -le 1 ] || { printf 'E163_ARCHIVE_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
out_file=${1:-/dev/stdout}
evidence_dir=${LICIUM_ARCHIVE_EVIDENCE_DIR:-}
mutation=${LICIUM_MUTATION:-none}
case $mutation in none|MV09|MV10) ;; *) printf 'E163_MUTATION_INVALID: %s\n' "$mutation" >&2; exit 2;; esac
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e163.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work/source/fixtures" "$work/archive"
cp "$project_dir"/fixtures/*.tsv "$work/source/fixtures/"
printf 'current\troot-current\nheadset\troot-current\n' >"$work/state.tsv"
printf 'transition\taction\troot_ref\nrestore\tno-publication\t-\n' >"$work/publication.tsv"

logical_closure_valid() {
    dir=$1
    while IFS="$(printf '\t')" read -r role ref required; do
        [ "$role" = object_role ] && continue
        [ "$required" = 1 ] || continue
        case $role in
            context) awk -F '\t' -v r="$ref" 'NR>1 && $1==r {ok=1} END {exit !ok}' "$dir/e159-contexts.tsv" ;;
            definition) awk -F '\t' -v r="$ref" 'NR>1 && $1==r {ok=1} END {exit !ok}' "$dir/e161-definitions.tsv" ;;
            evidence) awk -F '\t' -v r="$ref" 'NR>1 && $1==r {ok=1} END {exit !ok}' "$dir/e162-evidence-mappings.tsv" ;;
            receipt) awk -F '\t' -v r="$ref" 'NR>1 && $1==r {ok=1} END {exit !ok}' "$dir/e161-receipts.tsv" ;;
            root) awk -F '\t' -v r="$ref" 'NR>1 && $3==r {ok=1} END {exit !ok}' "$dir/e162-heads.tsv" ;;
            semantics) awk -F '\t' -v r="$ref" 'NR>1 && $1==r {ok=1} END {exit !ok}' "$dir/e156-semantics-objects.tsv" ;;
            *) return 1 ;;
        esac || return 1
    done <"$dir/e163-archive-closure.tsv"
}

seal_tree() {
    source_dir=$1
    archive_dir=$2
    mkdir -p "$archive_dir/fixtures"
    cp "$source_dir"/*.tsv "$archive_dir/fixtures/"
    {
        printf 'path\tsha256\n'
        find "$archive_dir/fixtures" -type f -name '*.tsv' -print |
            LC_ALL=C sort | while IFS= read -r path; do
                hash=$(openssl dgst -sha256 "$path" | awk '{print $NF}')
                printf 'fixtures/%s\t%s\n' "$(basename "$path")" "$hash"
            done
    } >"$archive_dir/manifest.tsv"
}

verify_tree() {
    archive_dir=$1
    [ -f "$archive_dir/manifest.tsv" ] || return 1
    expected_paths="$work/expected-paths.tsv"
    actual_paths="$work/actual-paths.tsv"
    awk -F '\t' 'NR>1 {print $1}' "$archive_dir/manifest.tsv" >"$expected_paths"
    find "$archive_dir/fixtures" -type f -name '*.tsv' -print |
        sed "s#^$archive_dir/##" | LC_ALL=C sort >"$actual_paths"
    cmp -s "$expected_paths" "$actual_paths" || return 1
    while IFS="$(printf '\t')" read -r path expected_hash; do
        [ "$path" = path ] && continue
        [ -f "$archive_dir/$path" ] || return 1
        actual_hash=$(openssl dgst -sha256 "$archive_dir/$path" | awk '{print $NF}')
        [ "$actual_hash" = "$expected_hash" ] || return 1
    done <"$archive_dir/manifest.tsv"
    logical_closure_valid "$archive_dir/fixtures"
}

LICIUM_MUTATION=none LICIUM_FIXTURE_DIR="$work/source/fixtures" sh "$bin_dir/evaluate-posix.sh" "$work/pre"
logical_closure_valid "$work/source/fixtures"
seal_tree "$work/source/fixtures" "$work/archive/good"
verify_tree "$work/archive/good"
rm -rf "$work/source"
mkdir -p "$work/restore"
cp -R "$work/archive/good/." "$work/restore/"
verify_tree "$work/restore"
LICIUM_MUTATION=none LICIUM_FIXTURE_DIR="$work/restore/fixtures" sh "$bin_dir/evaluate-posix.sh" "$work/post"

for name in e158-diagnostic-envelope e159-identities e160-delegation-results e160-domain-selection; do
    cmp "$work/pre/$name.tsv" "$work/post/$name.tsv"
done
grep -Fxq "current$(printf '\t')root-current" "$work/state.tsv"
grep -Fxq "headset$(printf '\t')root-current" "$work/state.tsv"

cp -R "$work/archive/good" "$work/archive/wrong"
printf 'tamper\n' >>"$work/archive/wrong/fixtures/e159-values.tsv"
if verify_tree "$work/archive/wrong"; then
    printf 'E163_WRONG_ARCHIVE_ACCEPTED\n' >&2
    exit 1
fi

cp -R "$work/archive/good" "$work/archive/missing"
rm "$work/archive/missing/fixtures/e159-contexts.tsv"
if verify_tree "$work/archive/missing"; then
    printf 'E163_MISSING_INPUT_ACCEPTED\n' >&2
    exit 1
fi

# MV09 is injected at the restore/publication transition itself. The report
# below reads this state; it does not synthesize a different current value.
if [ "$mutation" = MV09 ]; then
    awk -F '\t' 'NR>1 && $1=="after-merge" && $3=="root-merge" && $5==1 {ok=1} END{exit !ok}' \
        "$work/restore/fixtures/e162-heads.tsv"
    printf 'current\troot-merge\nheadset\troot-merge\n' >"$work/state.tsv"
    printf 'transition\taction\troot_ref\nrestore\timplicit-publication\troot-merge\n' >"$work/publication.tsv"
fi

# The normal resolution is a typed failure with no evaluation. MV10 mutates
# that decision to the explicit current Root and executes the resulting View.
printf 'case_id\tresolution\troot_ref\tevaluation_status\tidentity_relations\nmissing-historical-input\ttyped-failure\t-\tnot-evaluated\t0\n' \
    >"$work/historical-resolution.tsv"
if [ "$mutation" = MV10 ]; then
    LICIUM_MUTATION=none LICIUM_FIXTURE_DIR="$project_dir/fixtures" \
        sh "$bin_dir/evaluate-posix.sh" "$work/current-substitution" >/dev/null
    current_view_count=$(awk 'END{print NR-1}' "$work/current-substitution/e159-identities.tsv")
    [ "$current_view_count" -gt 0 ]
    printf 'case_id\tresolution\troot_ref\tevaluation_status\tidentity_relations\nmissing-historical-input\tcurrent-substitution\troot-current\tevaluated\t%s\n' \
        "$current_view_count" >"$work/historical-resolution.tsv"
fi

current_after=$(awk -F '\t' '$1=="current" {print $2}' "$work/state.tsv")
headset_after=$(awk -F '\t' '$1=="headset" {print $2}' "$work/state.tsv")
missing_resolution=$(awk -F '\t' 'NR==2 {print $2}' "$work/historical-resolution.tsv")
case $missing_resolution in
    typed-failure) missing_status=HISTORICAL_INPUT_MISSING ;;
    current-substitution) missing_status=current-substitution ;;
    *) printf 'E163_HISTORICAL_RESOLUTION_INVALID\n' >&2; exit 1 ;;
esac

if [ -n "$evidence_dir" ]; then
    [ ! -e "$evidence_dir" ] || { printf 'E163_EVIDENCE_DIR_NOT_FRESH\n' >&2; exit 73; }
    mkdir -p "$evidence_dir"
    cp "$work/state.tsv" "$evidence_dir/state.tsv"
    cp "$work/publication.tsv" "$evidence_dir/publication.tsv"
    cp "$work/historical-resolution.tsv" "$evidence_dir/historical-resolution.tsv"
    if [ -d "$work/current-substitution" ]; then
        cp "$work/current-substitution/e159-identities.tsv" "$evidence_dir/substituted-view.tsv"
        cp "$work/current-substitution/e159-context-controls.tsv" "$evidence_dir/substituted-status.tsv"
    fi
fi

{
    printf 'case_id\tstatus\tidentity_view\tdelegation_relations\tdiagnostics\tprovenance\tcurrent_after\theadset_after\n'
    printf 'complete-detached-restore\treplayed\tbyte-identical\tbyte-identical\tbyte-identical\tbyte-identical\t%s\t%s\n' "$current_after" "$headset_after"
    printf 'missing-historical-input\trejected\t%s\t-\t-\t-\troot-current\troot-current\n' "$missing_status"
    printf 'wrong-archive\trejected\tARCHIVE_CLOSURE_MISMATCH\t-\t-\t-\troot-current\troot-current\n'
} >"$out_file"

if [ "$mutation" = none ]; then
    printf 'E163_ARCHIVE_VALID\n'
fi
