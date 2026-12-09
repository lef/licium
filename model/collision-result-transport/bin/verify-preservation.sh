#!/bin/sh
# Tier: 3
# Role: inherited living-test closure verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$c/../.." && pwd)
sh "$repo/model/semantic-composition-audit/bin/verify-preservation.sh"
[ -z "$(git -C "$repo" diff --name-only -- model/semantic-composition-audit)" ] || {
  printf '%s\n' 'E178_E185_E170_CLOSURE_CHANGED' >&2
  exit 1
}
printf '%s\n' 'E178_E185_PRESERVATION_VALID inherited_suites=15 heavy_runs=0'
