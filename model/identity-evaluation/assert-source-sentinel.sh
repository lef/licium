#!/bin/sh
set -eu
if test "$#" -ne 3; then echo 'usage: assert-source-sentinel.sh LABEL SOURCE COUNT-SQL' >&2; exit 2; fi
label=$1; source_sql=$2; count_sql=$3
count=$({ cat "$source_sql"; printf '%s\n' "$count_sql"; } | sqlite3 -batch -noheader :memory:)
case $count in ''|*[!0-9]*) echo "invalid sentinel count for $label: $count" >&2; exit 1;; esac
if test "$count" -lt 1; then echo "missing source sentinel: $label" >&2; exit 1; fi
echo "ok $label source-sentinel-non-vacuity"
