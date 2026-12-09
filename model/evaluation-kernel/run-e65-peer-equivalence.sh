#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e65-executor-equivalence; tmp=${TMPDIR:-/tmp}/licium-e65-peer-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15; mkdir "$tmp"
for side in local peer; do { cat "$e/source.sql"; cat "$e/source-$side.sql"; } | sqlite3 "$tmp/$side.db"; done
: > "$tmp/actual.tsv"
for item in 'cache-dispositions:evaluate-peer-cache-dispositions.sql' 'result-graph:evaluate-peer-result-graph.sql' 'selected-values:evaluate-peer-selected-values.sql'; do name=${item%%:*}; evaluator=${item#*:}; for side in local peer; do sqlite3 -batch -noheader -tabs "$tmp/$side.db" < "$e/$evaluator" > "$tmp/$name-$side.tsv"; done; if diff "$tmp/$name-local.tsv" "$tmp/$name-peer.tsv" >/dev/null 2>&1; then n=0; else n=1; fi; printf '%s\t%s\n' "$name" "$n" >> "$tmp/actual.tsv"; done
diff -u "$e/expected-peer-equivalence.tsv" "$tmp/actual.tsv"
echo 'ok e65-peer-equivalence'
