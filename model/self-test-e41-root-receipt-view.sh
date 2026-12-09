#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e41-root-receipt-view
runner=$root/publication-view/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" \
    e41-negative-stale-only-view \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-stale-only-view.sql" \
    "$experiment/expected-view-at-root.tsv"

"$negative" \
    e41-negative-partial-root-view \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-partial-root-view.sql" \
    "$experiment/expected-view-at-root.tsv"

echo '2 e41 negative identities passed'
