#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: prove independence and ancestry mutations are rejected
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
evaluate="$root/bin/evaluate.sh"
printf 'root-occurrence-relay\tdef-occurrence\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$tmp/relay.req"
sh "$evaluate" "$root/fixtures/independence.tsv" "$tmp/relay.req" >"$tmp/relay.out"
grep -Fxq 'rejected	EVIDENCE_INDEPENDENCE_UNSATISFIED' "$tmp/relay.out"
awk -F '\t' -v OFS='\t' '$1=="def-occurrence" { $10="distinct-root-only" } { print }' "$root/fixtures/independence.tsv" >"$tmp/unsupported.tsv"
sh "$evaluate" "$tmp/unsupported.tsv" "$tmp/relay.req" >"$tmp/unsupported.out"
grep -Fxq 'rejected	EVIDENCE_DEFINITION_UNSUPPORTED' "$tmp/unsupported.out"
printf 'root-cycle\tdef-single\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$tmp/cycle.req"
sh "$evaluate" "$root/fixtures/ancestry.tsv" "$tmp/cycle.req" >"$tmp/cycle.out"
grep -Fxq 'rejected	EVIDENCE_ANCESTRY_CYCLE' "$tmp/cycle.out"
printf 'E111_E117_SELF_TEST_VALID\n'
