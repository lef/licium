#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: cgroup- and resource-guarded checkpoint launcher
# SPEC: specs/contract.md
# Description:cgroup- and resource-guarded checkpoint launcher
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 2 ] || { printf 'E186_GATED_USAGE\n' >&2; exit 64; }
state=$1
work=$2
[ ! -e "$work" ] || { printf 'E186_GATED_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
tab=$(printf '\t')
corpus_size=$(awk -F '\t' 'NR>1{n++}END{print n+0}' "$component/fixtures/causal-witnesses.tsv")
first_index=${LICIUM_LONG_FIRST_INDEX:-1}
last_index=${LICIUM_LONG_LAST_INDEX:-$corpus_size}
checkpoint_mutation=${LICIUM_CHECKPOINT_MUTATION:-none}
expected_segments=$((last_index - first_index + 1))
IFS="$tab" read -r _policy guard_path guard_blob interval breaches timeout_seconds min_mem max_tasks max_tmp max_swap max_mem_psi max_io_psi max_load cpu_quota cpu_weight io_weight nice_value io_class memory_high max_executors io_fallback <<EOF
$(awk -F '\t' 'NR==2{print}' "$component/fixtures/resource-policy.tsv")
EOF
[ "$max_executors" -eq 1 ] && [ "$io_fallback" = controller-unavailable-requires-idle ]
[ "$(git -C "$repo" rev-parse "HEAD:$guard_path")" = "$guard_blob" ]
guard=$repo/$guard_path
mkdir -p "$work"
output=$work/output.stage.$$
set +e
systemd-run --user --scope --quiet \
    -p "CPUQuota=$cpu_quota%" -p "CPUWeight=$cpu_weight" -p "IOWeight=$io_weight" -p "MemoryHigh=$memory_high" \
    env E140_GUARD_INTERVAL_SECONDS="$interval" E140_GUARD_BREACH_SAMPLES="$breaches" E140_GUARD_TIMEOUT_SECONDS="$timeout_seconds" \
        E140_GUARD_MIN_MEM_AVAILABLE_PCT="$min_mem" E140_GUARD_MAX_TASKS="$max_tasks" E140_GUARD_MAX_TMP_KB="$max_tmp" \
        E140_GUARD_MAX_SWAP_PAGES_DELTA="$max_swap" E140_GUARD_MAX_MEMORY_FULL_AVG10_X100="$max_mem_psi" \
        E140_GUARD_MAX_IO_FULL_AVG10_X100="$max_io_psi" E140_GUARD_MAX_LOAD_X100="$max_load" \
        sh "$guard" "$work/guard" env LICIUM_LONG_FIRST_INDEX="$first_index" LICIUM_LONG_LAST_INDEX="$last_index" LICIUM_CHECKPOINT_MUTATION="$checkpoint_mutation" nice -n "$nice_value" ionice -c3 timeout "$timeout_seconds" sh "$bin/verify-long.sh" "$state" >"$output" 2>&1
status=$?
set -e
awk '1' "$output"
[ "$status" -eq 0 ] || exit "$status"
grep -q 'E140_RESOURCE_GUARD_VALID.*remaining=0' "$output"
grep -q "E186_E193_LONG_VALID segments=$expected_segments" "$output"
awk -F '\t' '
 $1=="cpu_weight"&&$2==1{cw=1}
 $1=="memory_high"&&$2==2147483648{mh=1}
 $1=="observed_nice"&&$2==19{ni=1}
 $1=="observed_io"&&$2=="idle"{io=1}
 $1=="io_controller"&&($2=="available"||$2=="io-controller-unavailable"){ioc=1}
 END{exit !(cw&&mh&&ni&&io&&ioc)}' "$state/run-receipt.tsv"
printf 'E186_E193_GUARDED_VALID timeout_seconds=%s nice=%s io=%s remaining=0\n' "$timeout_seconds" "$nice_value" "$io_class"
