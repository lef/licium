#!/bin/sh
# Tier: 3
# Role: aggregate verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
sh "$c/bin/verify-static.sh"
sh "$c/bin/verify-normal.sh"
sh "$c/bin/verify-sensitivity.sh"
sh "$c/bin/verify-schedules.sh"
sh "$c/bin/verify-mixed-peers.sh"
sh "$c/bin/verify-mutations.sh"
sh "$c/bin/verify-preservation.sh"
sh "$c/bin/verify-integration.sh"
printf '%s\n' 'E178_E185_ALL_LIGHTWEIGHT_VALID'
