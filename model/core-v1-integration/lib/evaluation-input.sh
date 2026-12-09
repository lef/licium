#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: domain
# SPEC: specs/kernel.md
# Description: carry a checked Root slice into the existing evaluator with optional test-only observations
# Globals: kernel functions and CORE_V1_AFTER_CHECK, CORE_V1_EVALUATION_TRACE, CORE_V1_USE_MUTANT
# Arguments: evaluate_checked_input PEER ROOT DEFINITION RECEIPT BINDING SEMANTICS SHAPE
# Outputs: the unchanged legacy eligible/ineligible relation; optional raw test observations
# Returns: nonzero on input resolution or instrumentation failure
# State Effects: private temporary files only; an explicitly selected test hook owns its declared state changes
# Idempotency: without a test hook identical inputs produce identical semantic output

evaluation_snapshot() (
    es_peer=$1 es_root=$2 es_out=$3
    # Do not mask an export error behind a successful awk/sort pipeline.
    "${backend:?kernel backend required}" export "$es_peer" >"$es_out.inventory" || exit 1
    awk -F '\t' -v root="$es_root" '
        { row[$1]=$0; kind[$1]=$2; members[$1]=$9; count[$1]++ }
        END {
            if(count[root]!=1 || kind[root]!="root") exit 1
            n=split(members[root], m, /,/)
            for(i=1;i<=n;i++) if(m[i]!="" && m[i]!="-" && count[m[i]]!=1) exit 1
            print row[root]
            for(i=1;i<=n;i++) if(m[i]!="" && m[i]!="-") print row[m[i]]
        }
    ' "$es_out.inventory" >"$es_out.unsorted" || exit 1
    LC_ALL=C sort -u "$es_out.unsorted" >"$es_out"
)

evaluation_capability() {
    awk -F '\t' '
        $1=="executor_capability" && $2=="executor-v1" && $4=="present" {
            if($3=="select") s=1
            if($3=="typed-compare") t=1
        }
        END { print (s&&t ? "present" : "missing") }
    ' "$1"
}

evaluate_checked_input() (
    ei_peer=$1 ei_root=$2 ei_definition=$3 ei_receipt=$4
    ei_binding=$5 ei_semantics=$6 ei_shape=$7
    ei_mutant=${CORE_V1_USE_MUTANT:-none}
    case $ei_mutant in none|latest|cached-boolean) ;; *) fail CORE_V1_USE_MUTANT_INVALID ;; esac
    ei_work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-input.XXXXXX")
    trap 'rm -rf "$ei_work"' EXIT HUP INT TERM
    ei_trace=${CORE_V1_EVALUATION_TRACE:-$ei_work/trace}
    [ ! -e "$ei_trace" ] || fail CORE_V1_TRACE_NOT_FRESH
    mkdir -p "$ei_trace"
    evaluation_snapshot "$ei_peer" "$ei_root" "$ei_work/checked" || fail CORE_V1_INPUT_UNAVAILABLE
    cp "$ei_work/checked" "$ei_trace/checked.input.tsv"
    cp "$ei_peer/local/relations.tsv" "$ei_trace/checked.local.tsv"
    ei_check_cap=$(evaluation_capability "$ei_trace/checked.local.tsv")
    if [ -n "${CORE_V1_EVALUATION_TRACE:-}" ]; then derive_headset "$ei_peer" >"$ei_trace/checked.heads.tsv"; fi
    if [ -n "${CORE_V1_AFTER_CHECK:-}" ]; then
        sh "$CORE_V1_AFTER_CHECK" "$ei_peer" "$ei_root" || fail CORE_V1_CHECK_HOOK_FAILED
    fi
    ei_used_root=$ei_root
    ei_input=$ei_work/checked
    if [ "$ei_mutant" = latest ]; then
        ei_used_root=$(derive_headset "$ei_peer")
        evaluation_snapshot "$ei_peer" "$ei_used_root" "$ei_work/substituted" || fail CORE_V1_INPUT_UNAVAILABLE
        ei_input=$ei_work/substituted
    fi
    cp "$ei_input" "$ei_trace/attempted.input.tsv"
    cp "$ei_peer/local/relations.tsv" "$ei_trace/used.local.tsv"
    ei_use_cap=$(evaluation_capability "$ei_trace/used.local.tsv")
    if [ -n "${CORE_V1_EVALUATION_TRACE:-}" ]; then derive_headset "$ei_peer" >"$ei_trace/used.heads.tsv"; fi
    printf 'checked\t%s\nuse\t%s\n' "$ei_check_cap" "$ei_use_cap" >"$ei_trace/capabilities.tsv"
    printf 'requested\t%s\nchecked\t%s\nattempted\t%s\ndefinition\t%s\nreceipt\t%s\nbinding\t%s\nsemantics\t%s\nshape\t%s\n' \
        "$ei_root" "$ei_root" "$ei_used_root" "$ei_definition" "$ei_receipt" \
        "$ei_binding" "$ei_semantics" "$ei_shape" >"$ei_trace/bindings.tsv"
    : >"$ei_trace/selected.tsv"
    : >"$ei_trace/provenance.tsv"
    : >"$ei_trace/consumed.input.tsv"
    # This local declaration is the legacy executor's use-time condition,
    # not an OS resource lease. The dedicated mutant reuses the earlier fact.
    ei_allowed=$ei_use_cap
    if [ "$ei_mutant" = cached-boolean ]; then ei_allowed=$ei_check_cap; fi
    if [ "$ei_allowed" != present ] && [ "${CORE_V1_MUTANT:-none}" != IV06 ]; then
        printf 'ineligible\tCAPABILITY_MISSING\n'
        exit 0
    fi
    cp "$ei_input" "$ei_trace/consumed.input.tsv"
    awk -F '\t' -v mutant="${CORE_V1_MUTANT:-none}" -v control="${CORE_V1_H2_CONTROL:-none}" -v trace="$ei_trace" '
        BEGIN { OFS="\t" }
        $2=="source_occurrence" { producer[$1]=$3 }
        $2=="association" && $3=="entity-lef" {
            if($4=="display-name") {display=$5; occurrences=split($6,o,/,/)}
            if($4=="preferred-language") language=$5
            if($4=="display-name" || $4=="preferred-language") {
                selected[++ns]=$3 OFS $4 OFS $5
                refs[ns]=$6
            }
        }
        END {
            for(i=1;i<=ns;i++) {
                print selected[i] >> (trace "/selected.tsv")
                n=split(refs[i], r, /,/)
                for(j=1;j<=n;j++) if(r[j]!="" && r[j]!="-")
                    print selected[i],r[j],producer[r[j]] >> (trace "/provenance.tsv")
            }
            if(language=="") language="-"
            if(control=="occurrence-collapse") occurrences=1
            print "eligible",display,language,occurrences+0,(mutant=="IV08"?"SECRET-E148":0)
        }
    ' "$ei_input"
    LC_ALL=C sort -o "$ei_trace/selected.tsv" "$ei_trace/selected.tsv"
    LC_ALL=C sort -o "$ei_trace/provenance.tsv" "$ei_trace/provenance.tsv"
)
