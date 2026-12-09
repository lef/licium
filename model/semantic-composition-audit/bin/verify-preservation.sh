#!/bin/sh
set -eu
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd)
c=$repo/model/semantic-composition-audit
tab=$(printf '\t')
n=0
while IFS="$tab" read -r path blob; do
  [ "$path" = path ] && continue
  [ -n "$path" ] || continue
  actual=$(git -C "$repo" hash-object "$repo/$path")
  [ "$actual" = "$blob" ] || { printf 'E170_E177_PROTECTED_ARTIFACT_CHANGED path=%s\n' "$path" >&2; exit 1; }
  n=$((n + 1))
done <"$c/expected/protected-artifacts.tsv"
[ "$n" -eq 6 ] || exit 1

current=$(git -C "$repo" rev-parse HEAD)
baseline=199bf261
for root in model/core-v1-integration model/public-candidate-semantics model/backend-conformance-v0 model/receipt-six-peer-convergence; do
  [ -z "$(git -C "$repo" diff --name-only "$baseline" "$current" -- "$root")" ] || {
    printf 'E170_E177_INHERITED_CLOSURE_CHANGED root=%s\n' "$root" >&2
    exit 1
  }
done
rows=$(awk -F '\t' 'NR>1{n++} END{print n+0}' "$repo/model/public-candidate-semantics/fixtures/living-test-addition.tsv")
[ "$rows" -eq 15 ] || exit 1
printf 'E170_E177_PRESERVATION_VALID protected=6 inherited_suites=15 heavy_runs=0\n'
