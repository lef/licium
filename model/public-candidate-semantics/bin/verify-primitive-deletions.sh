#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: prove every E158 positive witness and observe the exact loss after deleting its actual evaluator operation
# Globals: none
# Arguments: none
# Outputs: frozen deletion-observation relation and E158_PRIMITIVE_DELETIONS_VALID
# Returns: zero only when seven retained primitives lose their declared observation and the diagnostic envelope does not
# State Effects: creates and removes a fresh temporary directory
# Idempotency: repeated runs inspect the same fixture-derived normal and counterfactual reports
set -eu

[ "$#" -eq 0 ] || { printf 'E158_PRIMITIVE_DELETION_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e158-delete.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
tab=$(printf '\t')

sh "$bin_dir/evaluate-posix.sh" "$work/normal" >/dev/null

observe_positive() {
    case $1 in
        composition)
            grep -Fxq "agent-valid${tab}accepted${tab}-${tab}d-agent${tab}agent-soc-1${tab}lef${tab}prov-agent" "$work/normal/e160-delegation-results.tsv"
            printf '%s\n' 'agent-valid/accepted/d-agent'
            ;;
        emit_diagnostic)
            grep -Fxq "ctx-missing${tab}CONTEXT_NOT_AVAILABLE${tab}ctx-absent${tab}request:ctx-missing${tab}0${tab}1" "$work/normal/e158-diagnostic-envelope.tsv"
            printf '%s\n' 'ctx-missing/envelope-equal-1'
            ;;
        positive_fixed_point)
            grep -Fxq "two-hop-valid${tab}accepted${tab}-${tab}d-chain-two-hop${tab}tool-run-1${tab}lef${tab}prov-tool" "$work/normal/e160-delegation-results.tsv"
            printf '%s\n' 'two-hop-valid/accepted/d-chain-two-hop'
            ;;
        projection)
            grep -Fxq "ctx-employee-valid${tab}accepted${tab}-${tab}2${tab}0" "$work/normal/e159-context-controls.tsv"
            [ "$(awk -F '\t' '$1=="ctx-employee" {n++} END{print n+0}' "$work/normal/e159-identities.tsv")" -eq 2 ]
            printf '%s\n' 'ctx-employee/result-relations-2'
            ;;
        selection)
            grep -Fxq "ctx-father-valid${tab}accepted${tab}-${tab}1${tab}0" "$work/normal/e159-context-controls.tsv"
            ! grep -Fq "PRIVATE-FAMILY-E158" "$work/normal/e159-identities.tsv"
            printf '%s\n' 'ctx-father/non-selected-family-note-0'
            ;;
        set_union)
            grep -Fxq "before-merge${tab}2${tab}root-left,root-right${tab}0${tab}0" "$work/normal/e162-headsets.tsv"
            printf '%s\n' 'before-merge/heads-root-left+root-right'
            ;;
        stratified_difference)
            grep -Fxq "agent-retracted${tab}rejected${tab}DELEGATION_RETRACTED${tab}d-retracted${tab}-${tab}-${tab}-" "$work/normal/e160-delegation-results.tsv"
            printf '%s\n' 'agent-retracted/rejected/DELEGATION_RETRACTED'
            ;;
        typed_predicate)
            grep -Fxq "agent-expired${tab}rejected${tab}DELEGATION_NOT_VALID_AT_INSTANT${tab}d-expired${tab}-${tab}-${tab}-" "$work/normal/e160-delegation-results.tsv"
            printf '%s\n' 'agent-expired/rejected/DELEGATION_NOT_VALID_AT_INSTANT'
            ;;
        *) return 2 ;;
    esac
}

