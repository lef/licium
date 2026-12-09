#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: exercise protocol-neutrality negative identities
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
printf '%s\n' \
  'evidence-a	external-a	display-name	text	lef	occurrence-a	binding-a	input-a	definition-a	executor-a	provenance-a' \
  'evidence-b	external-b	display-name	text	lef	occurrence-b	binding-b	input-b	definition-b	executor-b	provenance-b' >"$tmp/unmapped.tsv"
sh "$root/bin/evaluate.sh" "$tmp/unmapped.tsv" view >"$tmp/view.tsv"
[ "$(wc -l <"$tmp/view.tsv" | tr -d ' ')" -eq 2 ]
awk -F '\t' '!seen[$4]++' "$tmp/view.tsv" >"$tmp/value-only-mutant.tsv"
[ "$(wc -l <"$tmp/value-only-mutant.tsv" | tr -d ' ')" -eq 1 ]
! cmp "$tmp/view.tsv" "$tmp/value-only-mutant.tsv" >/dev/null 2>&1
(cd "$root" && sha256sum -c fixtures/consumer.sha256 >/dev/null)
printf 'E118_E124_SELF_TEST_VALID\n'
