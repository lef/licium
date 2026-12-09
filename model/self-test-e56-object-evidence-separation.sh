#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e56-object-evidence-separation; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E56_RESIGN_REWRITES_ROOT "$r" "$e/source.sql" "$e/evaluate-negative-resign-rewrites-root.sql" "$e/expected-resigning-identity.tsv"
"$n" E56_STORED_EQUALS_VERIFIED "$r" "$e/source.sql" "$e/evaluate-negative-stored-equals-verified.sql" "$e/expected-verification-observations.tsv"
"$n" E56_VERIFIED_EQUALS_TRUSTED "$r" "$e/source.sql" "$e/evaluate-negative-verified-equals-trusted.sql" "$e/expected-trust-dispositions.tsv"
"$n" E56_ONE_FAILURE_REJECTS_ALL "$r" "$e/source.sql" "$e/evaluate-negative-one-failure-rejects-all.sql" "$e/expected-trust-dispositions.tsv"
echo '4 e56 negative identities passed'
