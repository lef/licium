#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive the bounded Receipt availability relation from frozen events
# Globals: none
# Arguments: none
# Outputs: deterministic TSV availability rows
# Returns: zero on a complete derivation and nonzero on invalid input processing
# State Effects: reads frozen fixtures without modifying them
# Idempotency: repeated execution produces the same normalized relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
awk -F '\t' '
    BEGIN { OFS="\t"; peer[1]="A";peer[2]="B";peer[3]="C";peer[4]="D";peer[5]="E";peer[6]="F" }
    FILENAME==ARGV[1] && FNR>1 && NF { n=split($6,c,/,/); rows[$1]=3+n; next }
    FILENAME==ARGV[2] && FNR>1 && NF { occurrences[$3]++; total[$3]+=rows[$4]; allocc++; allrows+=rows[$4]; next }
    END {
        print "placement","peer","occurrences","rows"
        for(i=1;i<=6;i++) print "local-only",peer[i],occurrences[peer[i]]+0,total[peer[i]]+0
        for(i=1;i<=6;i++) print "synchronized",peer[i],allocc,allrows
        print ""
    }
' "$root/fixtures/definitions.tsv" "$root/fixtures/validation-events.tsv"
