#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e65-executor-equivalence; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E65_TOP_LEVEL_CACHE_KEY "$r" "$e/source.sql" "$e/evaluate-negative-top-level-cache-key.sql" "$e/expected-cache-dispositions.tsv"
"$n" E65_CUT_OMITTED_CACHE_KEY "$r" "$e/source.sql" "$e/evaluate-negative-cut-omitted-cache-key.sql" "$e/expected-cache-dispositions.tsv"
"$n" E65_DELIVERY_ORDER_RESULT "$r" "$e/source.sql" "$e/evaluate-negative-delivery-order-result.sql" "$e/expected-peer-equivalence.tsv"
"$n" E65_CACHE_SECRET_LEAK "$r" "$e/source.sql" "$e/evaluate-negative-cache-secret-leak.sql" "$e/expected-secret-leak-counts.tsv"
echo '4 e65 negative identities passed'
