#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: verify required tools and frozen E140 fixture and expected-artifact digests
# Globals: none
# Arguments: none
# Outputs: E140_PROFILE_VALID or one stable failure identity
# Returns: zero only when every required tool and artifact digest matches
# State Effects: reads tools and tracked experiment artifacts without changing them
# Idempotency: repeated checks do not change project or host state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
for tool in awk sqlite3 sha256sum shellcheck shellspec yash dash busybox; do
    command -v "$tool" >/dev/null 2>&1 || { printf 'E140_TOOL_MISSING: %s\n' "$tool" >&2; exit 1; }
done
while IFS='	' read -r path digest; do
    [ "$path" = path ] && continue
    actual=$(sha256sum "$root/$path" | awk '{print $1}')
    [ "$actual" = "$digest" ] || { printf 'E140_FROZEN_ARTIFACT_CHANGED: %s\n' "$path" >&2; exit 1; }
done <"$root/EXPECTED-MANIFEST.tsv"
printf '%s\n' E140_PROFILE_VALID
