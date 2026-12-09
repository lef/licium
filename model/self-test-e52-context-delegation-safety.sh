#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e52-context-delegation-safety; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E52_CONTEXT_NOT_AUTHORITY_BOUND "$r" "$e/source.sql" "$e/evaluate-negative-context-not-authority-bound.sql" "$e/expected-context-satisfied-relations.tsv"
"$n" E52_MISSING_CONTEXT_WILDCARD "$r" "$e/source.sql" "$e/evaluate-negative-missing-context-wildcard.sql" "$e/expected-context-safety-diagnostics.tsv"
"$n" E52_CONTEXT_CONJUNCTION_DROPPED "$r" "$e/source.sql" "$e/evaluate-negative-conjunction-dropped.sql" "$e/expected-context-satisfied-relations.tsv"
echo '3 e52 negative identities passed'
