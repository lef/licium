#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e45-accepted-merge-reduction

exec "$root/publication-view/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e45-headset-by-observation "$experiment/evaluate-headset.sql" "$experiment/expected-headset-by-observation.tsv" \
    e45-ancestry-status "$experiment/evaluate-ancestry-status.sql" "$experiment/expected-ancestry-status.tsv" \
    e45-retained-roots "$experiment/evaluate-retained-roots.sql" "$experiment/expected-retained-roots.tsv" \
    e45-historical-view-at-root "$experiment/evaluate-historical-view-at-root.sql" "$experiment/expected-historical-view-at-root.tsv"

