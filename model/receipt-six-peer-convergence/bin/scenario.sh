#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/executor.md
# Description: execute one complete E140 scenario into a fresh report and state root
# Globals: bounded component globals may select declared mutations or round limits
# Arguments: non-existing scenario work directory
# Outputs: E140_E146_SCENARIO_COMPLETE and 21 report relations under the work root
# Returns: zero only when every scenario component succeeds; 73 for a non-fresh root
# State Effects: creates the complete caller-selected scenario root
# Idempotency: fresh roots produce byte-identical portable reports; existing roots fail closed
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
work=${1:?work required}
[ ! -e "$work" ] || { printf '%s\n' E140_E147_OUTPUT_NOT_FRESH >&2; exit 73; }
mkdir -p "$work/reports" "$work/state"
sh "$root/bin/ledger.sh" >"$work/reports/validation-ledger.tsv"
sh "$root/bin/validator-agreement.sh" "$work/state/validators" >"$work/reports/validator-agreement.tsv"
sh "$root/bin/phase-trace.sh" >"$work/reports/phase-trace.tsv"
sh "$root/bin/availability.sh" >"$work/reports/receipt-availability.tsv"
sh "$root/bin/eligibility.sh" >"$work/reports/eligibility.tsv"
sh "$root/bin/eligibility-agreement.sh" "$work/state/eligibility-agreement" >"$work/reports/eligibility-agreement.tsv"
sh "$root/bin/eligibility-posix.sh" audit >"$work/reports/eligibility-audit.tsv"
sh "$root/bin/semantic-groups.sh" >"$work/reports/semantic-groups.tsv"
printf '%s\n' E140_SCENARIO_SCHEDULES_START >&2
sh "$root/bin/schedules.sh" "$work/state/schedules" >"$work/reports/schedules.tsv"
sh "$root/bin/schedule-controls.sh" "$work/state/schedules" "$work/state/schedule-controls" >"$work/reports/schedule-controls.tsv"
printf '%s\n' E140_SCENARIO_SCHEDULES_COMPLETE >&2
printf '%s\n' E140_SCENARIO_COOLDOWN_START >&2
sleep 60
printf '%s\n' E140_SCENARIO_COOLDOWN_COMPLETE >&2
printf '%s\n' E140_SCENARIO_PHYSICAL_START >&2
sh "$root/bin/physical.sh" "$work/state/physical" >"$work/reports/physical.tsv"
printf '%s\n' E140_SCENARIO_PHYSICAL_COMPLETE >&2
sh "$root/bin/receipt-lifecycle.sh" "$work/state/receipt-lifecycle" >"$work/reports/receipt-lifecycle.tsv"
sh "$root/bin/local-boundaries.sh" "$work/state/physical" "$work/state/local-boundaries" >"$work/reports/local-boundaries.tsv"
sh "$root/bin/cache.sh" "$work/state/cache" >"$work/reports/cache.tsv"
sh "$root/bin/collision.sh" "$work/state/collision" >"$work/reports/collision.tsv"
sh "$root/bin/tips.sh" >"$work/reports/tips.tsv"
sh "$root/bin/tips-controls.sh" "$work/reports/eligibility.tsv" "$work/state/tips-controls" >"$work/reports/tips-controls.tsv"
sh "$root/bin/nonquiescent.sh" "$work/state/nonquiescent" >"$work/reports/nonquiescent.tsv"
sh "$root/bin/comparison.sh" "$work/reports/physical.tsv" "$work/reports/receipt-availability.tsv" \
    "$work/reports/validation-ledger.tsv" "$work/reports/receipt-lifecycle.tsv" \
    "$work/reports/eligibility.tsv" >"$work/reports/comparison.tsv"
sh "$root/bin/restart-replay.sh" "$work/reports/eligibility.tsv" "$work/state/physical" \
    "$work/state/restart" >"$work/reports/restart-replay.tsv"
sh "$root/bin/failure-surfaces.sh" "$work/reports/eligibility.tsv" "$work/reports/schedule-controls.tsv" \
    "$work/state/failure-surfaces" >"$work/reports/failure-surfaces.tsv"
printf '%s\n' E140_E146_SCENARIO_COMPLETE
