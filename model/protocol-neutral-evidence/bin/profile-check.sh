#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/profile.md
# Description: verify pinned contextus-dev-sh and crypto/runtime tools
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
lock="$repo/.contextus/project/dev-sh-profile.lock.tsv"
dev_sh=${CONTEXTUS_DEV_SH:-"$repo/../contextus-dev-sh"}
expected=$(awk -F '\t' '$1=="revision" { print $2 }' "$lock")
[ "$(git -C "$dev_sh" rev-parse HEAD)" = "$expected" ] || { printf 'LICIUM_DEV_SH_REVISION_MISMATCH\n' >&2; exit 1; }
sh "$dev_sh/bin/dev-sh-profile-check.sh" tools
sh "$dev_sh/bin/dev-sh-profile-check.sh" project "$root"
sh "$dev_sh/bin/dev-sh-profile-check.sh" tests "$root"
openssl version | grep -q '^OpenSSL 3\.5\.5 '
printf 'LICIUM_E118_E124_PROFILE_VALID\n'
