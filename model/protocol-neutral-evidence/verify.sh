#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: compare two fresh actual E118-E124 runs with frozen evidence
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/run.sh" "$tmp/a"
sh "$root/bin/run.sh" "$tmp/b"
for name in e118-contract e119-oidc e120-m2m e121-convergence e122-boundary e123-replay e124-invariance; do
  cmp "$root/expected/$name.tsv" "$tmp/a/reports/$name.tsv"
  cmp "$tmp/a/reports/$name.tsv" "$tmp/b/reports/$name.tsv"
done
for name in evidence-a.tsv evidence-b.tsv evidence-combined.tsv evidence-projection.tsv evidence-b-v2.tsv view-a.tsv view-b.tsv view-combined.tsv view-unmapped.tsv; do
  cmp "$tmp/a/$name" "$tmp/b/$name"
done
printf 'E118_E124_VERIFY_VALID\n'
