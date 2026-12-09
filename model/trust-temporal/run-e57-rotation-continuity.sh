#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e57-rotation-continuity
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e57-rotation-candidates "$e/evaluate-rotation-candidates.sql" "$e/expected-rotation-candidates.tsv" \
 e57-binding-applicability "$e/evaluate-binding-applicability.sql" "$e/expected-binding-applicability.tsv" \
 e57-cut-attestations "$e/evaluate-cut-attestations.sql" "$e/expected-cut-attestations.tsv" \
 e57-rotation-evaluations "$e/evaluate-rotation-evaluations.sql" "$e/expected-rotation-evaluations.tsv" \
 e57-delivery-order-equivalence "$e/evaluate-delivery-order-equivalence.sql" "$e/expected-delivery-order-equivalence.tsv" \
 e57-historical-rotation-results "$e/evaluate-historical-rotation-results.sql" "$e/expected-historical-rotation-results.tsv"
