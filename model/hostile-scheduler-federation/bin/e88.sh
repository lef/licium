#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: prove exact replay of the eight-operation trace
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
work=$1 report=$2
mkdir -p "$work"
sh "$root/bin/scheduler.sh" "$root/traces/e88.tsv" "$work/a" >"$work/a.out"
sh "$root/bin/scheduler.sh" "$root/traces/e88.tsv" "$work/b" >"$work/b.out"
cmp "$work/a.out" "$work/b.out"
cmp "$work/a/final.tsv" "$work/b/final.tsv"
printf 'trace-replay\toperations-8\tbyte-identical\n' >"$report"
printf 'trace-state\tinventory-headset-view-diagnostics\tdeterministic\n' >>"$report"
