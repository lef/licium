#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e51-multi-head-identity; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E51_ARBITRARY_HEAD_WINNER "$r" "$e/source.sql" "$e/evaluate-negative-arbitrary-winner.sql" "$e/expected-per-root-results.tsv"
"$n" E51_UNCONDITIONAL_HEAD_UNION "$r" "$e/source.sql" "$e/evaluate-negative-unconditional-union.sql" "$e/expected-per-root-results.tsv"
"$n" E51_CROSS_AUTHORITY_HEADSET "$r" "$e/source.sql" "$e/evaluate-negative-cross-authority.sql" "$e/expected-headset-inputs.tsv"
"$n" E51_CONFLICT_AS_COMPLETE "$r" "$e/source.sql" "$e/evaluate-negative-conflict-as-complete.sql" "$e/expected-explicit-projection-results.tsv"
echo '4 e51 negative identities passed'
