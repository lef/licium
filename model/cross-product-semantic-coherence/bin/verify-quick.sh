#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: run E156-E169 lightweight semantic and falsification gates
# Globals: none
# Arguments: none
# Outputs: delegated markers and E156_E169_QUICK_VALID
# Returns: zero only when all lightweight semantic checks pass
# State Effects: creates only delegated temporary state
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E165_QUICK_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
prior=$repo/model/public-candidate-semantics/bin

sh "$prior/verify-normal.sh"
sh "$prior/verify-resource-publication.sh"
sh "$prior/verify-bidirectional-ingest.sh"
sh "$prior/verify-primitive-deletions.sh"
sh "$prior/verify-archive.sh" >/dev/null
sh "$prior/verify-mutations.sh"
sh "$bin_dir/verify-normal.sh"
sh "$bin_dir/verify-mutations.sh"
printf 'E156_E169_QUICK_VALID\n'
