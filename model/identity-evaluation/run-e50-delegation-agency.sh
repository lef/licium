#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
e=$root/experiments/e50-delegation-agency
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e50-delegation-facts "$e/evaluate-delegation-facts.sql" "$e/expected-delegation-facts.tsv" \
 e50-delegation-evaluation-inputs "$e/evaluate-delegation-evaluation-inputs.sql" "$e/expected-delegation-evaluation-inputs.tsv" \
 e50-context-satisfied-authority-relations "$e/evaluate-context-satisfied-authority-relations.sql" "$e/expected-context-satisfied-authority-relations.tsv" \
 e50-rejected-delegations "$e/evaluate-rejected-delegations.sql" "$e/expected-rejected-delegations.tsv" \
 e50-delegation-lineage "$e/evaluate-delegation-lineage.sql" "$e/expected-delegation-lineage.tsv" \
 e50-materialization-loss "$e/evaluate-materialization-loss.sql" "$e/expected-materialization-loss.tsv"
