#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e47-publication-observation

exec "$root/publication-view/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e47-observation-preserving "$experiment/evaluate-observation-preserving.sql" "$experiment/expected-observation-preserving.tsv" \
    e47-parents-only-projection "$experiment/evaluate-parents-only-projection.sql" "$experiment/expected-parents-only-projection.tsv" \
    e47-observation-classification "$experiment/evaluate-observation-classification.sql" "$experiment/expected-observation-classification.tsv" \
    e47-projection-variants "$experiment/evaluate-projection-variants.sql" "$experiment/expected-projection-variants.tsv"

