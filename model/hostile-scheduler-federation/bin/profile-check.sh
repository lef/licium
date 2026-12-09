#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/profile.md
# Description: verify the exact dev-sh revision and E88-E101 consumer project
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
lock="$repo/.contextus/project/dev-sh-profile.lock.tsv"
dev_sh=${CONTEXTUS_DEV_SH:-"$repo/../contextus-dev-sh"}
expected=$(awk -F '\t' '$1=="revision" { print $2 }' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
[ "$actual" = "$expected" ] || { printf 'LICIUM_DEV_SH_REVISION_MISMATCH\n' >&2; exit 1; }
sh "$dev_sh/bin/dev-sh-profile-check.sh" tools
sh "$dev_sh/bin/dev-sh-profile-check.sh" project "$root"
sh "$dev_sh/bin/dev-sh-profile-check.sh" tests "$root"
printf 'LICIUM_E88_E101_DEV_SH_PROFILE_VALID\n'
