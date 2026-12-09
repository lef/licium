#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
e=$root/experiments/e51r-definition-graph
r=$root/identity-evaluation/run-sqlite-relations.sh
n=$root/publication-view/assert-negative-relation.sh

"$n" E51R_CONCURRENCY_IS_CONFLICT "$r" "$e/source.sql" "$e/evaluate-negative-concurrency-is-conflict.sql" "$e/expected-constraint-relative-results.tsv"
"$n" E51R_AMBIENT_SEMANTICS "$r" "$e/source.sql" "$e/evaluate-negative-ambient-semantics.sql" "$e/expected-evaluation-records.tsv"
"$n" E51R_PRIVILEGED_META_LEVEL "$r" "$e/source.sql" "$e/evaluate-negative-privileged-meta-level.sql" "$e/expected-definition-validation.tsv"
"$n" E51R_MISSING_EVALUATION_PIN "$r" "$e/source.sql" "$e/evaluate-negative-missing-evaluation-pin.sql" "$e/expected-evaluation-records.tsv"
"$n" E51R_SPECIAL_META_ENVELOPE "$r" "$e/source.sql" "$e/evaluate-negative-special-meta-envelope.sql" "$e/expected-evaluation-records.tsv"
"$n" E51R_CROSS_LINEAGE_CONFLICT "$r" "$e/source.sql" "$e/evaluate-negative-cross-lineage-conflict.sql" "$e/expected-constraint-relative-results.tsv"

echo '6 e51r negative identities passed'
