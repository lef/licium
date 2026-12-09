#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/scheduler.md
# Description: execute E88-E94 in one fresh workspace
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
out=$1
[ ! -e "$out" ] || { printf 'HOSTILE_SCHEDULER_OUTPUT_EXISTS\n' >&2; exit 1; }
mkdir -p "$out/reports" "$out/work"
for e in 88 89 90 91 92 93; do
    sh "$root/bin/e$e.sh" "$out/work/e$e" "$out/reports/e$e.tsv"
done
sh "$root/bin/e94.sh" "$out/work/e94" "$out/reports/e94.tsv" "$out/failing-traces.tsv"
printf 'E88_E94_SCHEDULER_VALID\n'
