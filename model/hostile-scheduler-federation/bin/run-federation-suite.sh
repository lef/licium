#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/federation.md
# Description: execute E95-E101 with an actual OIDC flow and deterministic comparison vectors
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
out=$1
[ ! -e "$out" ] || { printf 'FEDERATION_OUTPUT_EXISTS\n' >&2; exit 1; }
mkdir -p "$out/reports" "$out/work"
sh "$root/bin/e95.sh" "$out/reports/e95.tsv"
sh "$root/bin/e96.sh" "$out/work/oidc" "$out/reports/e96.tsv"
sh "$root/bin/e97.sh" "$out/work/oidc/evidence.json" "$out/reports/e97.tsv"
sh "$root/bin/e98.sh" "$out/work/e98" "$out/reports/e98.tsv"
sh "$root/bin/e99.sh" "$out/work/oidc/evidence.json" "$out/work/oidc/claims.json" "$out/reports/e99.tsv"
sh "$root/bin/e100.sh" "$out/reports/e100.tsv"
sh "$root/bin/e101.sh" "$out/work/oidc/negative-protocol.tsv" "$out/reports/e101.tsv"
printf 'E95_E101_FEDERATION_VALID\n'
