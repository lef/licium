#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/profile.md
# Description: verify the exact external dev-sh revision and E140 consumer project
# Globals: CONTEXTUS_DEV_SH may select the local dev-sh checkout
# Arguments: none
# Outputs: upstream gate markers followed by LICIUM_E140_E147_DEV_SH_PROFILE_VALID
# Returns: zero only for the exact locked revision and valid consumer project
# State Effects: reads Git metadata, tools, and experiment files without modifying them
# Idempotency: repeated verification changes no tracked or experiment state
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
repo_root=$(CDPATH='' cd -- "$project_root/../.." && pwd)
lock="$repo_root/.contextus/project/dev-sh-profile.lock.tsv"
dev_sh=${CONTEXTUS_DEV_SH:-"$repo_root/../contextus-dev-sh"}

[ -f "$lock" ] || { printf '%s\n' LICIUM_DEV_SH_LOCK_MISSING >&2; exit 1; }
[ -d "$dev_sh/.git" ] || { printf '%s\n' LICIUM_DEV_SH_CHECKOUT_MISSING >&2; exit 1; }
expected=$(awk -F '\t' '$1=="revision" { print $2 }' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
[ "$actual" = "$expected" ] || {
    printf '%s: expected=%s actual=%s\n' LICIUM_DEV_SH_REVISION_MISMATCH "$expected" "$actual" >&2
    exit 1
}
checker="$dev_sh/bin/dev-sh-profile-check.sh"
sh "$checker" tools
sh "$checker" project "$project_root"
sh "$checker" tests "$project_root"
printf '%s\n' LICIUM_E140_E147_DEV_SH_PROFILE_VALID
