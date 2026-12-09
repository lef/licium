#!/bin/sh
# contextus-dev-sh: tier=3 role=static-verifier spec=model/semantic-composition-audit/specs/testing.md
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit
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
printf 'E170_E177_STATIC_VALID\n'
