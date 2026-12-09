#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/testing.md
# Description: derive exact baseline-to-candidate changed-path bindings from Git objects
# Globals: none
# Arguments: BASE_REV CURRENT_REV fresh OUTFILE
# Outputs: sorted eight-column changed-path disposition relation
# Returns: zero only when every changed path maps to one declared RUN closure
# State Effects: creates only the requested fresh output file
# Idempotency: the same exact commits produce byte-identical output
set -eu

[ "$#" -eq 3 ] || { printf 'E169_IMPACT_FREEZE_USAGE\n' >&2; exit 2; }
base=$1
current=$2
out=$3
[ ! -e "$out" ] || { printf 'E169_IMPACT_FREEZE_OUTFILE_NOT_FRESH\n' >&2; exit 73; }
repo=$(git rev-parse --show-toplevel)
base=$(git -C "$repo" rev-parse "$base^{commit}")
current=$(git -C "$repo" rev-parse "$current^{commit}")
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e169-impact-freeze.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
self_path=model/cross-product-semantic-coherence/expected/impact-changed-paths.tsv
rows=$work/rows.tsv
: >"$rows"

git -C "$repo" diff --name-status --no-renames "$base" "$current" >"$work/changed.tsv"
while IFS="$(printf '\t')" read -r status path extra; do
    [ -z "${extra:-}" ] || { printf 'E169_IMPACT_RENAME_UNSUPPORTED: %s\n' "$path" >&2; exit 1; }
    case $status in A|M) ;; *) printf 'E169_IMPACT_STATUS_UNSUPPORTED: %s %s\n' "$status" "$path" >&2; exit 1 ;; esac
    case $path in
        model/cross-product-semantic-coherence/*)
            closure=cross-product-semantic-coherence
            entrypoint=model/cross-product-semantic-coherence/bin/verify-all.sh
            reason=new-or-changed-component-path
            ;;
        model/PLAN-E165-E169.md|model/ACCEPTANCE-E165-E169.md|model/TDD-E165-E169.md|model/RESULTS-E165-E169.md|model/RESULTS-E165-E169.en.md|model/EXIT-AUDIT-E165-E169.md|model/reviews/e165-e169-*)
            closure=e165-e169-governance
            entrypoint=model/cross-product-semantic-coherence/bin/verify-governance.sh
            reason=plan-evidence-or-review-path
            ;;
        *) printf 'E169_IMPACT_CHANGED_PATH_UNDECLARED: %s\n' "$path" >&2; exit 1 ;;
    esac
    object=$(git -C "$repo" rev-parse "$current:$path")
    [ "$(git -C "$repo" cat-file -t "$object")" = blob ] || {
        printf 'E169_IMPACT_CHANGED_OBJECT_NOT_BLOB: %s\n' "$path" >&2
        exit 1
    }
    if [ "$path" = "$self_path" ]; then
        normalized=$(git -C "$repo" cat-file blob "$object" |
            awk -F '\t' 'BEGIN{OFS="\t"} NR==1{print;next} $1=="model/cross-product-semantic-coherence/expected/impact-changed-paths.tsv"{$3="SELF_NORMALIZED";$4="SELF_NORMALIZED"} {print}' |
            openssl dgst -sha256 | awk '{print $NF}')
        binding=self-normalized:$normalized
        sha=$normalized
    else
        binding=git-blob:$object
        sha=$(git -C "$repo" cat-file blob "$object" | openssl dgst -sha256 | awk '{print $NF}')
    fi
    printf '%s\t%s\t%s\t%s\tRUN\t%s\t%s\t%s\n' \
        "$path" "$status" "$binding" "$sha" "$closure" "$entrypoint" "$reason" >>"$rows"
done <"$work/changed.tsv"

{
    printf 'path\tchange_status\texact_object_binding\tsha256\tdisposition\tclosure_ref\tentrypoint\treason\n'
    LC_ALL=C sort -k1,1 "$rows"
} >"$out"
printf 'E169_IMPACT_FROZEN rows=%s base=%s current=%s\n' "$(awk 'END{print NR-1}' "$out")" "$base" "$current"
