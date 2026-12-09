#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/profile.md
# Description: verify the exact dev-sh consumer tuple for the E156-E164 component
# Globals: CONTEXTUS_DEV_SH may select the local pinned checkout
# Arguments: none
# Outputs: upstream profile markers and E156_E164_DEV_SH_PROFILE_VALID
# Returns: zero only for exact tool revision and valid project/test contracts
# State Effects: reads Git and project metadata only
# Idempotency: repeated checks change no tracked state
set -eu

[ "$#" -eq 0 ] || { printf 'E156_PROFILE_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_dir=$(CDPATH='' cd -- "$project_dir/../.." && pwd)
lock=$project_dir/fixtures/dev-sh.lock.tsv
dev_sh=${CONTEXTUS_DEV_SH:-$repo_dir/../contextus-dev-sh}
[ -f "$lock" ] || { printf 'E156_DEV_SH_LOCK_MISSING\n' >&2; exit 1; }
[ -d "$dev_sh/.git" ] || { printf 'E156_DEV_SH_CHECKOUT_MISSING\n' >&2; exit 1; }
expected=$(awk -F '\t' '$1=="revision" {print $2}' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
[ "$actual" = "$expected" ] || {
    printf 'E156_DEV_SH_REVISION_MISMATCH: expected=%s actual=%s\n' "$expected" "$actual" >&2
    exit 1
}
checker=$dev_sh/bin/dev-sh-profile-check.sh
sh "$checker" tools
sh "$checker" project "$project_dir"
sh "$checker" tests "$project_dir"
printf 'E156_E164_DEV_SH_PROFILE_VALID\n'
