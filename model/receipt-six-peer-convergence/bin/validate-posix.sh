#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: independently evaluate validation events with POSIX awk
# Globals: none
# Arguments: optional definitions and validation-event fixture paths
# Outputs: deterministic validation result TSV
# Returns: zero on complete relation processing
# State Effects: reads input relations without modifying them
# Idempotency: repeated execution over the same inputs produces identical results
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
awk -F '\t' '
    BEGIN { OFS="\t" }
    FILENAME==ARGV[1] && FNR>1 && NF { schema[$1]=$2; class[$1]=$4; next }
    FILENAME==ARGV[2] && FNR==1 { print; next }
    FILENAME==ARGV[2] && NF {
        d=$4; v=$5
        if (v=="validator-v1" && schema[d]=="schema-v2") { result="retained"; finding="UNKNOWN_SCHEMA"; accepted=0 }
        else if (class[d]=="unsupported") { result="rejected"; finding="UNSUPPORTED_SEMANTICS"; accepted=0 }
        else if (class[d]=="negative-cycle") { result="rejected"; finding="NEGATIVE_CYCLE"; accepted=0 }
        else if (class[d]=="size9") { result="rejected"; finding="RESOURCE_LIMIT"; accepted=0 }
        else { result="accepted"; finding="ACCEPTED"; accepted=1 }
        print $1,$2,$3,$4,$5,$6,$7,result,finding,accepted
    }
    END { print "" }
' "$root/fixtures/definitions.tsv" "$root/fixtures/validation-events.tsv"
