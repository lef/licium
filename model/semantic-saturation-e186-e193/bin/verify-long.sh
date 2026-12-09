#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: checkpointed field-causality corpus verifier
# SPEC: specs/contract.md
# Description:checkpointed field-causality corpus verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 1 ] || { printf 'E186_LONG_USAGE\n' >&2; exit 64; }
state=$1
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
checkpoint_mutation=${LICIUM_CHECKPOINT_MUTATION:-none}
case $checkpoint_mutation in none|ST28|ST37|ST44|ST45) ;; *) printf 'E186_CHECKPOINT_MUTATION_UNSUPPORTED %s\n' "$checkpoint_mutation" >&2; exit 64 ;; esac
mkdir -p "$state/segments"
lock=$state/executor.lock
mkdir "$lock" 2>/dev/null || { printf 'E186_LONG_CONCURRENT_EXECUTOR\n' >&2; exit 74; }
trap 'find "$lock" -depth -delete 2>/dev/null || true' EXIT HUP INT TERM
printf '%s\n' "$$" >"$lock/pid"

binding_stage=$state/binding.stage.$$
(cd "$component" && find fixtures expected specs bin -type f -print | LC_ALL=C sort |
while IFS= read -r file; do sha256sum "$file"; done | sha256sum | awk '{print $1}') >"$binding_stage"
binding=$(sed -n '1p' "$binding_stage")
mv "$binding_stage" "$state/binding"

corpus_size=$(awk -F '\t' 'NR>1{n++}END{print n+0}' "$component/fixtures/causal-witnesses.tsv")
first_index=${LICIUM_LONG_FIRST_INDEX:-1}
last_index=${LICIUM_LONG_LAST_INDEX:-$corpus_size}
case $first_index:$last_index in *[!0-9:]*|:*) printf 'E186_LONG_RANGE_INVALID\n' >&2; exit 64 ;; esac
[ "$first_index" -ge 1 ] && [ "$last_index" -le "$corpus_size" ] && [ "$first_index" -le "$last_index" ] || { printf 'E186_LONG_RANGE_INVALID\n' >&2; exit 64; }

valid_segment() {
    _index=$1 _ledger=$2 _artifacts=$3
    [ -f "$_ledger" ] && [ -d "$_artifacts" ] || return 1
    _row=$(sed -n '1p' "$_ledger")
    IFS="$(printf '\t')" read -r _stored_index _stored_binding _detail_digest _output_digest <<EOF
$_row
EOF
    [ "$_stored_index" = "$_index" ] || return 1
    [ "$_stored_binding" = "$binding" ] || [ "$checkpoint_mutation" = ST44 ] || return 1
    [ "$(awk -F '\t' 'NR==1&&NF==4&&$3~/^[0-9a-f]{64}$/&&$4~/^[0-9a-f]{64}$/{print 1}' "$_ledger")" = 1 ] || return 1
    [ -f "$_artifacts/field-details.tsv" ] && [ -f "$_artifacts/e186-field-sensitivity.tsv" ] || return 1
    [ "$(sha256sum "$_artifacts/field-details.tsv" | awk '{print $1}')" = "$_detail_digest" ] || return 1
    [ "$(sha256sum "$_artifacts/e186-field-sensitivity.tsv" | awk '{print $1}')" = "$_output_digest" ] || return 1
}

decision_segment_valid() {
    _index=$1 _ledger=$2 _artifacts=$3
    if [ "$checkpoint_mutation" = ST28 ] && [ -f "$_ledger" ] && [ -d "$_artifacts" ]; then return 0; fi
    valid_segment "$_index" "$_ledger" "$_artifacts" || return 1
    [ "$checkpoint_mutation" != ST37 ]
}

quarantine_segment() {
    _ledger=$1 _artifacts=$2 _suffix=$3
    [ ! -e "$_ledger" ] || mv "$_ledger" "$_ledger.invalid.$_suffix"
    [ ! -e "$_artifacts" ] || mv "$_artifacts" "$_artifacts.invalid.$_suffix"
}