observe_deleted() {
    _operation=$1
    _actual=$2
    case $_operation in
        composition)
            grep -Fxq "agent-valid${tab}rejected${tab}DELEGATION_COMPOSITION_MISSING${tab}d-agent${tab}-${tab}-${tab}-" "$_actual/e160-delegation-results.tsv"
            printf '%s\n' 'agent-valid/rejected/DELEGATION_COMPOSITION_MISSING'
            ;;
        emit_diagnostic)
            cmp "$work/normal/e158-diagnostic-envelope.tsv" "$_actual/e158-diagnostic-envelope.tsv"
            grep -Fxq "ctx-missing${tab}CONTEXT_NOT_AVAILABLE${tab}ctx-absent${tab}request:ctx-missing${tab}0${tab}1" "$_actual/e158-diagnostic-envelope.tsv"
            printf '%s\n' 'ctx-missing/envelope-equal-1'
            ;;
        positive_fixed_point)
            grep -Fxq "two-hop-valid${tab}rejected${tab}DELEGATION_PARENT_INVALID${tab}d-chain-two-hop${tab}-${tab}-${tab}-" "$_actual/e160-delegation-results.tsv"
            printf '%s\n' 'two-hop-valid/rejected/DELEGATION_PARENT_INVALID'
            ;;
        projection)
            grep -Fxq "ctx-employee-valid${tab}accepted${tab}-${tab}0${tab}0" "$_actual/e159-context-controls.tsv"
            [ "$(awk -F '\t' '$1=="ctx-employee" {n++} END{print n+0}' "$_actual/e159-identities.tsv")" -eq 0 ]
            printf '%s\n' 'ctx-employee/result-relations-0'
            ;;
        selection)
            grep -Fxq "ctx-father${tab}lef${tab}family-note${tab}PRIVATE-FAMILY-E158${tab}prov-family-private" "$_actual/e159-identities.tsv"
            grep -Fxq "ctx-father-valid${tab}accepted${tab}-${tab}2${tab}0" "$_actual/e159-context-controls.tsv"
            printf '%s\n' 'ctx-father/non-selected-family-note-1'
            ;;
        set_union)
            grep -Fxq "before-merge${tab}1${tab}root-left${tab}0${tab}0" "$_actual/e162-headsets.tsv"
            printf '%s\n' 'before-merge/head-root-left'
            ;;
        stratified_difference)
            grep -Fxq "agent-retracted${tab}accepted${tab}-${tab}d-retracted${tab}agent-retracted${tab}lef${tab}prov-retracted" "$_actual/e160-delegation-results.tsv"
            printf '%s\n' 'agent-retracted/accepted/d-retracted'
            ;;
        typed_predicate)
            grep -Fxq "agent-expired${tab}accepted${tab}-${tab}d-expired${tab}agent-old${tab}lef${tab}prov-expired" "$_actual/e160-delegation-results.tsv"
            printf '%s\n' 'agent-expired/accepted/d-expired'
            ;;
        *) return 2 ;;
    esac
}

rows=$work/rows.tsv
: >"$rows"
primitive_count=0
envelope_count=0
while IFS="$tab" read -r operation role positive_case deletion_mutation declared_loss; do
    [ "$operation" != operation_id ] || continue
    positive_observation=$(observe_positive "$operation")
    actual=$work/delete-$operation
    LICIUM_DELETE_PRIMITIVE=$operation sh "$bin_dir/evaluate-posix.sh" "$actual" >/dev/null
    mutated_observation=$(observe_deleted "$operation" "$actual")
    case $role in
        primitive)
            primitive_count=$((primitive_count + 1))
            output_role=primitive
            loss_detected=1
            decision=retain
            [ "$declared_loss" != no-semantic-observation-lost ]
            [ "$positive_observation" != "$mutated_observation" ]
            ;;
        envelope-candidate)
            envelope_count=$((envelope_count + 1))
            output_role=result-envelope
            loss_detected=0
            decision=do-not-retain-as-primitive
            [ "$declared_loss" = no-semantic-observation-lost ]
            [ "$positive_observation" = "$mutated_observation" ]
            ;;
        *) printf 'E158_CANDIDATE_ROLE_INVALID: %s\n' "$role" >&2; exit 2 ;;
    esac
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$operation" "$output_role" "$positive_case" "$positive_observation" \
        "$deletion_mutation" "$declared_loss" "$mutated_observation" "$loss_detected" "$decision" >>"$rows"
done <"$project_dir/fixtures/e158-operations.tsv"

[ "$primitive_count" -eq 7 ]
[ "$envelope_count" -eq 1 ]
actual_report=$work/e158-primitive-deletions.tsv
{
    printf 'operation_id\tcandidate_role\tpositive_case\tpositive_observation\tdeletion_mutation\tdeclared_loss\tmutated_observation\tloss_detected\tdecision\n'
    LC_ALL=C sort "$rows"
} >"$actual_report"
sh "$bin_dir/assert.sh" "$project_dir/expected/e158-primitive-deletions.tsv" "$actual_report"
printf 'E158_PRIMITIVE_DELETIONS_VALID primitives=7 envelope_candidates=1\n'
