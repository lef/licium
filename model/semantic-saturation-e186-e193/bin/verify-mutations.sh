#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: actual decision-site mutation verifier
# SPEC: specs/contract.md
# Description:actual decision-site mutation verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
# size-exception: exact per-mutant artifact detectors remain visible beside their decision identifiers.
set -eu
[ "$#" -eq 1 ] || { printf 'E193_MUTATION_USAGE\n' >&2; exit 64; }
work=$1
[ ! -e "$work" ] || { printf 'E193_MUTATION_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
mkdir -p "$work"
sh "$bin/evaluate-posix.sh" "$work/normal-posix" >/dev/null
sh "$bin/evaluate-sqlite.sh" "$work/normal-sqlite" >/dev/null
sh "$bin/verify-mixed-peers.sh" "$work/normal-mixed" >/dev/null
sh "$bin/verify-checkpoint-controls.sh" "$work/checkpoint-controls" >/dev/null
printf 'mutation_id\tnormal_precondition\tmutant_killed\tillegal_observation\n' >"$work/e193-mutation-markers.tsv"
reports='e186-causal-coverage.tsv e187-observation.tsv e188-headsets.tsv e188-publication-trace.tsv e189-cache.tsv e189-capability.tsv e190-algebra.tsv e190-post-merge.tsv e190-sequence.tsv e191-layering.tsv e191-peer-state.tsv e191-delivery-trace.tsv e192-restart.tsv e192-attempt-idempotency.tsv e192-archive-replay.tsv'

row() { awk -F '\t' -v id="$2" 'NR>1&&$1==id{print;found=1}END{exit !found}' "$1"; }
field_is() { printf '%s\n' "$1" | awk -F '\t' -v n="$2" -v v="$3" '$n==v{ok=1}END{exit !ok}'; }
has_row() { awk -F '\t' -v a="$2" -v b="$3" -v c="$4" 'NR>1&&$1==a&&$6==b&&$7==c&&$8=="AVAILABLE"{ok=1}END{exit !ok}' "$1"; }
no_row() { ! has_row "$@"; }
illegal_for() {
    case $1 in
      ST01) printf field-sensitivity-missing;; ST02) printf case-id-answer-lookup;; ST03) printf audit-relation-leak;; ST04) printf recursive-observation;;
      ST05) printf opaque-root-collapse;; ST06) printf resolution-lww;; ST07) printf unrelated-head-removed;; ST08) printf ambient-old-result;; ST09) printf axis-omission;; ST10) printf result-union;;
      ST11) printf occurrence-collapse;; ST12) printf foreign-result-copy;; ST13) printf foreign-head-import;; ST14) printf partial-state;; ST15) printf current-fallback;; ST16) printf private-path-leak;;
      ST17) printf independent-collision-resolved;; ST18) printf third-or-fourth-candidate-dropped;; ST19) printf unpinned-negative-record-reused;; ST20) printf composition-input-ignored;;
      ST21) printf transitive-step-dropped;; ST22) printf binary-shape-retained;; ST23) printf unselected-row-retained;; ST24) printf one-root-relation-dropped;; ST25) printf deny-ignored-after-merge;;
      ST26) printf value-type-ignored;; ST27) printf protocol-vocabulary-leaked;; ST28) printf truncated-ledger-marked-complete;; ST29) printf observation-candidate-lww;; ST30) printf evicted-result-used-without-reevaluation;;
      ST31) printf implicit-total-order-invented;; ST32) printf outcome-suppressed-after-persistence-failure;; ST33) printf later-explicit-selection-ignored;; ST34) printf observation-provenance-collapsed;;
      ST35) printf new-conflicting-candidate-dropped;; ST36) printf interrupted-retry-effect-missing;; ST37) printf completed-segment-executor-reinvoked;; ST38) printf rejected-publication-reduces-headset;; ST39) printf partial-parent-resolution-accepted;;
      ST40) printf unbound-evidence-mapped;; ST41) printf required-delivery-omitted;; ST42) printf result-reused-without-local-capability;; ST43) printf source-provenance-near-miss-mapped;;
      ST44) printf stale-binding-ledger-skipped;; ST45) printf requested-resource-reported-as-effective;; ST46) printf missing-or-duplicate-suite-accepted;; *) exit 1;; esac
}