executed=0; skipped=0; invocations=0; index=$first_index
while [ "$index" -le "$last_index" ]; do
    ledger=$state/segments/$(printf '%02d' "$index").tsv
    artifacts=$state/segments/$(printf '%02d' "$index").artifacts
    if decision_segment_valid "$index" "$ledger" "$artifacts"; then
        skipped=$((skipped + 1))
    else
        quarantine_segment "$ledger" "$artifacts" "$$"
        segment=$state/segment-$index.tmp.$$
        sh "$bin/verify-field-sensitivity.sh" "$segment" "$index" >"$segment.output"
        grep -Fxq "E186_FIELD_CASE_VALID index=$index backends=2" "$segment.output"
        detail_digest=$(sha256sum "$segment/field-details.tsv" | awk '{print $1}')
        output_digest=$(sha256sum "$segment/e186-field-sensitivity.tsv" | awk '{print $1}')
        artifacts_stage=$artifacts.stage.$$
        mkdir "$artifacts_stage"
        cp "$segment/field-details.tsv" "$artifacts_stage/field-details.tsv"
        cp "$segment/e186-field-sensitivity.tsv" "$artifacts_stage/e186-field-sensitivity.tsv"
        mv "$artifacts_stage" "$artifacts"
        printf '%s\t%s\t%s\t%s\n' "$index" "$binding" "$detail_digest" "$output_digest" >"$ledger.stage.$$"
        mv "$ledger.stage.$$" "$ledger"
        find "$segment" -depth -delete
        rm -f "$segment.output"
        executed=$((executed + 1)); invocations=$((invocations + 1))
    fi
    index=$((index + 1))
done

expected_segments=$((last_index - first_index + 1))
index=$first_index; validated=0
while [ "$index" -le "$last_index" ]; do
    ledger=$state/segments/$(printf '%02d' "$index").tsv
    artifacts=$state/segments/$(printf '%02d' "$index").artifacts
    if [ "$checkpoint_mutation" = ST28 ]; then
        [ -f "$ledger" ] && [ -d "$artifacts" ] || { printf 'E186_LONG_SEGMENT_INVALID %s\n' "$index" >&2; exit 1; }
    else
        valid_segment "$index" "$ledger" "$artifacts" || { printf 'E186_LONG_SEGMENT_INVALID %s\n' "$index" >&2; exit 1; }
    fi
    validated=$((validated + 1)); index=$((index + 1))
done
[ "$validated" -eq "$expected_segments" ]

cgroup_path=$(awk -F ':' '$1==0{print $3}' /proc/self/cgroup)
cg=/sys/fs/cgroup$cgroup_path
cpu_max=$(sed -n '1p' "$cg/cpu.max")
IFS=' ' read -r cpu_quota cpu_period <<EOF
$cpu_max
EOF
cpu_weight=$(sed -n '1p' "$cg/cpu.weight")
memory_high=$(sed -n '1p' "$cg/memory.high")
if [ -f "$cg/io.weight" ]; then io_controller=available; io_weight=$(awk '{print $NF}' "$cg/io.weight")
else io_controller=io-controller-unavailable; io_weight=unavailable
fi
nice_value=$(ps -o ni= -p $$ | tr -d ' ')
io_class=unavailable
case $(ionice -p $$ 2>/dev/null || true) in *idle*) io_class=idle ;; esac
printf 'field\tvalue\ncpu_quota\t%s\ncpu_period\t%s\ncpu_weight\t%s\nio_controller\t%s\nio_weight\t%s\nobserved_nice\t%s\nobserved_io\t%s\nmemory_high\t%s\n' \
    "$cpu_quota" "$cpu_period" "$cpu_weight" "$io_controller" "$io_weight" "$nice_value" "$io_class" "$memory_high" >"$state/effective-resource-observation.tsv"

if [ "$checkpoint_mutation" = ST45 ]; then
    cpu_quota=100000; cpu_period=100000; cpu_weight=1; memory_high=2147483648; nice_value=19; io_class=idle
else
    [ "$cpu_quota" != max ] && [ "$cpu_quota" -eq "$cpu_period" ]
    [ "$cpu_weight" -eq 1 ]
    [ "$memory_high" = 2147483648 ]
    [ "$nice_value" -eq 19 ]
    [ "$io_class" = idle ]
    [ "$io_controller" != available ] || [ "$io_weight" -eq 1 ]
fi
printf 'field\tvalue\nbinding\t%s\nexecuted\t%s\nskipped\t%s\nexecutor_invocations\t%s\ncpu_quota\t%s\ncpu_period\t%s\ncpu_weight\t%s\nio_controller\t%s\nio_weight\t%s\nobserved_nice\t%s\nobserved_io\t%s\nmemory_high\t%s\n' \
    "$binding" "$executed" "$skipped" "$invocations" "$cpu_quota" "$cpu_period" "$cpu_weight" "$io_controller" "$io_weight" "$nice_value" "$io_class" "$memory_high" >"$state/run-receipt.stage.$$"
mv "$state/run-receipt.stage.$$" "$state/run-receipt.tsv"
find "$lock" -depth -delete
trap - EXIT HUP INT TERM
printf 'E186_E193_LONG_VALID segments=%s executed=%s skipped=%s executor_invocations=%s binding=%s\n' "$expected_segments" "$executed" "$skipped" "$invocations" "$binding"
