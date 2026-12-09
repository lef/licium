#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/profile.md
# Description: verify exact pinned contextus-dev-sh revision and the Core v1 consumer project
# Globals: CONTEXTUS_DEV_SH may select the local dev-sh checkout
# Arguments: none
# Outputs: upstream markers followed by LICIUM_CORE_V1_DEV_SH_PROFILE_VALID
# Returns: zero only for the locked tool revisions and valid consumer project
# State Effects: reads Git metadata and project files only
# Idempotency: repeated verification changes no state
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
repo_root=$(CDPATH='' cd -- "$project_root/../.." && pwd)
lock="$repo_root/.contextus/project/dev-sh-profile.lock.tsv"
dev_sh=${CONTEXTUS_DEV_SH:-"$repo_root/../contextus-dev-sh"}
[ -f "$lock" ] || { printf 'LICIUM_DEV_SH_LOCK_MISSING\n' >&2; exit 1; }
[ -d "$dev_sh/.git" ] || { printf 'LICIUM_DEV_SH_CHECKOUT_MISSING\n' >&2; exit 1; }
expected=$(awk -F '\t' '$1=="revision"{print $2}' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
[ "$actual" = "$expected" ] || { printf 'LICIUM_DEV_SH_REVISION_MISMATCH: expected=%s actual=%s\n' "$expected" "$actual" >&2; exit 1; }
scope=$(awk -F '\t' '$1=="scope"{print $2}' "$lock")
case ",$scope," in *,model/core-v1-integration,*) ;; *) printf 'LICIUM_CORE_V1_SCOPE_MISSING\n' >&2; exit 1;; esac
checker="$dev_sh/bin/dev-sh-profile-check.sh"
sh "$checker" tools
sh "$checker" project "$project_root"
sh "$checker" tests "$project_root"
printf 'LICIUM_CORE_V1_DEV_SH_PROFILE_VALID\n'
