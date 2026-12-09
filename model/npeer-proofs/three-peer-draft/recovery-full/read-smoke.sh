#!/bin/bash
set -euo pipefail
[[ $# = 1 ]]
[[ ! -e $1/work && ! -L $1/work ]]
for n in success failure interrupted; do
    (cd "$1/$n" && sha256sum --strict -c capture.sha256)
    [[ $(stat -c %a "$1/$n/stdout") = 600 &&
       $(stat -c %a "$1/$n/stderr") = 600 ]]
done
[[ $(<"$1/success/exit") = 0 &&
   $(<"$1/success/stdout") = healthy &&
   $(<"$1/success/stderr") = notice ]]
[[ $(<"$1/failure/exit") = 23 &&
   $(<"$1/failure/stdout") = partial &&
   $(<"$1/failure/stderr") = problem ]]
[[ $(<"$1/interrupted/exit") = 137 &&
   $(<"$1/interrupted/stdout") = interruption-ready &&
   $(<"$1/interrupted/stderr") = before-stop &&
   $(<"$1/interrupted/interruption") = smoke-stop ]]
