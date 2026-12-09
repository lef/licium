#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/executor.md
# Description: run only low-cost static and component gates
# Globals: TMPDIR and CONTEXTUS_DEV_SH may select temporary and pinned-tool roots
# Arguments: none
# Outputs: profile, three-shell, component, and E140_E147_QUICK_VALID markers
# Returns: zero only when all static and component gates succeed
# State Effects: creates and removes temporary component state
# Idempotency: repeated runs use fresh work and preserve tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
. "$root/lib/common.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/licium-e140-quick.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/profile-check.sh"
sh "$root/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
    yash -n "$source"
    dash -n "$source"
    busybox sh -n "$source"
    shellcheck --shell=sh --severity=warning "$source"
done
sh "$root/bin/ledger.sh" >"$tmp/ledger.tsv"
sh "$root/bin/validator-agreement.sh" "$tmp/validator-agreement-state" >"$tmp/validator-agreement.tsv"
sh "$root/bin/availability.sh" >"$tmp/availability.tsv"
sh "$root/bin/eligibility.sh" >"$tmp/eligibility.tsv"
sh "$root/bin/eligibility-agreement.sh" "$tmp/eligibility-agreement-state" >"$tmp/eligibility-agreement.tsv"
sh "$root/bin/eligibility-posix.sh" audit >"$tmp/eligibility-audit.tsv"
sh "$root/bin/semantic-groups.sh" >"$tmp/semantic-groups.tsv"
sh "$root/bin/phase-trace.sh" >"$tmp/phase-trace.tsv"
sh "$root/bin/cache.sh" "$tmp/cache-state" >"$tmp/cache.tsv"
assert_relation "$tmp/ledger.tsv" "$root/expected/validation-ledger.tsv" "$tmp/ledger"
assert_relation "$tmp/validator-agreement.tsv" "$root/expected/validator-agreement.tsv" "$tmp/validator-agreement"
assert_relation "$tmp/availability.tsv" "$root/expected/receipt-availability.tsv" "$tmp/availability"
assert_relation "$tmp/eligibility.tsv" "$root/expected/eligibility.tsv" "$tmp/eligibility"
assert_relation "$tmp/eligibility-agreement.tsv" "$root/expected/eligibility-agreement.tsv" "$tmp/eligibility-agreement"
assert_relation "$tmp/eligibility-audit.tsv" "$root/expected/eligibility-audit.tsv" "$tmp/eligibility-audit"
assert_relation "$tmp/semantic-groups.tsv" "$root/expected/semantic-groups.tsv" "$tmp/semantic-groups"
assert_relation "$tmp/phase-trace.tsv" "$root/expected/phase-trace.tsv" "$tmp/phase-trace"
assert_relation "$tmp/cache.tsv" "$root/expected/cache.tsv" "$tmp/cache"
for shell in yash dash 'busybox sh'; do
    (cd "$root" && shellspec --shell "$shell")
done
sh "$root/self-test.sh"
printf '%s\n' E140_E147_QUICK_VALID
