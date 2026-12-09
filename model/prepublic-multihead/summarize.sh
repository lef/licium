#!/bin/sh
# From repository root: sh model/prepublic-multihead/summarize.sh [RUNS_DIR]
set -eu
LC_ALL=C
export LC_ALL
runs=${1:-model/prepublic-multihead/runs}
printf 'batch\tcase\texit\tlimit_s\telapsed_ms\tgenerated\tdistinct\tqueue\tdepth\tstats\tdisposition\traw_sha256\n'
for meta in "$runs"/*/*.status.tsv; do
  [ -f "$meta" ] || continue
  group=${meta%/*}
  group=${group##*/}
  awk -F '\t' -v batch="$group" '
    BEGIN { OFS = "\t"; generated = distinct = queue = depth = "NA"; stats = "unavailable" }
    FNR == NR && FNR == 2 { name = $1; rc = $2; cap = $3; ms = $4; sha = ($5 == "" ? "NA" : $5); next }
    /^Progress\([0-9]+\)/ {
      s = $0
      sub(/^Progress\(/, "", s)
      sub(/\).*$/, "", s)
      depth = s
      s = $0
      sub(/^.*: /, "", s)
      gsub(/,/, "", s)
      split(s, x, " ")
      generated = x[1]; distinct = x[6]; queue = x[12]; stats = "progress"
    }
    /^[0-9,]+ states generated, [0-9,]+ distinct states found, [0-9,]+ states left on queue\.$/ {
      s = $0; gsub(/,/, "", s); split(s, x, " ")
      generated = x[1]; distinct = x[4]; queue = x[8]; stats = "final"
      depth = "NA"
    }
    /^The depth of the complete state graph search is [0-9]+\.$/ {
      split($0, x, " "); depth = x[10]; sub(/\.$/, "", depth)
    }
    /^Model checking completed\. No error has been found\.$/ { completed = 1 }
    /^Error: (Invariant|Action property) .* is violated\.$/ { violation = 1 }
    END {
      outcome = "not-exhausted-error"
      if (rc == 0 && completed && queue == 0 && stats == "final") outcome = "exhausted"
      if (rc == 124 || rc == 137) outcome = "not-exhausted-timeout"
      if ((rc == 12 || rc == 13) && violation) outcome = "stopped-on-counterexample"
      print batch, name, rc, cap, ms, generated, distinct, queue, depth, stats, outcome, sha
    }
  ' "$meta" "${meta%.status.tsv}.log"
done
