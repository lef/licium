#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e53-pinned-replay; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E53_UNPINNED_SOURCE_STATE "$r" "$e/source.sql" "$e/evaluate-negative-unpinned-source.sql" "$e/expected-replay-input-matrix.tsv"
"$n" E53_UNPINNED_DEFINITION "$r" "$e/source.sql" "$e/evaluate-negative-unpinned-definition.sql" "$e/expected-replay-differences.tsv"
"$n" E53_UNPINNED_TRUST "$r" "$e/source.sql" "$e/evaluate-negative-unpinned-trust.sql" "$e/expected-replay-differences.tsv"
"$n" E53_UNPINNED_EVALUATION_TIME "$r" "$e/source.sql" "$e/evaluate-negative-unpinned-time.sql" "$e/expected-replay-differences.tsv"
"$n" E53_UNPINNED_EVALUATION_PROFILE "$r" "$e/source.sql" "$e/evaluate-negative-unpinned-profile.sql" "$e/expected-replay-differences.tsv"
echo '5 e53 negative identities passed'
