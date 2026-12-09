#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e48-identity-definition
runner=$root/identity-evaluation/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" \
    E48_VALUES_ONLY_RELATION_FALSE_GREEN \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-values-only-relation.sql" \
    "$experiment/expected-selected-relations.tsv"

"$negative" \
    E48_AMBIENT_LATEST_DEFINITION \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-ambient-latest-definition.sql" \
    "$experiment/expected-definition-revision-comparison.tsv"

"$negative" \
    E48_UNSELECTED_SECRET_LEAK \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-secret-leak.sql" \
    "$experiment/expected-secret-leak-count.tsv"

echo '3 e48 negative identities passed'
