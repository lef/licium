#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/profile.md
# Description: verify the pinned dev-sh consumer tuple for E165-E169
# Globals: CONTEXTUS_DEV_SH may select the pinned checkout
# Arguments: none
# Outputs: upstream markers and E165_E169_DEV_SH_PROFILE_VALID
# Returns: zero only for exact revisions and valid project/test contracts
# State Effects: reads Git and project metadata only
# Idempotency: repeated checks change no tracked state
set -eu

[ "$#" -eq 0 ] || { printf 'E165_PROFILE_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo=$(CDPATH='' cd -- "$project/../.." && pwd)
lock=$project/fixtures/dev-sh.lock.tsv
dev_sh=${CONTEXTUS_DEV_SH:-$repo/../contextus-dev-sh}
[ -f "$lock" ] || { printf 'E165_DEV_SH_LOCK_MISSING\n' >&2; exit 1; }
[ -d "$dev_sh/.git" ] || { printf 'E165_DEV_SH_CHECKOUT_MISSING\n' >&2; exit 1; }
expected=$(awk -F '\t' '$1=="revision" {print $2}' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
[ "$actual" = "$expected" ] || {
    printf 'E165_DEV_SH_REVISION_MISMATCH: expected=%s actual=%s\n' "$expected" "$actual" >&2
    exit 1
}
checker=$dev_sh/bin/dev-sh-profile-check.sh
sh "$checker" tools
sh "$checker" project "$project"
sh "$checker" tests "$project"
printf 'E165_E169_DEV_SH_PROFILE_VALID\n'
