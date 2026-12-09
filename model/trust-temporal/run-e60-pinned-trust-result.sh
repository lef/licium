#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e60-pinned-trust-result
"$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e60-record-field-matrix "$e/evaluate-record-field-matrix.sql" "$e/expected-record-field-matrix.tsv" \
 e60-result-statuses "$e/evaluate-result-statuses.sql" "$e/expected-result-statuses.tsv" \
 e60-result-graph-edges "$e/evaluate-result-graph-edges.sql" "$e/expected-result-graph-edges.tsv" \
 e60-result-evidence "$e/evaluate-result-evidence.sql" "$e/expected-result-evidence.tsv" \
 e60-replay-omission-differences "$e/evaluate-replay-omission-differences.sql" "$e/expected-replay-omission-differences.tsv" \
 e60-recording-disposition "$e/evaluate-recording-disposition.sql" "$e/expected-recording-disposition.tsv" \
 e60-definition-validation "$e/evaluate-definition-validation.sql" "$e/expected-definition-validation.tsv" \
 e60-secret-leak-counts "$e/evaluate-secret-leak-counts.sql" "$e/expected-secret-leak-counts.tsv"
sh "$root/trust-temporal/run-e60-executor-equivalence.sh"
echo '9 relations passed'
