#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e53-pinned-replay
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e53-replay-input-matrix "$e/evaluate-replay-input-matrix.sql" "$e/expected-replay-input-matrix.tsv" \
 e53-replayed-values "$e/evaluate-replayed-values.sql" "$e/expected-replayed-values.tsv" \
 e53-replayed-relations "$e/evaluate-replayed-relations.sql" "$e/expected-replayed-relations.tsv" \
 e53-replay-differences "$e/evaluate-replay-differences.sql" "$e/expected-replay-differences.tsv" \
 e53-unpinned-input-diagnostics "$e/evaluate-unpinned-input-diagnostics.sql" "$e/expected-unpinned-input-diagnostics.tsv" \
 e53-executor-equivalence "$e/evaluate-executor-equivalence.sql" "$e/expected-executor-equivalence.tsv" \
 e53-headset-evidence-disposition "$e/evaluate-headset-evidence-disposition.sql" "$e/expected-headset-evidence-disposition.tsv"
