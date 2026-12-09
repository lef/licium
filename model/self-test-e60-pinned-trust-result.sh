#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e60-pinned-trust-result; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E60_AMBIENT_TRUST_DEFINITION "$r" "$e/source.sql" "$e/evaluate-negative-ambient-trust-definition.sql" "$e/expected-replay-omission-differences.tsv"
"$n" E60_AMBIENT_EVIDENCE_CUT "$r" "$e/source.sql" "$e/evaluate-negative-ambient-evidence-cut.sql" "$e/expected-replay-omission-differences.tsv"
"$n" E60_TIME_CUT_COLLAPSE "$r" "$e/source.sql" "$e/evaluate-negative-time-cut-collapse.sql" "$e/expected-record-field-matrix.tsv"
"$n" E60_BOOLEAN_TRUST_RESULT "$r" "$e/source.sql" "$e/evaluate-negative-boolean-trust-result.sql" "$e/expected-result-statuses.tsv"
"$n" E60_SPECIAL_META_ENVELOPE "$r" "$e/source.sql" "$e/evaluate-negative-special-meta-envelope.sql" "$e/expected-result-graph-edges.tsv"
"$n" E60_DIAGNOSTIC_SECRET_LEAK "$r" "$e/source.sql" "$e/evaluate-negative-diagnostic-secret-leak.sql" "$e/expected-secret-leak-counts.tsv"
echo '6 e60 negative identities passed'
