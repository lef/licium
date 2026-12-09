#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: run the complete non-heavy E165-E169 candidate gate
# Globals: TMPDIR may select private evidence storage
# Arguments: none
# Outputs: quick, static, governance, impact, and E165_E169_VERIFY_VALID markers
# Returns: zero only when every non-heavy completion gate passes
# State Effects: creates and removes private evidence logs
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E165_VERIFY_ALL_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e165-all.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
sh "$bin_dir/verify-quick.sh" | tee "$work/quick.log"
sh "$bin_dir/verify-static.sh" | tee "$work/static.log"
sh "$bin_dir/verify-governance.sh" | tee "$work/governance.log"
sh "$bin_dir/verify-impact.sh" "$work/quick.log" "$work/static.log" "$work/governance.log"
printf 'E165_E169_VERIFY_VALID\n'
