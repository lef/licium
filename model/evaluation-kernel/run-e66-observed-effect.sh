#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e66-observed-effect
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e66-evaluation-side-effects "$e/evaluate-evaluation-side-effects.sql" "$e/expected-evaluation-side-effects.tsv" \
 e66-effect-attempts "$e/evaluate-effect-attempts.sql" "$e/expected-effect-attempts.tsv" \
 e66-final-state "$e/evaluate-final-state.sql" "$e/expected-final-state.tsv" \
 e66-decision-observation-edges "$e/evaluate-decision-observation-edges.sql" "$e/expected-decision-observation-edges.tsv" \
 e66-retry-diagnostics "$e/evaluate-retry-diagnostics.sql" "$e/expected-retry-diagnostics.tsv" \
 e66-linkage-completeness "$e/evaluate-linkage-completeness.sql" "$e/expected-linkage-completeness.tsv"
