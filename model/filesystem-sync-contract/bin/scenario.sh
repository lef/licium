#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/scenario.md
# Description: run E81-E87 in one fresh workspace and emit seven reports
# Globals: none
# Arguments: OUTPUT_DIR normal|reverse
# Outputs: E81_E87_SCENARIO_VALID and normalized report files
# Returns: zero only when every experiment completes
# State Effects: creates the supplied output workspace and isolated peer states
# Idempotency: a fresh output path and schedule yield deterministic reports
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
output="$1"
schedule="$2"
case "$schedule" in normal|reverse) ;; *) printf '%s\n' SYNC_SCENARIO_ORDER_INVALID >&2; exit 1 ;; esac
[ ! -e "$output" ] || { printf '%s\n' SYNC_SCENARIO_OUTPUT_EXISTS >&2; exit 1; }
mkdir -p "$output/reports" "$output/work"

for _scenario_e in 81 82 83 85 86 87; do
    "$project_root/bin/e$_scenario_e.sh" "$output/work/e$_scenario_e" \
        "$output/reports/e$_scenario_e-$(case $_scenario_e in 81) printf cut-delta ;; 82) printf resume ;; 83) printf bidirectional ;; 85) printf root-publication ;; 86) printf conflict-identity ;; 87) printf receipts ;; esac).tsv"
done
"$project_root/bin/e84.sh" "$output/work/e84" \
    "$output/reports/e84-prefix-convergence.tsv" "$schedule"
printf '%s\n' E81_E87_SCENARIO_VALID
