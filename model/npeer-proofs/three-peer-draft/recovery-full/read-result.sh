#!/bin/bash
# Independent readback of a completed read-only evidence directory.
set -euo pipefail
export LC_ALL=C
[[ $# = 1 && -d $1 ]]
run=$(realpath -- "$1")
[[ $(stat -c %a "$run") = 700 ]]
(cd "$run/input" && sha256sum --strict -c "$run/inputs.sha256")
for stage in pilot resume; do
    [[ -d $run/$stage ]] || continue
    (
        cd "$run/$stage"
        [[ $(stat -c %a stdout) = 600 && $(stat -c %a stderr) = 600 ]]
        sha256sum --strict -c capture.sha256
    )
done
if [[ -d $run/checkpoint ]]; then
    (cd "$run/checkpoint" && sha256sum --strict -c "$run/checkpoint.sha256")
    [[ $(<"$run/pilot/interruption") = checkpoint &&
       $(<"$run/pilot/exit") = 137 ]]
    grep -m1 '^Checkpointing completed at (' "$run/pilot/stdout"
    grep -m1 '^Recovery completed\.' "$run/resume/stdout"
fi
stage=$(<"$run/final-stage")
[[ $stage = pilot || $stage = resume ]]
printf 'stage=%s\nTLC exit=%s\nharness exit=%s\noutcome=%s\n' \
    "$stage" "$(<"$run/$stage/exit")" "$(<"$run/harness.exit")" "$(<"$run/outcome")"
if [[ $(<"$run/outcome") = normal-complete ]]; then
    [[ $(<"$run/$stage/exit") = 0 && $(<"$run/harness.exit") = 0 ]]
    grep -Fx 'Model checking completed. No error has been found.' "$run/$stage/stdout"
    grep -E '^[0-9,]+ states generated, [0-9,]+ distinct states found, 0 states left on queue\.$' "$run/$stage/stdout"
    grep -E '^The depth of the complete state graph search is [0-9]+\.$' "$run/$stage/stdout"
    awk '$1=="oom" || $1=="oom_kill" || $1=="oom_group_kill" {n++; bad+=($2!=0)} END {exit !(n==3 && !bad)}' "$run/final.memory.events"
    [[ $(<"$run/final.memory.swap.current") = 0 ]]
fi
