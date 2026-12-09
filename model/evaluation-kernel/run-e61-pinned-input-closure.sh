#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e61-pinned-input-closure
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e61-direct-pins "$e/evaluate-direct-pins.sql" "$e/expected-direct-pins.tsv" \
 e61-resolved-closure "$e/evaluate-resolved-closure.sql" "$e/expected-resolved-closure.tsv" \
 e61-closure-completeness "$e/evaluate-closure-completeness.sql" "$e/expected-closure-completeness.tsv" \
 e61-cut-results "$e/evaluate-cut-results.sql" "$e/expected-cut-results.tsv" \
 e61-empty-missing-results "$e/evaluate-empty-missing-results.sql" "$e/expected-empty-missing-results.tsv" \
 e61-secret-leak-counts "$e/evaluate-secret-leak-counts.sql" "$e/expected-secret-leak-counts.tsv"
