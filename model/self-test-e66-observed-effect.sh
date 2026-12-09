#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e66-observed-effect; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E66_READ_WRITES_RESULT "$r" "$e/source.sql" "$e/evaluate-negative-read-writes-result.sql" "$e/expected-evaluation-side-effects.tsv"
"$n" E66_SPLIT_TRANSITION_OBSERVATION "$r" "$e/source.sql" "$e/evaluate-negative-split-transition-observation.sql" "$e/expected-linkage-completeness.tsv"
"$n" E66_STALE_EFFECT_APPLIED "$r" "$e/source.sql" "$e/evaluate-negative-stale-applied.sql" "$e/expected-effect-attempts.tsv"
"$n" E66_RETRY_DUPLICATES_TRANSITION "$r" "$e/source.sql" "$e/evaluate-negative-retry-duplicates.sql" "$e/expected-retry-diagnostics.tsv"
"$n" E66_INCOMPLETE_AMBIENT_ACCEPT "$r" "$e/source.sql" "$e/evaluate-negative-incomplete-ambient-accept.sql" "$e/expected-effect-attempts.tsv"
echo '5 e66 negative identities passed'
