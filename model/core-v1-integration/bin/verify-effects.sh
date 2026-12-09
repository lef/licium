#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: verify stale, incomplete, duplicate, and failpoint Effect postconditions against actual Repository state
# Globals: none
# Arguments: none
# Outputs: one stable success marker
# Returns: zero only when every negative Effect leaves no partial Repository delta
# State Effects: creates and removes only one private temporary tree
# Idempotency: repeated runs use fresh state and produce the same marker
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
kernel="$root/bin/kernel.sh"
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-effects.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM

setup() {
    peer=$1
    sh "$kernel" init "$peer" sqlite "$root/fixtures/local-a.tsv"
    sh "$kernel" put-object "$peer" "$root/fixtures/base-objects.tsv"
    sh "$kernel" construct-root "$peer" root-base - occ-a,occ-b,assoc-display,assoc-secret,def-main,def-merge,sem-v1
}

assert_unchanged() { cmp "$1" "$2" || { printf 'CORE_V1_PARTIAL_EFFECT_DELTA\n' >&2; exit 1; }; }

peer="$work/stale"; setup "$peer"
sh "$kernel" record-result "$peer" result-left root-other def-main lef ja
sh "$kernel" export "$peer" >"$work/stale.before"
if sh "$kernel" apply-effect "$peer" effect-left none >"$work/stale.out" 2>"$work/stale.err"; then exit 1; fi
grep 'CORE_V1_STALE_EXPECTED_ROOT' "$work/stale.err" >/dev/null
sh "$kernel" export "$peer" >"$work/stale.after"; assert_unchanged "$work/stale.before" "$work/stale.after"

peer="$work/incomplete"; setup "$peer"
sh "$kernel" record-result "$peer" result-left root-base def-main lef ja incomplete
sh "$kernel" export "$peer" >"$work/incomplete.before"
if sh "$kernel" apply-effect "$peer" effect-left none >"$work/incomplete.out" 2>"$work/incomplete.err"; then exit 1; fi
grep 'CORE_V1_RESULT_INCOMPLETE' "$work/incomplete.err" >/dev/null
sh "$kernel" export "$peer" >"$work/incomplete.after"; assert_unchanged "$work/incomplete.before" "$work/incomplete.after"

peer="$work/failpoint"; setup "$peer"
sh "$kernel" record-result "$peer" result-left root-base def-main lef ja
sh "$kernel" export "$peer" >"$work/failpoint.before"
if sh "$kernel" apply-effect "$peer" effect-left before-ingest >"$work/failpoint.out" 2>"$work/failpoint.err"; then exit 1; fi
grep 'CORE_V1_EFFECT_FAILPOINT' "$work/failpoint.err" >/dev/null
sh "$kernel" export "$peer" >"$work/failpoint.after"; assert_unchanged "$work/failpoint.before" "$work/failpoint.after"

peer="$work/duplicate"; setup "$peer"
sh "$kernel" record-result "$peer" result-left root-base def-main lef ja
sh "$kernel" apply-effect "$peer" effect-left none >/dev/null
sh "$kernel" export "$peer" >"$work/duplicate.before"
sh "$kernel" apply-effect "$peer" effect-left none | grep 'effect-left[[:space:]]duplicate' >/dev/null
sh "$kernel" export "$peer" >"$work/duplicate.after"; assert_unchanged "$work/duplicate.before" "$work/duplicate.after"

peer="$work/missing-second-parent"; setup "$peer"
sh "$kernel" record-result "$peer" result-merge root-left,root-right def-merge lef ja
sh "$kernel" export "$peer" >"$work/missing-second.before"
if sh "$kernel" apply-effect "$peer" effect-merge none >"$work/missing-second.out" 2>"$work/missing-second.err"; then exit 1; fi
grep 'CORE_V1_ROOT_MISSING' "$work/missing-second.err" >/dev/null
sh "$kernel" export "$peer" >"$work/missing-second.after"; assert_unchanged "$work/missing-second.before" "$work/missing-second.after"

printf 'CORE_V1_EFFECT_CONTROLS_VALID\n'
