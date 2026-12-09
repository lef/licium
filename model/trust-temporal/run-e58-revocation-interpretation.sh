#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e58-revocation-interpretation
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e58-revocation-evidence "$e/evaluate-revocation-evidence.sql" "$e/expected-revocation-evidence.tsv" \
 e58-definition-relative-results "$e/evaluate-definition-relative-results.sql" "$e/expected-definition-relative-results.tsv" \
 e58-verification-trust-separation "$e/evaluate-verification-trust-separation.sql" "$e/expected-verification-trust-separation.tsv" \
 e58-historical-current-results "$e/evaluate-historical-current-results.sql" "$e/expected-historical-current-results.tsv" \
 e58-preserved-prior-results "$e/evaluate-preserved-prior-results.sql" "$e/expected-preserved-prior-results.tsv" \
 e58-revocation-diagnostics "$e/evaluate-revocation-diagnostics.sql" "$e/expected-revocation-diagnostics.tsv"
