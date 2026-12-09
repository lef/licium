#!/bin/sh
# Tier: 3
# Role: exact component manifest verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
manifest=$c/EXPECTED-MANIFEST.tsv
[ -f "$manifest" ] || { printf '%s\n' 'E178_E185_MANIFEST_MISSING' >&2; exit 1; }
work=${TMPDIR:-/tmp}/licium-e178-manifest.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
find "$c" -type f ! -path "$manifest" -print | LC_ALL=C sort | while IFS= read -r path; do sha256sum "$path" | awk -v c="$c/" '{sub(c,"",$2);print $2"\t"$1}'; done >"$work/actual.tsv"
cmp "$manifest" "$work/actual.tsv" || { diff -u "$manifest" "$work/actual.tsv" >&2 || true; exit 1; }
rows=$(wc -l <"$manifest" | tr -d ' ')
printf 'E178_E185_MANIFEST_VALID files=%s\n' "$rows"
