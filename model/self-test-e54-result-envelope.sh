#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e54-result-envelope; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E54_EMPTY_FAILURE_COLLAPSE "$r" "$e/source.sql" "$e/evaluate-negative-empty-failure-collapse.sql" "$e/expected-status-cases.tsv"
"$n" E54_CONFLICT_ENVELOPE_COLLAPSE "$r" "$e/source.sql" "$e/evaluate-negative-conflict-collapse.sql" "$e/expected-status-cases.tsv"
"$n" E54_REPLAY_INPUTS_OMITTED "$r" "$e/source.sql" "$e/evaluate-negative-replay-inputs-omitted.sql" "$e/expected-evaluation-input-evidence.tsv"
"$n" E54_ENVELOPE_SECRET_LEAK "$r" "$e/source.sql" "$e/evaluate-negative-secret-leak.sql" "$e/expected-diagnostic-secret-leak-count.tsv"
echo '4 e54 negative identities passed'
