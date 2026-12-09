#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e59-plural-trust; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E59_GLOBAL_TRUSTED_FLAG "$r" "$e/source.sql" "$e/evaluate-negative-global-trusted-flag.sql" "$e/expected-global-flag-loss.tsv"
"$n" E59_SELF_TRUST_PROPAGATES "$r" "$e/source.sql" "$e/evaluate-negative-self-trust-propagates.sql" "$e/expected-perspective-results.tsv"
"$n" E59_WRITER_EQUALS_AUTHORITY "$r" "$e/source.sql" "$e/evaluate-negative-writer-equals-authority.sql" "$e/expected-authority-diagnostics.tsv"
"$n" E59_RAW_BRIDGE_ACCEPTED "$r" "$e/source.sql" "$e/evaluate-negative-raw-bridge-accepted.sql" "$e/expected-bridge-evidence.tsv"
echo '4 e59 negative identities passed'
