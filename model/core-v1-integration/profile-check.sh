#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/profile.md
# Description: verify Core v1 required tools and frozen artifact digests
# Globals: none
# Arguments: none
# Outputs: CORE_V1_PROFILE_VALID or one stable failure identity
# Returns: zero only when tools and every manifest digest match
# State Effects: reads tools and experiment artifacts only
# Idempotency: repeated checks do not change state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
for tool in awk sed sort sqlite3 sha256sum shellcheck shellspec yash dash busybox node; do
    command -v "$tool" >/dev/null 2>&1 || { printf 'CORE_V1_TOOL_MISSING: %s\n' "$tool" >&2; exit 1; }
done
while IFS='	' read -r path digest; do
    [ "$path" = path ] && continue
    actual=$(sha256sum "$root/$path" | awk '{print $1}')
    [ "$actual" = "$digest" ] || { printf 'CORE_V1_FROZEN_ARTIFACT_CHANGED: %s\n' "$path" >&2; exit 1; }
done <"$root/EXPECTED-MANIFEST.tsv"
printf 'CORE_V1_PROFILE_VALID\n'
