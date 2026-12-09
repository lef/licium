#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/profile.md
# Description: verify exact dev-sh revision and E125-E131 consumer project
# Globals: CONTEXTUS_DEV_SH may select the local contextus-dev-sh checkout
# Arguments: none
# Outputs: delegated gate markers followed by LICIUM_DEV_SH_PROFILE_VALID
# Returns: zero only for an exact revision and valid consumer project
# State Effects: reads Git metadata and project files
# Idempotency: repeated verification changes no tracked state
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
repo_root=$(CDPATH='' cd -- "$project_root/../.." && pwd)
lock=$repo_root/.contextus/project/dev-sh-profile.lock.tsv
dev_sh=${CONTEXTUS_DEV_SH:-"$repo_root/../contextus-dev-sh"}
expected=$(awk -F '\t' '$1=="revision" {print $2}' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
test "$actual" = "$expected" || { printf 'LICIUM_DEV_SH_REVISION_MISMATCH\n' >&2; exit 1; }
checker=$dev_sh/bin/dev-sh-profile-check.sh
sh "$checker" tools
sh "$checker" project "$project_root"
sh "$checker" tests "$project_root"
printf 'LICIUM_DEV_SH_PROFILE_VALID\n'
