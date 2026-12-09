#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-helper
# SPEC: specs/testing.md
# Description: verify every E156-E164 base-to-current changed path, exact object, closure, entrypoint, and disposition
# Globals: none
# Arguments: REPOSITORY CURRENT_REVISION EXPECTED_REPORT
# Outputs: E164_CHANGED_PATHS_VALID with exact row count
# Returns: zero only when the clean commit-derived report matches frozen expected and explicit cycle controls
# State Effects: creates and removes private reports
# Idempotency: the same exact clean revision produces byte-identical reports
set -eu

[ "$#" -eq 3 ] || { printf 'E164_CHANGED_PATHS_USAGE\n' >&2; exit 2; }
repo=$1
current=$2
expected=$3
base=1bb36790c655
component=model/public-candidate-semantics
entrypoint=$component/verify-all.sh
self_path=$component/expected/impact-changed-paths.tsv
manifest_path=$component/EXPECTED-MANIFEST.tsv
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e164-changed.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

git -C "$repo" cat-file -e "$base^{commit}"
git -C "$repo" cat-file -e "$current^{commit}"
[ -f "$expected" ] || { printf 'E164_CHANGED_PATH_EXPECTED_MISSING\n' >&2; exit 1; }

# Final evidence is commit-object evidence. Reject drift anywhere in the
# reviewed component or its explicitly enumerated governance inputs.
set -- \
    "$component" \
    docs/semantic-versioning-policy.en.md docs/semantic-versioning-policy.ja.md \
    model/PLAN-E156-E164.md model/ACCEPTANCE-E156-E164.md model/TDD-E156-E164.md \
    model/RESULTS-E156-E164.md model/RESULTS-E156-E164.en.md model/EXIT-AUDIT-E156-E164.md \
    model/reviews/e156-e164-plan-acceptance-review.md \
    model/reviews/e156-e164-final-implementation-review.md
[ -z "$(git -C "$repo" status --porcelain --untracked-files=all -- "$@")" ] || {
    printf 'E164_CHANGED_PATH_REVIEW_SCOPE_DIRTY\n' >&2
    exit 1
}

# The expected report has two explicit recursion controls. Its own row carries
# a normalized SHA-256. EXPECTED-MANIFEST carries a cycle sentinel because it
# hashes this expected report while this report would otherwise embed the
# manifest blob ID. Every actual report still contains both exact Git blob IDs.
awk -F '\t' -v self="$self_path" -v manifest="$manifest_path" '
    NR == 1 {
        if ($0 != "change_status\tpath\tcurrent_object_binding\tdisposition\tsuite_id\tdeclared_closure\tentrypoint\treason") exit 2
        next
    }
    NF != 8 || ($1 != "A" && $1 != "M") || $2 == "" ||
        $4 != "RUN" || $5 != "public-candidate-semantics" || $6 == "" || $7 == "" || $8 == "" { exit 3 }
    previous != "" && previous >= $2 { exit 4 }
    $2 == self && (index($3, "self-normalized-sha256:") != 1 || length($3) != 87 || substr($3, 24) !~ /^[0-9a-f]+$/) { exit 5 }
    $2 == manifest && $3 != "commit-verified-manifest-cycle" { exit 6 }
    $2 != self && $2 != manifest && (index($3, "git-blob:") != 1 || length($3) != 49 || substr($3, 10) !~ /^[0-9a-f]+$/) { exit 7 }
    { previous = $2 }
' "$expected" || { printf 'E164_CHANGED_PATH_EXPECTED_INVALID\n' >&2; exit 1; }

git -C "$repo" cat-file blob "$current:$self_path" >"$work/committed-expected.tsv" || {
    printf 'E164_CHANGED_PATH_EXPECTED_NOT_COMMITTED\n' >&2
    exit 1
}
cmp "$expected" "$work/committed-expected.tsv" >/dev/null || {
    printf 'E164_CHANGED_PATH_EXPECTED_COMMIT_DRIFT\n' >&2
    exit 1
}
awk -F '\t' -v OFS='\t' -v self="$self_path" '
    NR > 1 && $2 == self { $3="SELF_NORMALIZED" }
    { print }
