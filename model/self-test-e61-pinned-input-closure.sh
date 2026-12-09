#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e61-pinned-input-closure; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E61_DIRECT_PINS_ONLY "$r" "$e/source.sql" "$e/evaluate-negative-direct-pins-only.sql" "$e/expected-resolved-closure.tsv"
"$n" E61_AMBIENT_DEPENDENCY "$r" "$e/source.sql" "$e/evaluate-negative-ambient-dependency.sql" "$e/expected-resolved-closure.tsv"
"$n" E61_MISSING_EQUALS_EMPTY "$r" "$e/source.sql" "$e/evaluate-negative-missing-equals-empty.sql" "$e/expected-empty-missing-results.tsv"
"$n" E61_LATEST_DEPENDENCY_CUT "$r" "$e/source.sql" "$e/evaluate-negative-latest-cut.sql" "$e/expected-cut-results.tsv"
"$n" E61_CLOSURE_SECRET_LEAK "$r" "$e/source.sql" "$e/evaluate-negative-secret-leak.sql" "$e/expected-secret-leak-counts.tsv"
echo '5 e61 negative identities passed'
