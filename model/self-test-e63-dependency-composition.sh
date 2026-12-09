#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e63-dependency-composition; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E63_CYCLE_SILENT_EMPTY "$r" "$e/source.sql" "$e/evaluate-negative-cycle-silent-empty.sql" "$e/expected-dependency-dispositions.tsv"
"$n" E63_DIAMOND_DOUBLE_APPLY "$r" "$e/source.sql" "$e/evaluate-negative-diamond-double-apply.sql" "$e/expected-shared-application-counts.tsv"
"$n" E63_MISSING_VALID "$r" "$e/source.sql" "$e/evaluate-negative-missing-valid.sql" "$e/expected-dependency-dispositions.tsv"
"$n" E63_SPECIAL_VALIDATION_ENVELOPE "$r" "$e/source.sql" "$e/evaluate-negative-special-envelope.sql" "$e/expected-validation-result-edges.tsv"
echo '4 e63 negative identities passed'
