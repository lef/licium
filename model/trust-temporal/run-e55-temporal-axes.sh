#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
e=$root/experiments/e55-temporal-axes
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e55-temporal-axes "$e/evaluate-temporal-axes.sql" "$e/expected-temporal-axes.tsv" \
 e55-cut-membership "$e/evaluate-cut-membership.sql" "$e/expected-cut-membership.tsv" \
 e55-evaluation-inputs "$e/evaluate-evaluation-inputs.sql" "$e/expected-evaluation-inputs.tsv" \
 e55-temporal-trust-results "$e/evaluate-temporal-trust-results.sql" "$e/expected-temporal-trust-results.tsv" \
 e55-historical-query-comparison "$e/evaluate-historical-query-comparison.sql" "$e/expected-historical-query-comparison.tsv" \
 e55-missing-axis-diagnostics "$e/evaluate-missing-axis-diagnostics.sql" "$e/expected-missing-axis-diagnostics.tsv"
