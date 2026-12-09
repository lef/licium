#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: run the low-load public-candidate semantic and falsification gates without protocol integration
# Globals: none
# Arguments: none
# Outputs: delegated markers followed by E156_E164_QUICK_VALID
# Returns: zero only when normal, archive, mutation, living, and impact gates pass
# State Effects: creates only delegated temporary state
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E156_QUICK_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$bin_dir/verify-normal.sh"
sh "$bin_dir/verify-resource-publication.sh"
sh "$bin_dir/verify-bidirectional-ingest.sh"
sh "$bin_dir/verify-primitive-deletions.sh"
sh "$bin_dir/verify-archive.sh" >/dev/null
sh "$bin_dir/verify-mutations.sh"
sh "$bin_dir/verify-living-tests.sh"
sh "$bin_dir/verify-impact.sh" >/dev/null
printf 'E156_E164_QUICK_VALID\n'
