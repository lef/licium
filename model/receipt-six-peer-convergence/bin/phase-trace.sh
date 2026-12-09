#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive the fixed partition, rejoin, and merge phase trace
# Globals: none
# Arguments: none
# Outputs: deterministic phase trace TSV
# Returns: zero on complete fixture processing
# State Effects: reads frozen fixtures without modifying them
# Idempotency: repeated execution produces the same phase trace
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
printf 'placement\tstep\tphase\tevent\tdelivery_allowed\tdeliveries\tleft_parent\tright_parent\n'
for placement in local-only synchronized; do
    step=1
    awk -F '\t' 'FNR>1 && NF{print $1 "\t" $2}' "$root/fixtures/validation-events.tsv" |
    while IFS='	' read -r event phase; do
        if [ "$event" = V03 ]; then
            printf '%s\t03\tpartition-open\t-\t0\t0\t-\t-\n' "$placement"
            step=4
        fi
        allowed=1; out_phase="$phase"; left=-; right=-
        if [ "$phase" = partition ]; then allowed=0; out_phase=partition; fi
        [ "$event" = V10 ] && left=r0
        [ "$event" = V11 ] && right=r0
        if [ "$event" = V12 ]; then left=r0; right=r0; fi
        printf '%s\t%02d\t%s\t%s\t%s\t0\t%s\t%s\n' "$placement" "$step" "$out_phase" "$event" "$allowed" "$left" "$right"
        step=$((step+1))
        if [ "$event" = V11 ]; then
            printf '%s\t13\trejoin\t-\t1\t0\tr0\tr0\n' "$placement"
            step=14
        fi
    done
    printf '%s\t15\treplay\tV13\t1\t0\tr0\tr0\n' "$placement"
done
printf '\n'
