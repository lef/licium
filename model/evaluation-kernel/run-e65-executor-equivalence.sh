#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e65-executor-equivalence
"$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e65-executor-inputs "$e/evaluate-executor-inputs.sql" "$e/expected-executor-inputs.tsv" \
 e65-result-differences "$e/evaluate-result-differences.sql" "$e/expected-result-differences.tsv" \
 e65-cache-dispositions "$e/evaluate-cache-dispositions.sql" "$e/expected-cache-dispositions.tsv" \
 e65-stale-key-counterexamples "$e/evaluate-stale-key-counterexamples.sql" "$e/expected-stale-key-counterexamples.tsv" \
 e65-secret-leak-counts "$e/evaluate-secret-leak-counts.sql" "$e/expected-secret-leak-counts.tsv"
"$root/evaluation-kernel/run-e65-peer-equivalence.sh"
echo '6 relations passed'
