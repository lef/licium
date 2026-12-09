#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
e=$root/experiments/e50-delegation-agency
r=$root/identity-evaluation/run-sqlite-relations.sh
n=$root/publication-view/assert-negative-relation.sh
"$n" E50_UNLIMITED_ACTS_FOR "$r" "$e/source.sql" "$e/evaluate-negative-unlimited-acts-for.sql" "$e/expected-context-satisfied-authority-relations.tsv"
"$n" E50_EXPIRED_DELEGATION_ACCEPTED "$r" "$e/source.sql" "$e/evaluate-negative-expired-accepted.sql" "$e/expected-context-satisfied-authority-relations.tsv"
"$n" E50_RETRACTED_DELEGATION_ACCEPTED "$r" "$e/source.sql" "$e/evaluate-negative-retracted-accepted.sql" "$e/expected-context-satisfied-authority-relations.tsv"
"$n" E50_DELEGATION_EVIDENCE_IGNORED "$r" "$e/source.sql" "$e/evaluate-negative-evidence-ignored.sql" "$e/expected-context-satisfied-authority-relations.tsv"
echo '4 e50 negative identities passed'