' "$work/committed-expected.tsv" >"$work/self-normalized.tsv"
self_hash=$(openssl dgst -sha256 "$work/self-normalized.tsv" | awk '{print $NF}')
expected_self=$(awk -F '\t' -v self="$self_path" '$2 == self { print $3 }' "$expected")
[ "$expected_self" = "self-normalized-sha256:$self_hash" ] || {
    printf 'E164_CHANGED_PATH_SELF_HASH_INVALID\n' >&2
    exit 1
}

git -C "$repo" diff --name-status --no-renames "$base" "$current" |
LC_ALL=C sort -t "$(printf '\t')" -k2,2 >"$work/diff.tsv"
{
    printf 'change_status\tpath\tcurrent_object_binding\tdisposition\tsuite_id\tdeclared_closure\tentrypoint\treason\n'
    while IFS="$(printf '\t')" read -r status path; do
        case $status in
            A|M) ;;
            D) printf 'E164_CHANGED_PATH_DELETE_FORBIDDEN: %s\n' "$path" >&2; exit 1 ;;
            *) printf 'E164_CHANGED_PATH_STATUS_INVALID: %s: %s\n' "$status" "$path" >&2; exit 1 ;;
        esac
        case $path in
            "$component"/*)
                closure=$component/
                reason=capstone-executable-closure
                ;;
            docs/semantic-versioning-policy.en.md|docs/semantic-versioning-policy.ja.md|model/PLAN-E156-E164.md|model/ACCEPTANCE-E156-E164.md|model/TDD-E156-E164.md|model/RESULTS-E156-E164.md|model/RESULTS-E156-E164.en.md|model/EXIT-AUDIT-E156-E164.md|model/reviews/e156-e164-plan-acceptance-review.md|model/reviews/e156-e164-final-implementation-review.md)
                closure=$path
                reason=capstone-governance-evidence
                ;;
            *)
                printf 'E164_CHANGED_PATH_UNDISPOSED: %s\n' "$path" >&2
                exit 1
                ;;
        esac
        object=$(git -C "$repo" rev-parse "$current:$path") || {
            printf 'E164_CHANGED_PATH_OBJECT_MISSING: %s\n' "$path" >&2
            exit 1
        }
        [ "$(git -C "$repo" cat-file -t "$object")" = blob ] || {
            printf 'E164_CHANGED_PATH_OBJECT_NOT_BLOB: %s\n' "$path" >&2
            exit 1
        }
        printf '%s\t%s\tgit-blob:%s\tRUN\tpublic-candidate-semantics\t%s\t%s\t%s\n' \
            "$status" "$path" "$object" "$closure" "$entrypoint" "$reason"
    done <"$work/diff.tsv"
} >"$work/actual-exact.tsv"

# Normalize only the two documented recursion rows for expected comparison.
awk -F '\t' -v OFS='\t' -v self="$self_path" -v manifest="$manifest_path" -v self_binding="$expected_self" '
    NR > 1 && $2 == self { $3=self_binding }
    NR > 1 && $2 == manifest { $3="commit-verified-manifest-cycle" }
    { print }
' "$work/actual-exact.tsv" >"$work/actual-normalized.tsv"
cmp "$expected" "$work/actual-normalized.tsv" || {
    printf 'E164_CHANGED_PATH_INVENTORY_MISMATCH\n' >&2
    exit 1
}

# Close the cross-manifest cycle by checking the manifest against this exact,
# clean worktree. The manifest excludes only itself and therefore binds this
# expected report's final bytes.
sh "$repo/$component/bin/verify-manifest.sh" >/dev/null
printf 'E164_CHANGED_PATHS_VALID rows=%s\n' "$(awk 'END { print NR - 1 }' "$expected")"
