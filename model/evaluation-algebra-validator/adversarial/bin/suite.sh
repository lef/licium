#!/bin/sh
# shellcheck shell=sh
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/../.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
sh "$root/bin/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
  yash -n "$source"; dash -n "$source"; shellcheck --shell=sh --severity=warning "$source"
done
(cd "$root" && shellspec --shell yash)
(cd "$root" && shellspec --shell dash)
(cd "$root" && shellspec --shell 'busybox sh')
sh "$root/verify.sh"; sh "$root/self-test.sh"
sh "$root/verify-adversarial.sh"; sh "$root/self-test-adversarial.sh"
"$repo/.contextus/runtime/bin/cs-lint" "$repo/model/PLAN-E132-E139.md" "$repo/model/ACCEPTANCE-E132-E139.md" "$repo/model/TDD-E132-E139.md" "$repo/model/RESULTS-E132-E139.md" "$repo/model/RESULTS-E132-E139.en.md" "$repo/model/EXIT-AUDIT-E132-E139.md" "$repo/model/reviews/e132-e139-plan-acceptance-review.md" "$repo/model/reviews/e132-e139-final-implementation-review.md" "$root/specs/aggregate.md"
"$repo/.contextus/runtime/bin/contextus-binding-check" --project "$repo"
printf 'E132_E139_SUITE_VALID\n'
