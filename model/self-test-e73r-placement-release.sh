#!/bin/sh
set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e73r-placement-release
runner=$root/identity-evaluation/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" E73R_WITNESS_BYPASS "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-witness-bypass.sql" \
    "$experiment/expected-placement-decisions.tsv"
"$negative" E73R_CONFLICT_NOT_PROTECTED "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-conflict-not-protected.sql" \
    "$experiment/expected-placement-decisions.tsv"
"$negative" E73R_INFLIGHT_NOT_PROTECTED "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-inflight-not-protected.sql" \
    "$experiment/expected-placement-decisions.tsv"
"$negative" E73R_FORGET_IS_DELETE "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-forget-is-delete.sql" \
    "$experiment/expected-canonical-inventory.tsv"
"$negative" E73R_POLICY_WINDOW_IGNORED "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-policy-window-ignored.sql" \
    "$experiment/expected-placement-decisions.tsv"
"$negative" E73R_UNVERIFIED_ARCHIVE_RELEASE "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-unverified-archive-release.sql" \
    "$experiment/expected-placement-decisions.tsv"
"$negative" E73R_FORGET_EVENT_IGNORED "$runner" "$experiment/source.sql" \
    "$experiment/evaluate-negative-forget-event-ignored.sql" \
    "$experiment/expected-placement-decisions.tsv"

echo '7 e73r negative identities passed'