detect() {
    mutation_id=$1 dir=$2
    case $mutation_id in
      ST01) field_is "$(row "$dir/e187-observation.tsv" O04)" 9 OBSERVATION_PERSISTED;;
      ST02) r=$(row "$dir/e187-observation.tsv" O03); field_is "$r" 3 0 && field_is "$r" 6 0 && field_is "$r" 7 0 && field_is "$r" 9 OUTCOME_ONLY;;
      ST03) field_is "$(row "$dir/e187-observation.tsv" O02)" 5 1;;
      ST04) field_is "$(row "$dir/e187-observation.tsv" O04)" 8 1;;
      ST05) r=$(row "$dir/e188-headsets.tsv" H05); field_is "$r" 2 1 && field_is "$r" 3 R1;;
      ST06) r=$(row "$dir/e188-headsets.tsv" H06); field_is "$r" 2 1 && field_is "$r" 3 D1;;
      ST07) r=$(row "$dir/e188-headsets.tsv" H03); field_is "$r" 2 1 && field_is "$r" 3 S;;
      ST08) r=$(row "$dir/e189-cache.tsv" C02); field_is "$r" 2 VERIFIED_CACHE_HIT && field_is "$r" 3 1;;
      ST09) r=$(row "$dir/e189-cache.tsv" C05); field_is "$r" 2 VERIFIED_CACHE_HIT && field_is "$r" 3 1;;
      ST10|ST25) r=$(row "$dir/e190-post-merge.tsv" NEG01); field_is "$r" 3 1 && field_is "$r" 4 RESULT_UNION_EQUAL;;
      ST11) r=$(row "$dir/e190-sequence.tsv" sequence-linear); field_is "$r" 4 2 && field_is "$r" 5 2;;
      ST12) r=$(row "$dir/e191-layering.tsv" D02); field_is "$r" 5 0 && field_is "$r" 6 1;;
      ST13) r=$(row "$dir/e191-layering.tsv" D03); field_is "$r" 2 1 && field_is "$r" 3 1;;
      ST14) field_is "$(row "$dir/e192-restart.tsv" F03F)" 5 1 && field_is "$(row "$dir/e192-restart.tsv" F03S)" 5 1;;
      ST15) r=$(row "$dir/e192-archive-replay.tsv" F08F); field_is "$r" 5 1 && field_is "$r" 6 alice && field_is "$r" 7 mallory && field_is "$r" 8 1 && field_is "$r" 9 CURRENT_FALLBACK_ILLEGAL;;
      ST16) sh "$bin/verify-cold-start.sh" "$work/cold-mutant" ST16 >/dev/null;;
      ST17) r=$(row "$dir/e188-headsets.tsv" H09); field_is "$r" 2 1 && field_is "$r" 3 YR;;
      ST18) field_is "$(row "$dir/e188-headsets.tsv" H01)" 4 2;;
      ST19) r=$(row "$dir/e189-cache.tsv" C14); field_is "$r" 2 VERIFIED_COLLISION_RESULT && field_is "$r" 3 1 && field_is "$r" 4 0;;
      ST20) awk -F '\t' '$1=="A01"&&$8=="AVAILABLE"{n++}END{exit n!=0}' "$dir/e190-algebra.tsv";;
      ST21) no_row "$dir/e190-algebra.tsv" A02 alice carol;;
      ST22) awk -F '\t' '$1=="A03"&&$8=="AVAILABLE"&&$5==2{ok=1}END{exit !ok}' "$dir/e190-algebra.tsv";;
      ST23) has_row "$dir/e190-algebra.tsv" A04 bob carol;;
      ST24) awk -F '\t' '$1=="A05"&&$2=="explicit-merged"&&$3=="merged"&&$6=="bob"&&$7=="reviewer"&&$8=="AVAILABLE"{bad=1}END{exit bad}' "$dir/e190-algebra.tsv";;
      ST26) has_row "$dir/e190-algebra.tsv" A07 bob not-an-integer;;
      ST27) sh "$bin/verify-protocol-integration.sh" "$work/protocol-mutant" ST27 >/dev/null;;
      ST28) r=$(row "$work/checkpoint-controls/e192-checkpoint-controls.tsv" CPT06); field_is "$r" 2 0 && field_is "$r" 3 1 && field_is "$r" 4 0;;
      ST29) r=$(row "$dir/e187-observation.tsv" O05); field_is "$r" 3 1 && field_is "$r" 4 1;;
      ST30) r=$(row "$dir/e189-cache.tsv" C10); field_is "$r" 3 1 && field_is "$r" 4 0;;
      ST31) field_is "$(row "$dir/e190-sequence.tsv" sequence-concurrent)" 8 1;;
      ST32) field_is "$(row "$dir/e187-observation.tsv" O04)" 2 0;;
      ST33) field_is "$(row "$dir/e187-observation.tsv" O03)" 6 0;;
      ST34) : ;;
      ST35) r=$(row "$dir/e188-headsets.tsv" H08); field_is "$r" 2 1 && field_is "$r" 3 F;;
      ST36) r=$(row "$dir/e192-attempt-idempotency.tsv" F13F); field_is "$r" 5 1 && field_is "$r" 6 0 && field_is "$r" 8 0 && field_is "$r" 9 INTERRUPTED_RETRY_EFFECT_MISSING;;
      ST37) r=$(row "$work/checkpoint-controls/e192-checkpoint-controls.tsv" CPT07); field_is "$r" 2 1 && field_is "$r" 4 1;;
      ST38) r=$(row "$dir/e188-headsets.tsv" H10); field_is "$r" 2 1 && field_is "$r" 3 R;;
      ST39) r=$(row "$dir/e188-headsets.tsv" H11); field_is "$r" 2 1 && field_is "$r" 3 FP;;
      ST40|ST41) : ;;
      ST42) r=$(row "$dir/e189-capability.tsv" CAP02); field_is "$r" 2 REUSED_VERIFIED_RESULT && field_is "$r" 3 1 && field_is "$r" 4 0;;
      ST43) : ;;
      ST44) r=$(row "$work/checkpoint-controls/e192-checkpoint-controls.tsv" CPT08); field_is "$r" 2 0 && field_is "$r" 3 1 && field_is "$r" 5 0;;
      ST45) r=$(row "$work/checkpoint-controls/e192-checkpoint-controls.tsv" CPT09); field_is "$r" 6 0;;
      ST46) : ;;
    esac
}

