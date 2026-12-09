#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e58-revocation-interpretation; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E58_REVOCATION_ALL_TIME "$r" "$e/source.sql" "$e/evaluate-negative-revocation-all-time.sql" "$e/expected-definition-relative-results.tsv"
"$n" E58_RECEIPT_EQUALS_EFFECTIVE "$r" "$e/source.sql" "$e/evaluate-negative-receipt-equals-effective.sql" "$e/expected-revocation-evidence.tsv"
"$n" E58_REVOCATION_SCOPE_DROPPED "$r" "$e/source.sql" "$e/evaluate-negative-revocation-scope-dropped.sql" "$e/expected-verification-trust-separation.tsv"
"$n" E58_REWRITES_PRIOR_RESULT "$r" "$e/source.sql" "$e/evaluate-negative-rewrites-prior-result.sql" "$e/expected-preserved-prior-results.tsv"
"$n" E58_UNKNOWN_TIME_COLLAPSED "$r" "$e/source.sql" "$e/evaluate-negative-unknown-time-collapsed.sql" "$e/expected-revocation-diagnostics.tsv"
echo '5 e58 negative identities passed'
