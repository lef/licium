#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e54-result-envelope
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e54-envelope-field-matrix "$e/evaluate-envelope-field-matrix.sql" "$e/expected-envelope-field-matrix.tsv" \
 e54-status-cases "$e/evaluate-status-cases.sql" "$e/expected-status-cases.tsv" \
 e54-source-evidence "$e/evaluate-source-evidence.sql" "$e/expected-source-evidence.tsv" \
 e54-evaluation-input-evidence "$e/evaluate-evaluation-input-evidence.sql" "$e/expected-evaluation-input-evidence.tsv" \
 e54-conflict-evidence "$e/evaluate-conflict-evidence.sql" "$e/expected-conflict-evidence.tsv" \
 e54-envelope-field-justification "$e/evaluate-envelope-field-justification.sql" "$e/expected-envelope-field-justification.tsv" \
 e54-diagnostic-secret-leak-count "$e/evaluate-diagnostic-secret-leak-count.sql" "$e/expected-diagnostic-secret-leak-count.tsv" \
 e54-case-field-presence "$e/evaluate-case-field-presence.sql" "$e/expected-case-field-presence.tsv"