for mutation_id in ST01 ST02 ST03 ST04 ST05 ST06 ST07 ST08 ST09 ST10 ST11 ST12 ST13 ST14 ST15 ST16 ST17 ST18 ST19 ST20 ST21 ST22 ST23 ST24 ST25 ST26 ST27 ST28 ST29 ST30 ST31 ST32 ST33 ST34 ST35 ST36 ST37 ST38 ST39 ST40 ST41 ST42 ST43 ST44 ST45 ST46; do
    case $mutation_id in
      ST16) mutant=$work/external-$mutation_id; mkdir -p "$mutant"; detect "$mutation_id" "$mutant" ;;
      ST27|ST40|ST43)
        mutant=$work/external-$mutation_id
        sh "$bin/verify-protocol-integration.sh" "$mutant" "$mutation_id" >/dev/null
        ;;
      ST34|ST41)
        mutant=$work/external-$mutation_id
        sh "$bin/verify-mixed-peers.sh" "$mutant" "$mutation_id" >/dev/null
        ;;
      ST28|ST37|ST44|ST45)
        mutant=$work/external-$mutation_id
        mkdir -p "$mutant"
        detect "$mutation_id" "$mutant"
        ;;
      ST46)
        mutant=$work/external-$mutation_id
        sh "$bin/verify-living-inventory.sh" "$mutant" ST46 >/dev/null
        ;;
      *)
        mutant=$work/$mutation_id
        LICIUM_MUTATION=$mutation_id sh "$bin/evaluate-posix.sh" "$mutant-posix" >/dev/null
        LICIUM_MUTATION=$mutation_id sh "$bin/evaluate-sqlite.sh" "$mutant-sqlite" >/dev/null
        changed=0
        for report in $reports; do
            sh "$bin/assert.sh" "$mutant-posix/$report" "$mutant-sqlite/$report" >/dev/null
            cmp -s "$work/normal-posix/$report" "$mutant-posix/$report" || changed=1
        done
        [ "$changed" -eq 1 ] || { printf 'E193_MUTANT_NO_ACTUAL_CHANGE %s\n' "$mutation_id" >&2; exit 1; }
        detect "$mutation_id" "$mutant-posix"
        detect "$mutation_id" "$mutant-sqlite"
        ;;
    esac
    printf '%s\t1\t1\t%s\n' "$mutation_id" "$(illegal_for "$mutation_id")" >>"$work/e193-mutation-markers.tsv"
done
sh "$bin/assert.sh" "$component/expected/e193-mutation-markers.tsv" "$work/e193-mutation-markers.tsv"
printf 'E186_E193_MUTATIONS_VALID mutations=46\n'
