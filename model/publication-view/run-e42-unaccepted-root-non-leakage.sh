#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e42-unaccepted-root-non-leakage

exec "$root/publication-view/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e42-stored-roots "$experiment/evaluate-stored-roots.sql" "$experiment/expected-stored-roots.tsv" \
    e42-accepted-publications "$experiment/evaluate-accepted-publications.sql" "$experiment/expected-accepted-publications.tsv" \
    e42-headset "$experiment/evaluate-headset.sql" "$experiment/expected-headset.tsv" \
    e42-view-at-root "$experiment/evaluate-view-at-root.sql" "$experiment/expected-view-at-root.tsv" \
    e42-published-view "$experiment/evaluate-published-view.sql" "$experiment/expected-published-view.tsv" \
    e42-published-secret-leaks "$experiment/evaluate-published-secret-leaks.sql" "$experiment/expected-published-secret-leaks.tsv"

