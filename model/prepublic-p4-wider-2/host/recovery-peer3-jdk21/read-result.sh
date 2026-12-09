#!/bin/bash
set -euo pipefail
export LC_ALL=C
[[ $# = 1 && -d $1 ]]
run=$(realpath -- "$1")
[[ $(stat -c %a "$run") = 700 ]]
cap=$run/capture
printf 'disposition=%s\nharness-exit=%s\n' "$(<"$run/disposition")" "$(<"$run/harness-exit")"
[[ -f $cap/capture.sha256 ]]
(cd "$run/model" && sha256sum --strict -c "$run/model.sha256")
[[ $(stat -c %a "$cap/stdout") = 600 && $(stat -c %a "$cap/stderr") = 600 ]]
(cd "$cap" && sha256sum --strict -c capture.sha256)
printf 'TLC-exit=%s\n' "$(<"$cap/exit")"
grep -m1 '^Recovery completed\.' "$cap/stdout" || :
grep '^Progress(' "$cap/stdout" | tail -1 || :
if [[ $(<"$run/disposition") = normal-complete ]]; then
    [[ $(<"$cap/exit") = 0 && $(<"$run/harness-exit") = 0 ]]
    grep -Fx 'Model checking completed. No error has been found.' "$cap/stdout"
    grep -E '^[0-9,]+ states generated, [0-9,]+ distinct states found, 0 states left on queue\.$' "$cap/stdout"
    grep -E '^The depth of the complete state graph search is [0-9]+\.$' "$cap/stdout"
    if grep -Eqi '^Error:|SIGSEGV|fatal error' "$cap/stdout" "$cap/stderr"; then exit 1; fi
    awk '$1=="oom" || $1=="oom_kill" || $1=="oom_group_kill" {n++; bad+=($2!=0)} END {exit !(n==3 && !bad)}' "$run/final.memory.events"
fi
