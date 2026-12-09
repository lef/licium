#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/testing.md
# Description: verify the exact complete component file inventory against EXPECTED-MANIFEST.tsv
# Globals: none
# Arguments: none
# Outputs: E156_E164_MANIFEST_VALID with exact covered-file count
# Returns: zero only when path set and SHA-256 bytes match exactly
# State Effects: creates and removes private inventory files
# Idempotency: repeated verification changes no tracked state
set -eu

[ "$#" -eq 0 ] || { printf 'E156_MANIFEST_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
manifest=$project/EXPECTED-MANIFEST.tsv
[ -f "$manifest" ] || { printf 'E156_EXPECTED_MANIFEST_MISSING\n' >&2; exit 1; }
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e156-manifest.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

find "$project" -type f ! -path "$manifest" -print |
    sed "s#^$project/##" | LC_ALL=C sort >"$work/actual.paths"
awk -F '\t' 'NR>1 {print $1}' "$manifest" >"$work/expected.paths"
cmp "$work/expected.paths" "$work/actual.paths" || {
    printf 'E156_MANIFEST_PATH_SET_MISMATCH\n' >&2
    exit 1
}
while IFS="$(printf '\t')" read -r path expected; do
    [ "$path" = path ] && continue
    actual=$(openssl dgst -sha256 "$project/$path" | awk '{print $NF}')
    [ "$actual" = "$expected" ] || {
        printf 'E156_MANIFEST_HASH_MISMATCH: %s\n' "$path" >&2
        exit 1
    }
done <"$manifest"
count=$(awk 'END{print NR-1}' "$manifest")
printf 'E156_E164_MANIFEST_VALID files=%s\n' "$count"
