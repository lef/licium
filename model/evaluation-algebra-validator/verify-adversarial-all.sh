#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run E132-E139 gates in an owned session and audit process exit
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
setsid sh "$root/adversarial/bin/suite.sh" >"$tmp/suite.log" 2>&1 &
pid=$!; sid=$pid; printf '%s\n' "$sid" >"$tmp/session-id"
set +e; wait "$pid"; status=$?; set -e
awk '1' "$tmp/suite.log"
remaining=$(ps -eo sid=,pid=,args= | awk -v sid="$sid" '$1==sid{n++}END{print n+0}')
test "$remaining" -eq 0 || { printf 'E132_E139_PROCESS_LEAK sid=%s count=%s\n' "$sid" "$remaining" >&2; exit 1; }
printf 'E132_E139_PROCESS_AUDIT_VALID\tsid=%s\tremaining=0\n' "$sid"
test "$status" -eq 0 || exit "$status"
printf 'E132_E139_ALL_VALID\n'
