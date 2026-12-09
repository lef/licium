#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e49-context-separation

exec "$root/identity-evaluation/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e49-context-bindings "$experiment/evaluate-context-bindings.sql" "$experiment/expected-context-bindings.tsv" \
    e49-context-selected-values "$experiment/evaluate-context-selected-values.sql" "$experiment/expected-context-selected-values.tsv" \
    e49-context-selected-relations "$experiment/evaluate-context-selected-relations.sql" "$experiment/expected-context-selected-relations.tsv" \
    e49-context-diagnostics "$experiment/evaluate-context-diagnostics.sql" "$experiment/expected-context-diagnostics.tsv" \
    e49-context-candidate-comparison "$experiment/evaluate-context-candidate-comparison.sql" "$experiment/expected-context-candidate-comparison.tsv" \
    e49-context-secret-leak-count "$experiment/evaluate-context-secret-leak-count.sql" "$experiment/expected-context-secret-leak-count.tsv"
