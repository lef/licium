#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: pinned profile and real-shell correction verifier
# SPEC: specs/contract.md
# Description: Verifies source portability and exercises actual code under three shells.
# Globals: none
# Arguments: none.
# Outputs: profile, syntax, ShellSpec and component manifest receipts.
# Returns: zero only when every declared static and bounded behavior gate passes.
# State Effects: ShellSpec creates disposable test directories.
# Idempotency: repeated runs preserve source inputs.
set -eu
[ "$#" -eq 0 ] || exit 64
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
legacy=$repo/model/semantic-saturation-e186-e193
dev_sh=$repo/../contextus-dev-sh
lock=$repo/.contextus/project/dev-sh-profile.lock.tsv
[ "$(git -C "$dev_sh" rev-parse HEAD)" = "$(awk -F '\t' '$1=="revision"{print $2}' "$lock")" ]
awk -F '\t' '$1=="scope"&&index(","$2",",",model/semantic-review-corrections-e194-e197,"){found=1}END{exit !found}' "$lock"
sh "$dev_sh/bin/dev-sh-profile-check.sh" tools
for project in "$legacy" "$component"; do
    sh "$dev_sh/bin/dev-sh-profile-check.sh" project "$project"
    sh "$dev_sh/bin/dev-sh-profile-check.sh" tests "$project"
    find "$project" -type f -name '*.sh' -print |
    while IFS= read -r file; do busybox sh -n "$file"; done
done
for shell in yash dash busybox; do
    if [ "$shell" = busybox ]; then interpreter='busybox sh'; else interpreter=$shell; fi
    (cd "$component" && LICIUM_TEST_SHELL=$shell shellspec --shell "$interpreter")
done
sh "$legacy/bin/verify-authority.sh"
sh "$legacy/bin/verify-manifest.sh"
printf 'E194_E197_STATIC_VALID shells=3 examples_per_shell=4\n'
