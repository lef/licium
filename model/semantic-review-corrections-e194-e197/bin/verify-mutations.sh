#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: ordinary-oracle mutation strength verifier
# SPEC: specs/contract.md
# Description: Requires ordinary oracle rejection plus the intended illegal artifact.
# Globals: none
# Arguments: fresh output directory.
# Outputs: normal and mutant artifacts, oracle logs, and mutation relation.
# Returns: zero only if all six real decision mutants are specifically killed.
# State Effects: writes only the declared fresh directory.
# Idempotency: reproducible with fresh outputs.
set -eu
[ "$#" -eq 1 ] || exit 64
work=$1
[ ! -e "$work" ] || exit 73
mkdir -p "$work"
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
legacy=$repo/model/semantic-saturation-e186-e193
for group in protocol algebra sequence; do
    LICIUM_MAP_MUTATION=none LICIUM_MUTATION=none sh "$bin/verify.sh" "$work/normal-$group" "$group" >"$work/normal-$group.log"
done
printf 'mutation_id\tordinary_oracle_exit\tspecific_illegal_artifact\tstatus\n' >"$work/mutations.tsv"
for mutation in ST27 ST40 ST43 ST47 ST48 ST49; do
    map=none; evaluator=none
    case $mutation in
        ST27|ST40|ST43) map=$mutation; group=protocol ;;
        ST47|ST48) evaluator=$mutation; group=sequence ;;
        ST49) evaluator=$mutation; group=algebra ;;
    esac
    out=$work/$mutation
    rc=0
    LICIUM_MAP_MUTATION=$map LICIUM_MUTATION=$evaluator \
        sh "$bin/verify.sh" "$out" "$group" >"$out.log" 2>&1 || rc=$?
    [ "$rc" -eq 1 ] && [ -f "$out/checks.tsv" ]
    case $mutation in
        ST27)
            grep -Fxq "$(printf 'valid-artifact\tFAIL')" "$out/checks.tsv"
            awk -F '\t' 'FNR==1{next}FILENAME==ARGV[1]{producer[$2]=$1;next}
                $3==producer[$1]{n++}END{exit n!=2}' \
                "$legacy/fixtures/protocol-bindings.tsv" "$out/valid/mapped.tsv" ;;
        ST40|ST43)
            if [ "$mutation" = ST40 ]; then case_id=binding; else case_id=provenance; fi
            grep -Fxq "$(printf '%s-atomic\tFAIL' "$case_id")" "$out/checks.tsv"
            cmp "$legacy/expected/e191-protocol-integration.tsv" "$out/$case_id/mapped.tsv"
            [ "$(sed -n '1p' "$out/$case_id/exit-code")" -eq 0 ] ;;
        ST47|ST48)
            for backend in posix sqlite; do
                grep -Fxq "$(printf 'base-%s-relations\tFAIL' "$backend")" "$out/checks.tsv"
                cmp "$legacy/expected/e190-sequence.tsv" "$out/base-$backend/e190-sequence.tsv"
                [ "$(wc -l <"$out/base-$backend/e190-sequence-relations.tsv")" -eq 10 ]
                if [ "$mutation" = ST47 ]; then
                    awk -F '\t' '$3=="occurrence-1"&&$4==3{a++}$3=="occurrence-3"&&$4==1{b++}
                        END{exit !(a==1&&b==1)}' "$out/base-$backend/e190-sequence-relations.tsv"
                else
                    awk -F '\t' '$3=="occurrence-1"&&$6=="provenance-b"{a++}$3=="occurrence-2"&&$6=="provenance-a"{b++}
                        END{exit !(a==1&&b==1)}' "$out/base-$backend/e190-sequence-relations.tsv"
                fi
            done ;;
        ST49)
            for backend in posix sqlite; do
                grep -Fxq "$(printf 'overlap-%s-set\tFAIL' "$backend")" "$out/checks.tsv"
                awk -F '\t' '$6=="alice"&&$7=="engineer"{n++}END{exit n!=2}' "$out/overlap-$backend/union.tsv"
            done ;;
    esac
    printf '%s\t%s\t1\tKILLED\n' "$mutation" "$rc" >>"$work/mutations.tsv"
done
awk '1' "$work/mutations.tsv"
printf 'E197_MUTATIONS_VALID mutations=6 normal_groups=3\n'
