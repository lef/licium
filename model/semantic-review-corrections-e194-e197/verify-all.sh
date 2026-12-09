#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: bounded correction suite
# SPEC: specs/contract.md
# Description: Executes the correction oracles without the long or cold-start corpus.
# Globals: inherited bounded test controls.
# Arguments: fresh output directory.
# Outputs: retained ordinary and mutant artifacts.
# Returns: zero only if focused oracles, controls and portability gates pass.
# State Effects: writes the requested fresh directory and disposable ShellSpec work.
# Idempotency: reproducible under fresh paths.
set -eu
[ "$#" -eq 1 ] || exit 64
work=$1
[ ! -e "$work" ] || exit 73
mkdir -p "$work"
component=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
for group in protocol algebra sequence errors; do
    sh "$component/bin/verify.sh" "$work/$group" "$group"
done
sh "$component/bin/verify-mutations.sh" "$work/mutations"
sh "$component/bin/verify-static.sh"
printf 'E194_E197_FOCUSED_VALID ordinary_assertions=107 mutants=6\n'
