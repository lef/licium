#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e48-identity-definition

exec "$root/identity-evaluation/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e48-definition-capacity "$experiment/evaluate-definition-capacity.sql" "$experiment/expected-definition-capacity.tsv" \
    e48-selected-values "$experiment/evaluate-selected-values.sql" "$experiment/expected-selected-values.tsv" \
    e48-selected-relations "$experiment/evaluate-selected-relations.sql" "$experiment/expected-selected-relations.tsv" \
    e48-definition-diagnostics "$experiment/evaluate-definition-diagnostics.sql" "$experiment/expected-definition-diagnostics.tsv" \
    e48-definition-revision-comparison "$experiment/evaluate-definition-revision-comparison.sql" "$experiment/expected-definition-revision-comparison.tsv" \
    e48-secret-leak-count "$experiment/evaluate-secret-leak-count.sql" "$experiment/expected-secret-leak-count.tsv"
