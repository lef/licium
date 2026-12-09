#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/testing.md
# Description: run the complete non-heavy E156-E164 public-candidate gate without duplicating quick inside integration
# Globals: inherited by static and integration components
# Arguments: none
# Outputs: delegated markers followed by E156_E164_ALL_VALID
# Returns: zero only when static and integration, including quick, pass
# State Effects: creates only delegated temporary state and loopback listeners
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E156_ALL_USAGE\n' >&2; exit 2; }
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/bin/verify-static.sh"
sh "$root/bin/verify-integration.sh"
printf 'E156_E164_ALL_VALID\n'
