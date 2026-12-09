#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
e=$root/experiments/e55-temporal-axes
r=$root/identity-evaluation/run-sqlite-relations.sh
n=$root/publication-view/assert-negative-relation.sh
"$n" E55_TIME_EQUALS_CUT "$r" "$e/source.sql" "$e/evaluate-negative-time-equals-cut.sql" "$e/expected-historical-query-comparison.tsv"
"$n" E55_AMBIENT_LATEST_EVIDENCE "$r" "$e/source.sql" "$e/evaluate-negative-ambient-latest-evidence.sql" "$e/expected-temporal-trust-results.tsv"
"$n" E55_ASSERTED_TIME_EQUALS_RECEIPT "$r" "$e/source.sql" "$e/evaluate-negative-asserted-time-equals-receipt.sql" "$e/expected-temporal-axes.tsv"
"$n" E55_LEXICAL_CUT_ORDER "$r" "$e/source.sql" "$e/evaluate-negative-lexical-cut-order.sql" "$e/expected-historical-query-comparison.tsv"
echo '4 e55 negative identities passed'
