#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: compare frozen, prior, and current declared Git-object inventories and bind inherited evidence
# Globals: none
# Arguments: optional ACTUAL_REPORT
# Outputs: exact closure summary and E164_IMPACT_CLOSURE_VALID
# Returns: zero only when inventories and prior evidence bindings are exact
# State Effects: creates and removes a fresh temporary inventory directory
# Idempotency: the same repository revision produces the same report
set -eu

[ "$#" -le 1 ] || { printf 'E164_IMPACT_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_dir=$(CDPATH='' cd -- "$project_dir/../.." && pwd)
report=${1:-/dev/stdout}
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e164-impact.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
current_rev=$(git -C "$repo_dir" rev-parse 'HEAD^{commit}')
impact_fixture=$project_dir/fixtures/impact-roots.tsv
roots_fixture=$project_dir/fixtures/impact-closure-roots.tsv
bindings_fixture=$project_dir/fixtures/impact-evidence-bindings.tsv
frozen_inventory=$project_dir/expected/impact-closure-inventory.tsv
inventory_helper=$bin_dir/verify-impact-inventory.sh
changed_path_helper=$bin_dir/verify-impact-changed-paths.sh
changed_path_expected=$project_dir/expected/impact-changed-paths.tsv
rows=$work/rows.tsv
generated_report=$work/report.tsv
tab=$(printf '\t')

[ -x "$inventory_helper" ] || { printf 'E164_IMPACT_INVENTORY_HELPER_MISSING\n' >&2; exit 1; }
for required in "$impact_fixture" "$roots_fixture" "$bindings_fixture" "$frozen_inventory"; do
    [ -f "$required" ] || { printf 'E164_IMPACT_AUTHORITY_MISSING: %s\n' "$required" >&2; exit 1; }
done
[ -x "$changed_path_helper" ] && [ -f "$changed_path_expected" ] || {
    printf 'E164_CHANGED_PATH_AUTHORITY_MISSING\n' >&2
    exit 1
}

# Inheritance is allowed only from an exact commit with no filesystem drift
# beneath any inherited declared root. Dirty capstone work is not inherited.
awk -F '\t' 'NR>1 && $1!="public-candidate-semantics" {print $3}' "$roots_fixture" |
    LC_ALL=C sort -u >"$work/inherited-root-paths"
set --
while IFS= read -r inherited_root; do set -- "$@" "$inherited_root"; done <"$work/inherited-root-paths"
[ -z "$(git -C "$repo_dir" status --porcelain --untracked-files=all -- "$@")" ] || {
    printf 'E164_INHERITED_ROOT_WORKTREE_DIRTY\n' >&2
    exit 1
}
"$changed_path_helper" "$repo_dir" "$current_rev" "$changed_path_expected"

# The root declaration is an explicit bounded dependency model.  The verifier
# expands every declared tree from Git objects; it does not infer shell calls.
awk -F '\t' '
    NR == 1 {
        if ($0 != "suite_id\troot_role\troot_path") exit 2
        next
    }
    !seen[$1]++ { print $1 }
' "$roots_fixture" | LC_ALL=C sort >"$work/root-suites"
awk -F '\t' 'NR > 1 { print $1 }' "$impact_fixture" | LC_ALL=C sort >"$work/impact-suites"
cmp "$work/impact-suites" "$work/root-suites" >/dev/null || {
    printf 'E164_IMPACT_UNLISTED_SUITE\n' >&2
    exit 1
}
awk -F '\t' 'NR > 1 { print $1 }' "$bindings_fixture" | LC_ALL=C sort >"$work/binding-suites"
awk '$1 != "public-candidate-semantics"' "$work/impact-suites" >"$work/inherited-suites"
cmp "$work/inherited-suites" "$work/binding-suites" >/dev/null || {
    printf 'E164_IMPACT_EVIDENCE_BINDING_SET_INVALID\n' >&2
    exit 1
}

awk -F '\t' 'NR > 1 { print $1 "\t" $2 "\t" $3 "\t" $8 }' "$impact_fixture" >"$work/inputs.tsv"
: >"$rows"
while IFS="$tab" read -r suite entrypoint tier frozen_entry_hash; do
    declared_entry=$(awk -F '\t' -v suite="$suite" '$1 == suite && $2 == "entrypoint" { print $3 }' "$roots_fixture")
    [ "$declared_entry" = "$entrypoint" ] || {
        printf 'E164_ENTRYPOINT_DECLARATION_MISMATCH: suite=%s\n' "$suite" >&2
        exit 1
    }

    "$inventory_helper" "$repo_dir" "$current_rev" "$suite" "$roots_fixture" "$work/$suite.current.tsv"
    current=$(openssl dgst -sha256 "$work/$suite.current.tsv" | awk '{print $NF}')
    path_count=$(awk 'END { print NR - 1 }' "$work/$suite.current.tsv")
    current_entry_object=$(git -C "$repo_dir" rev-parse "$current_rev:$entrypoint")
    current_entry_hash=$(git -C "$repo_dir" cat-file blob "$current_entry_object" | openssl dgst -sha256 | awk '{print $NF}')
    if [ "$frozen_entry_hash" != PENDING_EXPECTED_FIRST ] && [ "$current_entry_hash" != "$frozen_entry_hash" ]; then
        printf 'E164_ENTRYPOINT_DRIFT: suite=%s\n' "$suite" >&2
        exit 1
    fi

    if [ "$suite" = public-candidate-semantics ]; then
        baseline=-
        prior=-
        evidence_rev=-
        evidence_path=-
        evidence_object=-
        evidence_marker=-
        evidence_sid=-
        action=RUN
    else
        binding=$(awk -F '\t' -v suite="$suite" '
            NR == 1 {
                if ($0 != "suite_id\tbaseline_revision\tevidence_revision\tevidence_path\tevidence_marker\tevidence_sid") exit 2
                next
            }
            $1 == suite { print; found++ }
            END { if (found != 1) exit 3 }
        ' "$bindings_fixture") || {
            printf 'E164_EVIDENCE_BINDING_INVALID: suite=%s\n' "$suite" >&2
            exit 1
        }
        baseline=$(printf '%s\n' "$binding" | awk -F '\t' '{print $2}')
        evidence_rev=$(printf '%s\n' "$binding" | awk -F '\t' '{print $3}')
        evidence_path=$(printf '%s\n' "$binding" | awk -F '\t' '{print $4}')
        evidence_marker=$(printf '%s\n' "$binding" | awk -F '\t' '{print $5}')
        evidence_sid=$(printf '%s\n' "$binding" | awk -F '\t' '{print $6}')

        "$inventory_helper" "$repo_dir" "$baseline" "$suite" "$roots_fixture" "$work/$suite.prior.tsv"
        prior=$(openssl dgst -sha256 "$work/$suite.prior.tsv" | awk '{print $NF}')
        cmp "$work/$suite.prior.tsv" "$work/$suite.current.tsv" >/dev/null || {
            printf 'E164_CHANGED_CLOSURE_CANNOT_INHERIT: suite=%s prior=%s current=%s\n' "$suite" "$prior" "$current" >&2
            exit 1
        }

        { head -n 1 "$frozen_inventory"; awk -F '\t' -v suite="$suite" 'NR > 1 && $1 == suite' "$frozen_inventory"; } >"$work/$suite.frozen.tsv"
        [ "$(awk 'END { print NR - 1 }' "$work/$suite.frozen.tsv")" -gt 0 ] || {
            printf 'E164_IMPACT_FROZEN_INVENTORY_MISSING: suite=%s\n' "$suite" >&2
            exit 1
        }
        cmp "$work/$suite.frozen.tsv" "$work/$suite.current.tsv" >/dev/null || {
            printf 'E164_IMPACT_UNLISTED_OR_DRIFTED_PATH: suite=%s\n' "$suite" >&2
            exit 1
        }

        evidence_object=$(git -C "$repo_dir" rev-parse "$evidence_rev:$evidence_path" 2>/dev/null) || {
            printf 'E164_EVIDENCE_OBJECT_MISSING: suite=%s revision=%s path=%s\n' "$suite" "$evidence_rev" "$evidence_path" >&2
            exit 1
        }
        [ "$(git -C "$repo_dir" cat-file -t "$evidence_object")" = blob ] || {
            printf 'E164_EVIDENCE_OBJECT_NOT_BLOB: suite=%s object=%s\n' "$suite" "$evidence_object" >&2
            exit 1
        }
        git -C "$repo_dir" cat-file blob "$evidence_object" >"$work/$suite.evidence"
        grep -F "$evidence_marker" "$work/$suite.evidence" >/dev/null || {
            printf 'E164_EVIDENCE_MARKER_MISSING: suite=%s revision=%s marker=%s\n' "$suite" "$evidence_rev" "$evidence_marker" >&2
            exit 1
        }
        grep -F "$evidence_sid" "$work/$suite.evidence" >/dev/null || {
            printf 'E164_EVIDENCE_SID_MISSING: suite=%s revision=%s sid=%s\n' "$suite" "$evidence_rev" "$evidence_sid" >&2
            exit 1
        }
        action=INHERIT
    fi

    case $tier:$action in
        extended-heavy:RUN)
            printf 'E164_HEAVY_RERUN_FORBIDDEN: suite=%s\n' "$suite" >&2
            exit 1
            ;;
    esac
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$suite" "$tier" "$baseline" "$prior" "$current" "$path_count" \
        "$evidence_rev" "$evidence_path" "$evidence_object" "$evidence_marker" \
        "$evidence_sid" "$action" "$current_rev" >>"$rows"
done <"$work/inputs.tsv"

{
    printf 'suite_id\ttier\tbaseline_revision\tprior_inventory_sha256\tcurrent_inventory_sha256\tpath_count\tevidence_revision\tevidence_path\tevidence_object_id\tevidence_marker\tevidence_sid\taction\tcurrent_revision\n'
    LC_ALL=C sort "$rows"
} >"$generated_report"

[ "$(awk -F '\t' 'NR > 1 && $12 == "INHERIT" { n++ } END { print n + 0 }' "$generated_report")" -eq 14 ]
[ "$(awk -F '\t' 'NR > 1 && $1 == "public-candidate-semantics" && $12 == "RUN" { n++ } END { print n + 0 }' "$generated_report")" -eq 1 ]
if [ "$report" = /dev/stdout ]; then
    awk '1' "$generated_report"
else
    cp "$generated_report" "$report"
fi
printf 'E164_IMPACT_CLOSURE_VALID\n'
