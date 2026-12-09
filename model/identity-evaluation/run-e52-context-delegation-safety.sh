#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e52-context-delegation-safety
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e52-context-authority-matrix "$e/evaluate-context-authority-matrix.sql" "$e/expected-context-authority-matrix.tsv" \
 e52-context-satisfied-relations "$e/evaluate-context-satisfied-relations.sql" "$e/expected-context-satisfied-relations.tsv" \
 e52-context-rejected-relations "$e/evaluate-context-rejected-relations.sql" "$e/expected-context-rejected-relations.tsv" \
 e52-context-safety-diagnostics "$e/evaluate-context-safety-diagnostics.sql" "$e/expected-context-safety-diagnostics.tsv" \
 e52-authority-leak-count "$e/evaluate-authority-leak-count.sql" "$e/expected-authority-leak-count.tsv"
