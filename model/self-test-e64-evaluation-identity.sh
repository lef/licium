#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e64-evaluation-identity; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E64_OCCURRENCE_EQUALS_RESULT "$r" "$e/source.sql" "$e/evaluate-negative-occurrence-equals-result.sql" "$e/expected-result-persistence-comparison.tsv"
"$n" E64_COLLISION_LWW "$r" "$e/source.sql" "$e/evaluate-negative-collision-lww.sql" "$e/expected-occurrence-ledger.tsv"
"$n" E64_OBSERVATIONS_COLLAPSED "$r" "$e/source.sql" "$e/evaluate-negative-observations-collapsed.sql" "$e/expected-occurrence-ledger.tsv"
"$n" E64_EXECUTOR_METADATA_SEMANTIC "$r" "$e/source.sql" "$e/evaluate-negative-executor-metadata-semantic.sql" "$e/expected-input-equivalence.tsv"
"$n" E64_UNNEEDED_CHANGE_ID "$r" "$e/source.sql" "$e/evaluate-negative-unneeded-change-id.sql" "$e/expected-role-candidate-comparison.tsv"
echo '5 e64 negative identities passed'
