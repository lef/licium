#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: compare two fresh actual topology runs with frozen semantic evidence
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/run.sh" "$tmp/a"
sh "$root/bin/run.sh" "$tmp/b"
for name in e102-pinned-evaluation e103-topology-harness e104-six-chain e105-ancestry e106-star e107-three-plus-three e108-two-plus-four e109-routing-cycles e110-comparison; do
    cmp "$root/expected/$name.tsv" "$tmp/a/reports/$name.tsv"
    cmp "$tmp/a/reports/$name.tsv" "$tmp/b/reports/$name.tsv"
done
for name in scenario-results.tsv evidence.tsv evaluator-requests.tsv routing-observations.tsv; do cmp "$tmp/a/$name" "$tmp/b/$name"; done
printf 'E102_E110_VERIFY_VALID\n'
