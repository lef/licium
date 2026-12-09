#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/executor.md
# Description: run the new E140-E147 behavioral suite without prior full regressions
# Globals: TMPDIR and component globals may select temporary roots and bounded controls
# Arguments: none
# Outputs: quick, behavior, and E140_E147_BEHAVIOR_GATE_VALID markers
# Returns: zero only when quick and two-fresh-root behavior gates succeed
# State Effects: creates and removes delegated temporary experiment state
# Idempotency: repeated runs use fresh roots and require byte-identical portable reports
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/verify-quick.sh"
sh "$root/verify.sh"
printf '%s\n' E140_E147_BEHAVIOR_GATE_VALID
