#!/bin/sh
set -eu
[ "$#" -eq 2 ] || exit 2
state=$1
guard_work=$2
"$(dirname "$0")/verify-static.sh"
"$(dirname "$0")/verify-quick.sh"
"$(dirname "$0")/run-gated.sh" "$state" "$guard_work"
"$(dirname "$0")/verify-resume.sh" "$state"
printf 'E170_E177_ALL_VALID\n'
