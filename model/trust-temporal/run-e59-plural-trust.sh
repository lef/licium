#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e59-plural-trust
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e59-perspective-inputs "$e/evaluate-perspective-inputs.sql" "$e/expected-perspective-inputs.tsv" \
 e59-perspective-results "$e/evaluate-perspective-results.sql" "$e/expected-perspective-results.tsv" \
 e59-bridge-evidence "$e/evaluate-bridge-evidence.sql" "$e/expected-bridge-evidence.tsv" \
 e59-offline-synced-results "$e/evaluate-offline-synced-results.sql" "$e/expected-offline-synced-results.tsv" \
 e59-global-flag-loss "$e/evaluate-global-flag-loss.sql" "$e/expected-global-flag-loss.tsv" \
 e59-authority-diagnostics "$e/evaluate-authority-diagnostics.sql" "$e/expected-authority-diagnostics.tsv"
