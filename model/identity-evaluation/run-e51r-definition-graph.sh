#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
e=$root/experiments/e51r-definition-graph

exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
    e51r-evaluation-records "$e/evaluate-evaluation-records.sql" "$e/expected-evaluation-records.tsv" \
    e51r-constraint-relative-results "$e/evaluate-constraint-relative-results.sql" "$e/expected-constraint-relative-results.tsv" \
    e51r-definition-validation "$e/evaluate-definition-validation.sql" "$e/expected-definition-validation.tsv" \
    e51r-result-graph-edges "$e/evaluate-result-graph-edges.sql" "$e/expected-result-graph-edges.tsv" \
    e51r-definition-dependencies "$e/evaluate-definition-dependencies.sql" "$e/expected-definition-dependencies.tsv" \
    e51r-replay-equivalence "$e/evaluate-replay-equivalence.sql" "$e/expected-replay-equivalence.tsv"
