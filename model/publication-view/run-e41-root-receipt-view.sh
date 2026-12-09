#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e41-root-receipt-view

exec "$root/publication-view/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e41-root-completion "$experiment/evaluate-root-completion.sql" "$experiment/expected-root-completion.tsv" \
    e41-receipt-resolution "$experiment/evaluate-receipt-resolution.sql" "$experiment/expected-receipt-resolution.tsv" \
    e41-view-at-root "$experiment/evaluate-view-at-root.sql" "$experiment/expected-view-at-root.tsv" \
    e41-published-view "$experiment/evaluate-published-view.sql" "$experiment/expected-published-view.tsv" \
    e41-diagnostics "$experiment/evaluate-diagnostics.sql" "$experiment/expected-diagnostics.tsv"

