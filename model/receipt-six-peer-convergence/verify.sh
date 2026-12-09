#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/executor.md
# Description: execute two fresh E140 scenarios and compare every frozen portable relation and mutant
# Globals: TMPDIR and component globals may select bounded temporary controls
# Arguments: none
# Outputs: E140_E147_BEHAVIOR_VALID or a stable relation failure
# Returns: zero only when both runs and all mutation evidence match frozen expectations
# State Effects: creates and removes two complete temporary experiment roots
# Idempotency: repeated runs require byte-identical normalized portable output
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
# shellcheck source=lib/common.sh
. "$root/lib/common.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/licium-e140.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/profile-check.sh"
sh "$root/bin/scenario.sh" "$tmp/run-a"
printf '%s\n' E140_FRESH_ROOT_COOLDOWN_START >&2
sleep 60
printf '%s\n' E140_FRESH_ROOT_COOLDOWN_COMPLETE >&2
sh "$root/bin/scenario.sh" "$tmp/run-b"
for name in validation-ledger validator-agreement phase-trace receipt-availability eligibility eligibility-agreement eligibility-audit semantic-groups \
    schedules schedule-controls physical receipt-lifecycle local-boundaries cache collision tips tips-controls \
    nonquiescent comparison restart-replay failure-surfaces; do
    assert_relation "$tmp/run-a/reports/$name.tsv" "$root/expected/$name.tsv" "$tmp/$name-a"
    assert_relation "$tmp/run-b/reports/$name.tsv" "$root/expected/$name.tsv" "$tmp/$name-b"
    normalize_tsv "$tmp/run-a/reports/$name.tsv" >"$tmp/$name.first"
    normalize_tsv "$tmp/run-b/reports/$name.tsv" >"$tmp/$name.second"
    cmp "$tmp/$name.first" "$tmp/$name.second" || die E146_FRESH_ROOT_REPLAY_MISMATCH "$name"
done
if grep -Eiq 'recommended|winner|ranking' "$tmp/run-a/reports/comparison.tsv" "$tmp/run-a/reports/failure-surfaces.tsv"; then
    die E145_COMPARISON_RANKING_LEAK
fi
sh "$root/bin/mutations.sh" "$tmp/run-a/reports" >"$tmp/mutants.tsv"
assert_relation "$tmp/mutants.tsv" "$root/expected/mutants.tsv" "$tmp/mutants"
printf '%s\n' E140_E147_BEHAVIOR_VALID
