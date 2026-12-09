#!/bin/sh

set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e49-context-separation
runner=$root/identity-evaluation/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" E49_CONTEXT_EQUALS_TENANT "$runner" "$experiment/source.sql" "$experiment/evaluate-negative-context-equals-tenant.sql" "$experiment/expected-context-candidate-comparison.tsv"
"$negative" E49_CONTEXT_VISIBILITY_ONLY "$runner" "$experiment/source.sql" "$experiment/evaluate-negative-context-visibility-only.sql" "$experiment/expected-context-selected-relations.tsv"
"$negative" E49_CONTEXT_DIAGNOSTIC_SECRET "$runner" "$experiment/source.sql" "$experiment/evaluate-negative-diagnostic-secret.sql" "$experiment/expected-context-secret-leak-count.tsv"

echo '3 e49 negative identities passed'
