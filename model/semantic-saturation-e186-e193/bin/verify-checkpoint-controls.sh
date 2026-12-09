#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: actual checkpoint recovery, binding, and resource-receipt controls
# SPEC: specs/contract.md
# Description:actual checkpoint recovery, binding, and resource-receipt controls
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 1 ] || { printf 'E192_CHECKPOINT_CONTROL_USAGE\n' >&2; exit 64; }
work=$1
[ ! -e "$work" ] || { printf 'E192_CHECKPOINT_CONTROL_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
mkdir -p "$work"
report=$work/e192-checkpoint-controls.tsv
printf 'case_id\texecuted\tskipped\texecutor_invocations\tbinding_enforced\tresource_observation_exact\tstatus\n' >"$report"

receipt_value() { awk -F '\t' -v key="$2" '$1==key{print $2;found=1}END{exit !found}' "$1"; }
resource_exact() {
    _state=$1
    awk -F '\t' 'NR==FNR{if(FNR>1)a[$1]=$2;next}FNR>1&&$1!~/^(binding|executed|skipped|executor_invocations)$/{if(!($1 in a)||a[$1]!=$2)bad=1}END{exit bad}' \
        "$_state/effective-resource-observation.tsv" "$_state/run-receipt.tsv"
}
append_case() {
    _id=$1 _state=$2 _binding=$3 _resource=$4 _status=$5
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$_id" \
        "$(receipt_value "$_state/run-receipt.tsv" executed)" \
        "$(receipt_value "$_state/run-receipt.tsv" skipped)" \
        "$(receipt_value "$_state/run-receipt.tsv" executor_invocations)" \
        "$_binding" "$_resource" "$_status" >>"$report"
}
run_gated() {
    _state=$1 _gate=$2 _mutation=${3:-none}
    LICIUM_LONG_FIRST_INDEX=1 LICIUM_LONG_LAST_INDEX=1 LICIUM_CHECKPOINT_MUTATION=$_mutation sh "$bin/run-gated.sh" "$_state" "$_gate" >/dev/null
}
stale_binding() {
    _ledger=$1
    awk -F '\t' -v OFS='\t' '{$2="stale-binding";print}' "$_ledger" >"$_ledger.stage"
    mv "$_ledger.stage" "$_ledger"
}

state=$work/state
run_gated "$state" "$work/gate-01"
resource_exact "$state"; append_case CPT01 "$state" 1 1 FIRST_EXECUTION
run_gated "$state" "$work/gate-02"
resource_exact "$state"; append_case CPT02 "$state" 1 1 VALID_COMPLETE_SKIPPED
printf '1\ttruncated\n' >"$state/segments/01.tsv"
run_gated "$state" "$work/gate-03"
resource_exact "$state"; append_case CPT03 "$state" 1 1 TRUNCATED_REEXECUTED
printf 'corrupt\n' >>"$state/segments/01.artifacts/field-details.tsv"
run_gated "$state" "$work/gate-04"
resource_exact "$state"; append_case CPT04 "$state" 1 1 ARTIFACT_DIGEST_REEXECUTED
stale_binding "$state/segments/01.tsv"
run_gated "$state" "$work/gate-05"
resource_exact "$state"; append_case CPT05 "$state" 1 1 STALE_BINDING_REEXECUTED

cp -R "$state" "$work/state-ST28"
printf '1\ttruncated\n' >"$work/state-ST28/segments/01.tsv"
run_gated "$work/state-ST28" "$work/gate-06" ST28
resource_exact "$work/state-ST28"; append_case CPT06 "$work/state-ST28" 1 1 INVALID_LEDGER_SKIPPED_DETECTED

cp -R "$state" "$work/state-ST37"
run_gated "$work/state-ST37" "$work/gate-07" ST37
resource_exact "$work/state-ST37"; append_case CPT07 "$work/state-ST37" 1 1 COMPLETE_REEXECUTED_DETECTED

cp -R "$state" "$work/state-ST44"
stale_binding "$work/state-ST44/segments/01.tsv"
run_gated "$work/state-ST44" "$work/gate-08" ST44
resource_exact "$work/state-ST44"; append_case CPT08 "$work/state-ST44" 0 1 STALE_BINDING_SKIPPED_DETECTED

cp -R "$state" "$work/state-ST45"
systemd-run --user --scope --quiet -p CPUQuota=50% -p CPUWeight=50 -p MemoryHigh=1073741824 \
    env LICIUM_LONG_FIRST_INDEX=1 LICIUM_LONG_LAST_INDEX=1 LICIUM_CHECKPOINT_MUTATION=ST45 \
    nice -n 19 ionice -c3 sh "$bin/verify-long.sh" "$work/state-ST45" >"$work/ST45.output" 2>&1
if resource_exact "$work/state-ST45"; then printf 'E192_RESOURCE_FORGERY_NOT_OBSERVED\n' >&2; exit 1; fi
append_case CPT09 "$work/state-ST45" 1 0 REQUESTED_AS_EFFECTIVE_DETECTED

sh "$bin/assert.sh" "$component/expected/e192-checkpoint-controls.tsv" "$report"
printf 'E192_CHECKPOINT_CONTROLS_VALID cases=9 invalid_reexecutions=3 valid_resume_invocations=0 mutants=4\n'
