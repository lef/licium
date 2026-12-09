#!/bin/sh
# Tier: 3
# Role: portability and shell quality verifier
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
find "$c" -type f -name '*.sh' -print | LC_ALL=C sort |
while IFS= read -r source; do
  yash -n "$source"
  dash -n "$source"
  busybox sh -n "$source"
  shellcheck --shell=sh --severity=warning "$source"
done
(cd "$c" && shellspec --shell yash)
(cd "$c" && shellspec --shell dash)
(cd "$c" && shellspec --shell 'busybox sh')
sh "$c/bin/verify-manifest.sh"
printf '%s\n' 'E178_E185_STATIC_VALID shells=3 examples=5'
