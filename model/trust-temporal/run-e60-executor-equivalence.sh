#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e60-pinned-trust-result
tmp=${TMPDIR:-/tmp}/licium-e60-executor-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15
mkdir "$tmp"
for side in local peer
do
    { cat "$e/source.sql"; cat "$e/source-$side.sql"; } | sqlite3 "$tmp/$side.db"
done
: > "$tmp/actual.tsv"
for relation in \
    'definition-validation:evaluate-definition-validation.sql' \
    'result-edges:evaluate-result-graph-edges.sql' \
    'trust-statuses:evaluate-result-statuses.sql'
do
    name=${relation%%:*}
    evaluator=${relation#*:}
    for side in local peer
    do
        sqlite3 -batch -noheader -tabs "$tmp/$side.db" < "$e/$evaluator" > "$tmp/$name-$side.tsv"
    done
    if diff "$tmp/$name-local.tsv" "$tmp/$name-peer.tsv" >/dev/null 2>&1
    then
        diff_count=0
    else
        diff_count=1
    fi
    printf '%s\t%s\n' "$name" "$diff_count" >> "$tmp/actual.tsv"
done
diff -u "$e/expected-executor-equivalence.tsv" "$tmp/actual.tsv"
echo 'ok e60-executor-equivalence'
