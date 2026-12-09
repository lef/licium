#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: compare E132-E139 reports across fresh replay roots
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
a=$root/adversarial
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/run-adversarial.sh" "$tmp/a" >/dev/null
sh "$root/run-adversarial.sh" "$tmp/b" >/dev/null
for name in e132-reason-counts e132-validation e133-properties e134-summary e135-summary e136-resource-status e137-receipts e137-eligibility e138-equivalence; do
  cmp "$a/expected/$name.tsv" "$tmp/a/reports/$name.tsv"
  cmp "$tmp/a/reports/$name.tsv" "$tmp/b/reports/$name.tsv"
done
for name in validator-oracle.tsv closure-oracle.tsv negation-oracle.tsv resource-sqlite.tsv receipt-receipts-sqlite.tsv receipt-eligibility-sqlite.tsv; do
  cmp "$tmp/a/work/$name" "$tmp/b/work/$name"
done
mkdir "$tmp/poisoned"; printf 'do-not-touch\n' >"$tmp/poisoned/sentinel"; awk '1' "$tmp/poisoned/sentinel" >"$tmp/sentinel-before"
set +e; sh "$root/run-adversarial.sh" "$tmp/poisoned" >"$tmp/fresh-out" 2>"$tmp/fresh-err"; status=$?; set -e
test "$status" -eq 73; grep -Fx 'E132_E139_OUTPUT_NOT_FRESH' "$tmp/fresh-err" >/dev/null; cmp "$tmp/sentinel-before" "$tmp/poisoned/sentinel"
test "$(find "$tmp/poisoned" -mindepth 1 -maxdepth 1 -type f | wc -l | awk '{print $1}')" -eq 1
printf 'E132_E139_VERIFY_VALID\n'
