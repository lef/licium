#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: prove pin, independent-root, and assurance controls reject mutations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
evaluate="$root/bin/evaluate-evidence.sh"; closures="$root/fixtures/closures.tsv"
printf '%s\n' 'chain	B	wrong-root	definition-chain-b	profile-b	tf-v1	aal2	ev-a	root-auth-a	authority-a	account-a	or' >"$tmp/pin.tsv"
sh "$evaluate" "$tmp/pin.tsv" "$closures" >"$tmp/pin.out"
grep -Fx -q 'rejected	pin-mismatch	B' "$tmp/pin.out"
printf '%s\n' 'three	J	root-three-j	definition-three-j	profile-j	tf-v1	aal1	ev-1,ev-2	root-shared-auth	authority-1,authority-2	sub-1+sub-2	and' >"$tmp/shared.tsv"
sh "$evaluate" "$tmp/shared.tsv" "$closures" >"$tmp/shared.out"
grep -Fx -q 'rejected	insufficient-independent-evidence	J' "$tmp/shared.out"
awk -F '\t' -v OFS='\t' '$1=="chain" && $2=="B" { $8="aal3" } { print }' "$closures" >"$tmp/escalating.tsv"
printf '%s\n' 'chain	B	root-chain-b	definition-chain-b	profile-b	tf-v1	aal2	ev-a	root-auth-a	authority-a	account-a	or' >"$tmp/assurance.tsv"
sh "$evaluate" "$tmp/assurance.tsv" "$tmp/escalating.tsv" >"$tmp/assurance.out"
grep -Fx -q 'rejected	assurance-escalation	B' "$tmp/assurance.out"
printf 'E102_E110_SELF_TEST_VALID\n'
