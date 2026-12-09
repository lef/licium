#!/bin/bash
set -euo pipefail
export LC_ALL=C
[[ $# = 1 && -d $1 ]]
run=$(realpath -- "$1")
[[ $(stat -c %a "$run") = 700 ]]
(cd "$run/model" && sha256sum --strict -c "$run/model.sha256")
[[ $(wc -l < "$run/checkpoint-copy-check") = 190 ]]
[[ $(wc -l < "$run/tool-check") = 110 ]]
cap=$run/capture
[[ $(stat -c %a "$cap/stdout") = 600 && $(stat -c %a "$cap/stderr") = 600 ]]
(cd "$cap" && sha256sum --strict -c capture.sha256)
printf 'disposition=%s\nharness-exit=%s\nTLC-exit=%s\n' \
    "$(<"$run/disposition")" "$(<"$run/harness-exit")" "$(<"$cap/exit")"
grep -m1 '^Recovery completed\.' "$cap/stdout"
if [[ $(<"$run/disposition") = normal-complete ]]; then
    [[ $(<"$cap/exit") = 0 && $(<"$run/harness-exit") = 0 ]]
    grep -Fx 'Model checking completed. No error has been found.' "$cap/stdout"
    grep -E '^[0-9,]+ states generated, [0-9,]+ distinct states found, 0 states left on queue\.$' "$cap/stdout"
    grep -E '^The depth of the complete state graph search is [0-9]+\.$' "$cap/stdout"
fi
