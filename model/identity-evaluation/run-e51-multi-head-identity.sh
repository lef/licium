#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e51-multi-head-identity
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e51-headset-inputs "$e/evaluate-headset-inputs.sql" "$e/expected-headset-inputs.tsv" \
 e51-per-root-results "$e/evaluate-per-root-results.sql" "$e/expected-per-root-results.tsv" \
 e51-typed-conflicts "$e/evaluate-typed-conflicts.sql" "$e/expected-typed-conflicts.tsv" \
 e51-explicit-projection-results "$e/evaluate-explicit-projection-results.sql" "$e/expected-explicit-projection-results.tsv" \
 e51-unsafe-union-leak-count "$e/evaluate-unsafe-union-leak-count.sql" "$e/expected-unsafe-union-leak-count.tsv" \
 e51-post-merge-result "$e/evaluate-post-merge-result.sql" "$e/expected-post-merge-result.tsv"
