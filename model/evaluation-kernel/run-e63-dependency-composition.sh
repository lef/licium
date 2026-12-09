#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e63-dependency-composition
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e63-dependency-walk "$e/evaluate-dependency-walk.sql" "$e/expected-dependency-walk.tsv" \
 e63-dependency-dispositions "$e/evaluate-dependency-dispositions.sql" "$e/expected-dependency-dispositions.tsv" \
 e63-shared-application-counts "$e/evaluate-shared-application-counts.sql" "$e/expected-shared-application-counts.tsv" \
 e63-validation-result-edges "$e/evaluate-validation-result-edges.sql" "$e/expected-validation-result-edges.tsv" \
 e63-bounded-findings "$e/evaluate-bounded-findings.sql" "$e/expected-bounded-findings.tsv"
