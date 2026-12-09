#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e62-executor-capability; n=$root/evaluation-kernel/assert-negative-harness-relation.sh
"$n" E62_UNSUPPORTED_NOOP "$e/source.sql" "$e/harness.sql" "$e/evaluate-negative-unsupported-noop.sql" "$e/expected-requirement-resolution.tsv" E62_UNSUPPORTED_NOOP
"$n" E62_NAME_EQUALS_SEMANTICS "$e/source.sql" "$e/harness.sql" "$e/evaluate-negative-name-equals-semantics.sql" "$e/expected-requirement-resolution.tsv" E62_NAME_EQUALS_SEMANTICS
"$n" E62_DATA_CLAIM_IMPLEMENTED "$e/source.sql" "$e/harness.sql" "$e/evaluate-negative-data-claim-implemented.sql" "$e/expected-physical-description-separation.tsv" E62_DATA_CLAIM_IMPLEMENTED
"$n" E62_AMBIENT_EXECUTOR_VERSION "$e/source.sql" "$e/harness.sql" "$e/evaluate-negative-ambient-version.sql" "$e/expected-definition-results.tsv" E62_AMBIENT_EXECUTOR_VERSION
"$n" E62_DECLARATION_ADDS_HANDLER "$e/source.sql" "$e/harness.sql" "$e/evaluate-negative-declaration-adds-handler.sql" "$e/expected-fixed-handler-inventory.tsv" E62_DECLARATION_ADDS_HANDLER
echo '5 e62 negative identities passed'
