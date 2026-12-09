#!/bin/sh
# shellcheck shell=sh
# size-exception: changed-path, inherited-root, and evidence bindings stay in one fail-closed audit
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: verify exact E165-E169 changed paths and inherit unchanged leaf closures
# Globals: none
# Arguments: QUICK_LOG STATIC_LOG GOVERNANCE_LOG
# Outputs: exact disposition summary and E169_IMPACT_VALID
# Returns: zero only for exact changed paths, RUN evidence, and unchanged inherited closures
# State Effects: creates and removes private Git-object inventories
# Idempotency: the same clean exact commit and logs produce the same verdict
set -eu

[ "$#" -eq 3 ] || { printf 'E169_IMPACT_USAGE\n' >&2; exit 2; }
quick_log=$1
static_log=$2
governance_log=$3
for log in "$quick_log" "$static_log" "$governance_log"; do [ -f "$log" ] || exit 1; done
grep -F 'E156_E169_QUICK_VALID' "$quick_log" >/dev/null
grep -F 'E165_E169_STATIC_VALID' "$static_log" >/dev/null
grep -F 'E165_E169_GOVERNANCE_VALID' "$governance_log" >/dev/null

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
base=47eb496d5fc7f0c9a312c281de839e28ff37226e
current=$(git -C "$repo" rev-parse 'HEAD^{commit}')
expected=$component/expected/impact-changed-paths.tsv
roots=$repo/model/public-candidate-semantics/fixtures/impact-closure-roots.tsv
old_bindings=$repo/model/public-candidate-semantics/fixtures/impact-evidence-bindings.tsv
inventory=$repo/model/public-candidate-semantics/bin/verify-impact-inventory.sh
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e169-impact.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

scope='model/cross-product-semantic-coherence model/PLAN-E165-E169.md model/ACCEPTANCE-E165-E169.md model/TDD-E165-E169.md model/RESULTS-E165-E169.md model/RESULTS-E165-E169.en.md model/EXIT-AUDIT-E165-E169.md model/reviews/e165-e169-plan-acceptance-review.md model/reviews/e165-e169-final-implementation-review.md'
set --
for path in $scope; do set -- "$@" "$path"; done
awk -F '\t' 'NR>1 {print $3}' "$roots" | LC_ALL=C sort -u >"$work/inherited.paths"
while IFS= read -r path; do set -- "$@" "$path"; done <"$work/inherited.paths"
[ -z "$(git -C "$repo" status --porcelain --untracked-files=all -- "$@")" ] || {
    printf 'E169_IMPACT_REVIEW_SCOPE_DIRTY\n' >&2
    exit 1
}

sh "$bin_dir/freeze-impact.sh" "$base" "$current" "$work/actual.tsv" >/dev/null
cmp "$expected" "$work/actual.tsv" >/dev/null || {
    printf 'E169_IMPACT_CHANGED_PATH_BINDING_MISMATCH\n' >&2
    exit 1
}
changed=$(awk 'END{print NR-1}' "$expected")
[ "$changed" -gt 0 ]

inherited=0
awk -F '\t' 'NR>1&&!seen[$1]++{print $1}' "$roots" | LC_ALL=C sort >"$work/suites"
while IFS= read -r suite; do
    sh "$inventory" "$repo" "$base" "$suite" "$roots" "$work/$suite.base.tsv"
    sh "$inventory" "$repo" "$current" "$suite" "$roots" "$work/$suite.current.tsv"
    cmp "$work/$suite.base.tsv" "$work/$suite.current.tsv" >/dev/null || {
        printf 'E169_IMPACT_INHERITED_CLOSURE_CHANGED: %s\n' "$suite" >&2
        exit 1
    }
    if [ "$suite" = public-candidate-semantics ]; then
        evidence_rev=bc4df7fd8265dc828277dbd40f691a798f24ff25
        evidence_path=model/reviews/e156-e164-final-implementation-review.md
        marker='Final verdict — exact commit'
        sid=3291954
    else
        binding=$(awk -F '\t' -v s="$suite" 'NR>1&&$1==s{print;n++}END{exit n==1?0:1}' "$old_bindings")
        evidence_rev=$(printf '%s\n' "$binding" | awk -F '\t' '{print $3}')
        evidence_path=$(printf '%s\n' "$binding" | awk -F '\t' '{print $4}')
        marker=$(printf '%s\n' "$binding" | awk -F '\t' '{print $5}')
        sid=$(printf '%s\n' "$binding" | awk -F '\t' '{print $6}')
    fi
    evidence_object=$(git -C "$repo" rev-parse "$evidence_rev:$evidence_path")
    git -C "$repo" cat-file blob "$evidence_object" >"$work/$suite.evidence"
    grep -F "$marker" "$work/$suite.evidence" >/dev/null || exit 1
    grep -F "$sid" "$work/$suite.evidence" >/dev/null || exit 1
    inherited=$((inherited + 1))
done <"$work/suites"

[ "$inherited" -eq 15 ]
printf 'E169_IMPACT_CHANGED_PATHS_VALID rows=%s\n' "$changed"
printf 'E169_IMPACT_INHERITANCE_VALID suites=%s heavy_runs=0\n' "$inherited"
printf 'E169_IMPACT_VALID run=1 inherit=%s blocked=0\n' "$inherited"
