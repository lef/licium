#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact component path and SHA-256 manifest verifier
# SPEC: specs/contract.md
# Description:exact component path and SHA-256 manifest verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E186_MANIFEST_USAGE\n' >&2; exit 64; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
manifest=$component/EXPECTED-MANIFEST.tsv
[ -f "$manifest" ] || { printf 'E186_MANIFEST_MISSING\n' >&2; exit 1; }
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete 2>/dev/null || true' EXIT HUP INT TERM
(cd "$component" && find . -type f ! -path './EXPECTED-MANIFEST.tsv' -print | sed 's#^./##' | LC_ALL=C sort) >"$tmp/paths"
awk -F '\t' 'NR==1{if(!($1=="path"&&$2=="sha256"))exit 1;next}NF!=2||$1==""||$2!~/^[0-9a-f]{64}$/||seen[$1]++{exit 1}{print $1}' "$manifest" >"$tmp/expected-paths"
cmp "$tmp/expected-paths" "$tmp/paths"
while IFS="$(printf '\t')" read -r path digest; do
    [ "$path" = path ] && continue
    [ "$(sha256sum "$component/$path" | awk '{print $1}')" = "$digest" ] || { printf 'E186_MANIFEST_DIGEST_MISMATCH %s\n' "$path" >&2; exit 1; }
done <"$manifest"
printf 'E186_E193_MANIFEST_VALID files=%s\n' "$(awk 'END{print NR-1}' "$manifest")"
