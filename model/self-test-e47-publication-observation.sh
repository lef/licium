#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e47-publication-observation
runner=$root/publication-view/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" \
    e47-negative-parents-equal-observation \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-parents-equal-observation.sql" \
    "$experiment/expected-observation-classification.tsv"

echo '1 e47 negative identity passed'

