#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: expected-first real-path correction oracle
# SPEC: specs/contract.md
# Description: Checks real mapper and evaluator artifacts with finite independent oracles.
# Globals: LICIUM_MAP_MUTATION, LICIUM_MUTATION, LICIUM_TEST_SHELL select bounded controls.
# Arguments: fresh work directory and protocol, algebra, sequence, or errors.
# Outputs: checks.tsv plus retained inputs, outputs, and diagnostics.
# Returns: zero only when every requested ordinary assertion passes.
# State Effects: writes only the fresh work directory.
# Idempotency: reproducible with fresh work directories.
set -eu
[ "$#" -eq 2 ] || exit 64
work=$1
group=$2
target_shell=${LICIUM_TEST_SHELL:-sh}
case $target_shell in sh|yash|dash|busybox) ;; *) exit 64 ;; esac
case $group in protocol|algebra|sequence|errors) ;; *) exit 64 ;; esac
[ ! -e "$work" ] || exit 73
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
legacy=$repo/model/semantic-saturation-e186-e193
mkdir -p "$work"
export LC_ALL=C
failures=0
printf 'case_id\tstatus\n' >"$work/checks.tsv"
pass() { printf '%s\tPASS\n' "$1" >>"$work/checks.tsv"; }
fail() { printf '%s\tFAIL\n' "$1" >>"$work/checks.tsv"; failures=$((failures + 1)); }
equal() {
    if cmp -s "$2" "$3"; then pass "$1"; else
        fail "$1"
        diff -u "$2" "$3" >"$work/$1.diff" 2>&1 || :
    fi
}
shell_run() {
    if [ "$target_shell" = busybox ]; then busybox sh "$@"; else "$target_shell" "$@"; fi
}
evaluate() {
    LICIUM_EVALUATION_SCOPE=relations LICIUM_FIXTURE_DIR="$2" \
        shell_run "$legacy/bin/evaluate-$1.sh" "$3" >"$3.log" 2>&1
}
make_fixtures() { mkdir -p "$1"; cp "$legacy"/fixtures/*.tsv "$1/"; }

if [ "$group" = protocol ]; then
    for case_id in valid binding provenance absent duplicate missing source-first source-last source-replay; do
        dir=$work/$case_id
        mkdir "$dir"
        cp "$legacy/fixtures/protocol-bindings.tsv" "$dir/bindings.tsv"
        view=$component/fixtures/view.tsv
        evidence=$component/fixtures/evidence.tsv
        case $case_id in
            binding) awk -F '\t' 'BEGIN{OFS="\t"}NR==3{$4="WRONG-BINDING"}{print}' "$legacy/fixtures/protocol-bindings.tsv" >"$dir/bindings.tsv" ;;
            provenance) awk -F '\t' 'BEGIN{OFS="\t"}NR==3{$5="WRONG-PROVENANCE"}{print}' "$legacy/fixtures/protocol-bindings.tsv" >"$dir/bindings.tsv" ;;
            absent) view=$component/fixtures/absent-view.tsv ;;
            duplicate) awk '1;NR==2{print}' "$legacy/fixtures/protocol-bindings.tsv" >"$dir/bindings.tsv" ;;
            missing) sed -n '1,2p' "$legacy/fixtures/protocol-bindings.tsv" >"$dir/bindings.tsv" ;;
            source-first)
                awk -F '\t' 'BEGIN{OFS="\t"}NR==2{original=$0;$7="WRONG-BINDING";print;$0=original}{print}' "$evidence" >"$dir/evidence.tsv"
                evidence=$dir/evidence.tsv ;;
            source-last)
                awk -F '\t' 'BEGIN{OFS="\t"}{print}NR==2{$7="WRONG-BINDING";print}' "$evidence" >"$dir/evidence.tsv"
                evidence=$dir/evidence.tsv ;;
            source-replay)
                awk '1;{print}' "$evidence" >"$dir/evidence.tsv"
                evidence=$dir/evidence.tsv ;;
        esac
        rc=0
        shell_run "$legacy/bin/map-protocol-evidence.sh" "$view" "$evidence" "$dir/bindings.tsv" "$dir/mapped.tsv" >"$dir/stdout" 2>"$dir/stderr" || rc=$?
        printf '%s\n' "$rc" >"$dir/exit-code"
        if [ "$case_id" = valid ] || [ "$case_id" = source-replay ]; then
            if [ "$rc" -eq 0 ]; then pass "$case_id-exit"; else fail "$case_id-exit"; fi
            equal "$case_id-artifact" "$legacy/expected/e191-protocol-integration.tsv" "$dir/mapped.tsv"
            continue
        fi
        case $case_id in
            binding|provenance) status=BINDING_UNAVAILABLE; wanted_rc=41 ;;
            absent) status=LOCAL_VIEW_UNAVAILABLE; wanted_rc=43 ;;
            duplicate|missing) status=EVIDENCE_CARDINALITY_INVALID; wanted_rc=42 ;;
            source-first|source-last) status=EVIDENCE_IDENTITY_COLLISION; wanted_rc=44 ;;
        esac
        if [ "$rc" -eq "$wanted_rc" ]; then pass "$case_id-exit"; else fail "$case_id-exit"; fi
        if [ ! -e "$dir/mapped.tsv" ]; then pass "$case_id-atomic"; else fail "$case_id-atomic"; fi
        if [ ! -s "$dir/stdout" ]; then pass "$case_id-no-success"; else fail "$case_id-no-success"; fi
        if grep -Fxq "$status" "$dir/stderr"; then pass "$case_id-typed"; else fail "$case_id-typed"; fi
        leftover=$(find "$dir" -name 'mapped.tsv.stage.*' -print)
        if [ -z "$leftover" ]; then pass "$case_id-cleanup"; else fail "$case_id-cleanup"; fi
    done
fi

if [ "$group" = errors ]; then
    for name in relations algebra-operations sequence-elements; do
        fixtures=$work/fixtures-$name
        make_fixtures "$fixtures"
        rm "$fixtures/$name.tsv"
        for backend in posix sqlite; do
            out=$work/$name-$backend
            rc=0
            # Execute directly: putting evaluate() in a conditional disables sh errexit inside it.
            LICIUM_EVALUATION_SCOPE=relations LICIUM_FIXTURE_DIR=$fixtures \
                shell_run "$legacy/bin/evaluate-$backend.sh" "$out" >"$out.log" 2>&1 || rc=$?
            if [ "$rc" -ne 0 ] && grep -Fq "$name.tsv" "$out.log"; then pass "$name-$backend-error"; else fail "$name-$backend-error"; fi
            if [ ! -e "$out" ]; then pass "$name-$backend-atomic"; else fail "$name-$backend-atomic"; fi
            leftover=$(find "$work" -name "$name-$backend.tmp.*" -print)
            if [ -z "$leftover" ]; then pass "$name-$backend-cleanup"; else fail "$name-$backend-cleanup"; fi
        done
    done
fi

if [ "$group" = algebra ]; then
    for variant in base overlap replay permutation diamond; do
        fixtures=$work/fixtures-$variant
        make_fixtures "$fixtures"
        case $variant in
            overlap)
                printf 'root-b\trole\talice\tengineer\ttext\n' >>"$fixtures/relations.tsv" ;;
            replay)
                awk '1;NR>1{print}' "$legacy/fixtures/relations.tsv" >"$fixtures/relations.tsv" ;;
            permutation)
                awk 'NR==1{print;next}{row[NR]=$0}END{for(i=NR;i>1;i--)print row[i]}' "$legacy/fixtures/relations.tsv" >"$fixtures/relations.tsv" ;;
            diamond)
                printf 'root-a\tparent\talice\tdave\tentity\nroot-a\tparent\tdave\tcarol\tentity\n' >>"$fixtures/relations.tsv" ;;
        esac
        sha256sum "$fixtures/relations.tsv" >"$work/input-$variant.before"
        for backend in posix sqlite; do
            out=$work/$variant-$backend
            evaluate "$backend" "$fixtures" "$out"
            case $variant in
                base|replay|permutation)
                    equal "$variant-$backend-exact" "$legacy/expected/e190-algebra.tsv" "$out/e190-algebra.tsv" ;;
                overlap)
                    awk -F '\t' '$1=="A05"&&$2=="explicit-merged"' "$out/e190-algebra.tsv" >"$out/union.tsv"
                    equal "$variant-$backend-set" "$component/expected/merged-union.tsv" "$out/union.tsv" ;;
                diamond)
                    awk -F '\t' '$1=="A01"&&$2=="per-root"&&$3=="root-a"' "$out/e190-algebra.tsv" >"$out/composition.tsv"
                    equal "$variant-$backend-set" "$component/expected/diamond-composition.tsv" "$out/composition.tsv" ;;
            esac
            duplicates=$(sed '1d' "$out/e190-algebra.tsv" | sort | uniq -d)
            if [ -z "$duplicates" ]; then pass "$variant-$backend-no-duplicates"; else fail "$variant-$backend-no-duplicates"; fi
        done
        equal "$variant-parity" "$work/$variant-posix/e190-algebra.tsv" "$work/$variant-sqlite/e190-algebra.tsv"
        sha256sum "$fixtures/relations.tsv" >"$work/input-$variant.after"
        equal "$variant-source-retained" "$work/input-$variant.before" "$work/input-$variant.after"
    done
fi

if [ "$group" = sequence ]; then
    for variant in base order provenance permutation; do
        fixtures=$work/fixtures-$variant
        make_fixtures "$fixtures"
        case $variant in
            order)
                awk -F '\t' 'BEGIN{OFS="\t"}$1=="sequence-linear"{$4=4-$4}{print}' "$legacy/fixtures/sequence-elements.tsv" >"$fixtures/sequence-elements.tsv" ;;
            provenance)
                awk -F '\t' 'BEGIN{OFS="\t"}$2=="occurrence-1"{$5="provenance-b"}$2=="occurrence-2"{$5="provenance-a"}{print}' "$legacy/fixtures/sequence-elements.tsv" >"$fixtures/sequence-elements.tsv" ;;
            permutation)
                awk 'NR==1{print;next}{row[NR]=$0}END{for(i=NR;i>1;i--)print row[i]}' "$legacy/fixtures/sequence-elements.tsv" >"$fixtures/sequence-elements.tsv" ;;
        esac
        # Independently transform the hand-written expected relation, not evaluator output.
        awk -F '\t' -v v="$variant" 'BEGIN{OFS="\t"}
          NR==1{print;next}
          v=="order"&&$1=="sequence-linear"{$4=4-$4}
          v=="provenance"&&$3=="occurrence-1"{$6="provenance-b"}
          v=="provenance"&&$3=="occurrence-2"{$6="provenance-a"}
          {print}' "$component/expected/sequence-relations.tsv" >"$work/expected-$variant.tsv"
        for backend in posix sqlite; do
            out=$work/$variant-$backend
            evaluate "$backend" "$fixtures" "$out"
            equal "$variant-$backend-counts" "$legacy/expected/e190-sequence.tsv" "$out/e190-sequence.tsv"
            equal "$variant-$backend-relations" "$work/expected-$variant.tsv" "$out/e190-sequence-relations.tsv"
        done
        equal "$variant-parity" "$work/$variant-posix/e190-sequence-relations.tsv" "$work/$variant-sqlite/e190-sequence-relations.tsv"
    done
fi
awk '1' "$work/checks.tsv"
printf 'E194_E197_ORACLE group=%s failures=%s\n' "$group" "$failures"
[ "$failures" -eq 0 ]
