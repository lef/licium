#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: near-miss controls through the actual Evidence mapper
# SPEC: specs/contract.md
# Description: Derives Binding controls, invokes the mapper, and observes actual artifacts.
# Globals: none
# Arguments: View, Evidence, Bindings, controls, fresh output directory, mutation.
# Outputs: exact control relation and retained mapper inputs and diagnostics.
# Returns: zero only for the declared normal rejection or actual illegal mapping.
# State Effects: writes only the fresh output directory.
# Idempotency: deterministic under fresh output paths.
set -eu
[ "$#" -eq 6 ] || exit 64
view=$1 evidence=$2 bindings=$3 controls=$4 out=$5 mutation=$6
case $mutation in none|ST40|ST43) ;; *) exit 64 ;; esac
[ ! -e "$out" ] || exit 73
mkdir -p "$out"
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
printf 'control_id\tmapped_occurrence_count\tmapped_provenance_count\tstatus\n' >"$out/controls.tsv"
while IFS="$(printf '\t')" read -r id evidence_id occurrence binding source target provenance expected; do
    [ "$id" = control_id ] && continue
    awk -F '\t' -v OFS='\t' -v e="$evidence_id" -v o="$occurrence" -v b="$binding" \
        -v s="$source" -v t="$target" -v p="$provenance" \
        'NR>1&&$2==e{$3=o;$4=b;$5=s;$6=t;$7=p;n++}{print}END{if(n!=1)exit 1}' \
        "$bindings" >"$out/$id.bindings.tsv"
    rc=0
    LICIUM_MAP_MUTATION=$mutation sh "$bin/map-protocol-evidence.sh" "$view" "$evidence" \
        "$out/$id.bindings.tsv" "$out/$id.mapped.tsv" >"$out/$id.stdout" 2>"$out/$id.stderr" || rc=$?
    case $mutation:$id in
        ST40:PB01|ST43:PB02)
            [ "$rc" -eq 0 ]
            awk -F '\t' -v e="$evidence_id" -v o="$occurrence" -v p="$provenance" \
                'NR>1&&$1==e&&$4==o&&$6==p{n++}END{exit n!=1}' "$out/$id.mapped.tsv"
            if [ "$mutation" = ST40 ]; then status=UNBOUND_EVIDENCE_MAPPED
            else status=SOURCE_PROVENANCE_NEAR_MISS_MAPPED; fi
            printf '%s\t1\t1\t%s\n' "$id" "$status" >>"$out/controls.tsv" ;;
        *)
            [ "$rc" -eq 41 ] && [ ! -e "$out/$id.mapped.tsv" ] && [ ! -s "$out/$id.stdout" ]
            grep -Fxq BINDING_UNAVAILABLE "$out/$id.stderr"
            [ "$expected" = BINDING_UNAVAILABLE ]
            printf '%s\t0\t0\t%s\n' "$id" "$expected" >>"$out/controls.tsv" ;;
    esac
done <"$controls"
