#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: run the Node-free Core v1 integration contract across both Receipt placements
# Globals: none
# Arguments: none
# Outputs: component PASS rows and one stable aggregate marker
# Returns: zero only when every portable relation and local boundary matches its frozen oracle
# State Effects: creates and removes only one private temporary tree
# Idempotency: repeated runs use fresh state and produce the same portable observations
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-quick.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM

sh "$root/bin/run-scenario.sh" local-only "$work/local-only"
sh "$root/bin/run-scenario.sh" synchronized "$work/synchronized"

{
    sed -n '1p' "$work/local-only/reports/eligibility.tsv"
    sed -n '2,$p' "$work/local-only/reports/eligibility.tsv"
    sed -n '2,$p' "$work/synchronized/reports/eligibility.tsv"
} >"$work/eligibility.tsv"
sh "$root/bin/assert.sh" "$work/eligibility.tsv" "$root/expected/eligibility.tsv"

for relation in source-provenance effect-boundary headsets replay causal-path effect-object-deltas; do
    sh "$root/bin/assert.sh" "$work/local-only/reports/$relation.tsv" "$root/expected/$relation.tsv"
    sh "$root/bin/assert.sh" "$work/synchronized/reports/$relation.tsv" "$root/expected/$relation.tsv"
    cmp "$work/local-only/reports/$relation.tsv" "$work/synchronized/reports/$relation.tsv"
done

sh "$root/bin/verify-validation.sh"
sh "$root/bin/verify-receipt-bindings.sh"
sh "$root/bin/verify-effects.sh"
sh "$root/bin/verify-sync-controls.sh"
sh "$root/bin/verify-living-tests.sh"
sh "$root/bin/verify-mutations.sh"
sh "$root/bin/verify-derived-controls.sh"
# S5 adds check/use boundary regressions; no retained living suite is replaced.
sh "$root/../core-modeling-s5/bin/verify.sh"
sh "$root/bin/run-living-test-tier.sh" run quick
printf 'CORE_V1_QUICK_VALID\n'
