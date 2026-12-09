#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e64-evaluation-identity
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e64-occurrence-ledger "$e/evaluate-occurrence-ledger.sql" "$e/expected-occurrence-ledger.tsv" \
 e64-input-equivalence "$e/evaluate-input-equivalence.sql" "$e/expected-input-equivalence.tsv" \
 e64-duplicate-collision "$e/evaluate-duplicate-collision.sql" "$e/expected-duplicate-collision.tsv" \
 e64-result-persistence-comparison "$e/evaluate-result-persistence-comparison.sql" "$e/expected-result-persistence-comparison.tsv" \
 e64-identity-role-matrix "$e/evaluate-identity-role-matrix.sql" "$e/expected-identity-role-matrix.tsv" \
 e64-role-candidate-comparison "$e/evaluate-role-candidate-comparison.sql" "$e/expected-role-candidate-comparison.tsv"
