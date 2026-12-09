#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/executor.md
# Description: exercise negative usage, unknown-mutant, and poisoned-output controls
# Globals: TMPDIR may select the temporary-file parent
# Arguments: none
# Outputs: E140_E147_SELF_TEST_VALID or a stable control failure
# Returns: zero only when every negative control fails closed
# State Effects: creates and removes temporary test state
# Idempotency: repeated runs use fresh temporary work and preserve tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/licium-e140-self.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
if sh "$root/bin/build-objects.sh" invalid >"$tmp/out" 2>"$tmp/err"; then
    printf '%s\n' E140_SELF_USAGE_ACCEPTED >&2; exit 1
fi
grep -F E140_BUILD_USAGE "$tmp/err" >/dev/null
if sh "$root/bin/mutant-case.sh" RV99 "$tmp" RV99_UNKNOWN >"$tmp/out" 2>"$tmp/err"; then
    printf '%s\n' E147_SELF_UNKNOWN_ACCEPTED >&2; exit 1
fi
grep -F E147_MUTANT_UNKNOWN "$tmp/err" >/dev/null
mkdir -p "$tmp/poisoned"
printf '%s\n' sentinel-unchanged >"$tmp/poisoned/sentinel"
sha256sum "$tmp/poisoned/sentinel" >"$tmp/sentinel.before"
if sh "$root/bin/scenario.sh" "$tmp/poisoned" >"$tmp/freshness.out" 2>"$tmp/freshness.err"; then
    printf '%s\n' E140_SELF_POISON_ACCEPTED >&2; exit 1
else
    status=$?
fi
[ "$status" -eq 73 ] || { printf 'E140_SELF_POISON_STATUS: %s\n' "$status" >&2; exit 1; }
[ "$(awk 'NF{print;exit}' "$tmp/freshness.err")" = E140_E147_OUTPUT_NOT_FRESH ] || {
    printf '%s\n' E140_SELF_POISON_IDENTITY >&2; exit 1;
}
sha256sum "$tmp/poisoned/sentinel" >"$tmp/sentinel.after"
cmp "$tmp/sentinel.before" "$tmp/sentinel.after"
[ "$(find "$tmp/poisoned" -mindepth 1 -maxdepth 1 | awk 'END{print NR+0}')" -eq 1 ] || {
    printf '%s\n' E140_SELF_POISON_WRITTEN >&2; exit 1;
}
printf '%s\n' E140_E147_SELF_TEST_VALID
