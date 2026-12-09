#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: compare E88-E101 actual reports with fixed expected evidence
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/run-scheduler-suite.sh" "$tmp/scheduler"
sh "$root/bin/run-federation-suite.sh" "$tmp/federation"
for spec in \
 '88 trace scheduler' '89 topologies scheduler' '90 partition scheduler' \
 '91 sessions scheduler' '92 crash scheduler' '93 multi-head scheduler' '94 matrix scheduler' \
 '95 topology federation' '96 broker federation' '97 evidence federation' \
 '98 closure federation' '99 mapping federation' '100 revision federation' '101 comparison federation'
do
    set -- $spec
    cmp "$root/expected/e$1-$2.tsv" "$tmp/$3/reports/e$1.tsv"
done
printf 'E88_E101_VERIFY_VALID\n'
