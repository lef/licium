#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e45-accepted-merge-reduction
runner=$root/publication-view/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" \
    e45-negative-ancestor-accumulation \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-ancestor-accumulation.sql" \
    "$experiment/expected-headset-by-observation.tsv"

"$negative" \
    e45-negative-global-cross-authority-reduction \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-global-cross-authority-reduction.sql" \
    "$experiment/expected-headset-by-observation.tsv"

echo '2 e45 negative identities passed'

