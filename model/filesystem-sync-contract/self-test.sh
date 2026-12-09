#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/scenario.md
# Description: dynamically reject all fourteen E81-E87 forbidden outcomes
# Globals: none
# Arguments: none
# Outputs: one rejection receipt per control and E81_E87_SELF_TEST_VALID
# Returns: zero only when every forbidden outcome is observably absent
# State Effects: creates and removes one isolated scenario workspace
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$project_root/bin/scenario.sh" "$work/run" normal >/dev/null
reports="$work/run/reports"

pass() { printf 'REJECTED\t%s\n' "$1"; }
fail() { printf 'FALSE_GREEN\t%s\n' "$1" >&2; exit 1; }

grep -q '^post-cut.*e81-a2.*excluded$' "$reports/e81-cut-delta.tsv" || fail SYNC_POST_CUT_LEAK
pass SYNC_POST_CUT_LEAK
grep -q '^replayed.*3.*0.*complete$' "$reports/e82-resume.tsv" || fail SYNC_DUPLICATE_AMPLIFICATION
[ "$(awk 'END { print NR + 0 }' "$work/run/work/e82/final.ids")" -eq 3 ] ||
    fail SYNC_DUPLICATE_AMPLIFICATION
pass SYNC_DUPLICATE_AMPLIFICATION
grep -q '^interrupted.*1.*2.*incomplete$' "$reports/e82-resume.tsv" &&
    grep -q '^resumed.*3.*0.*complete$' "$reports/e82-resume.tsv" || fail SYNC_RESUME_LOST_PREFIX
pass SYNC_RESUME_LOST_PREFIX
awk -F '\t' '$1=="a-first" { a[$2]=$4 } $1=="b-first" { b[$2]=$4 }
    END { exit a["A"]==b["A"] && a["B"]==b["B"] ? 0 : 1 }' \
    "$reports/e83-bidirectional.tsv" || fail SYNC_DELIVERY_ORDER_DRIFT
pass SYNC_DELIVERY_ORDER_DRIFT
awk -F '\t' '$4!="e83-a,e83-b" { exit 1 } END { exit NR==4 ? 0 : 1 }' \
    "$reports/e83-bidirectional.tsv" || fail SYNC_REMOTE_REPLACED_LOCAL
pass SYNC_REMOTE_REPLACED_LOCAL
[ "$(grep -c '^active-prefix.*96.*converged-through-8$' "$reports/e84-prefix-convergence.tsv")" -eq 6 ] &&
    [ "$(awk 'END { print NR + 0 }' "$work/run/work/e84/latency.tsv")" -eq 12 ] &&
    grep -q '^active-05.*1.*6$' "$work/run/work/e84/latency.tsv" &&
    grep -q '^drain-4.*12.*6$' "$work/run/work/e84/latency.tsv" ||
    fail SYNC_PREFIX_STARVATION
pass SYNC_PREFIX_STARVATION
grep -q '^partial.*unavailable' "$reports/e85-root-publication.tsv" &&
    [ ! -s "$work/run/work/e85/partial.view" ] &&
    grep -q '^e85-member.*selected$' "$work/run/work/e85/complete.view" ||
    fail SYNC_PARTIAL_ROOT_VISIBLE
pass SYNC_PARTIAL_ROOT_VISIBLE
grep -q 'publication-stored-not-accepted$' "$reports/e85-root-publication.tsv" ||
    fail SYNC_PUBLICATION_AUTO_ACCEPTED
pass SYNC_PUBLICATION_AUTO_ACCEPTED
grep -q '^identity-variant.*failed.*local-preserved$' "$reports/e86-conflict-identity.tsv" ||
    fail SYNC_OBJECT_ID_VARIANT_ACCEPTED
pass SYNC_OBJECT_ID_VARIANT_ACCEPTED
grep -q '^valid-prefix.*retained.*before-failure$' "$reports/e86-conflict-identity.tsv" ||
    fail SYNC_VALID_PREFIX_ROLLED_BACK
pass SYNC_VALID_PREFIX_ROLLED_BACK
grep -q '^claims.*retention-trust-head-unclaimed$' "$reports/e87-receipts.tsv" ||
    fail SYNC_RECEIPT_OVERCLAIM
pass SYNC_RECEIPT_OVERCLAIM
awk -F '\t' '$1=="complete" { complete=$4 FS $5 FS $6 FS $7 }
    $1=="restart" { restart=$4 FS $5 FS $6 FS $7 }
    END { exit complete==restart ? 0 : 1 }' "$reports/e87-receipts.tsv" || fail SYNC_RESTART_DRIFT
cmp "$work/run/work/e87/before-restart.tsv" "$work/run/work/e87/after-restart.tsv" ||
    fail SYNC_RESTART_DRIFT
pass SYNC_RESTART_DRIFT
backend="$project_root/../six-peer-conflict/bin/backend.sh"
"$backend" init "$work/wrong-receiver" flatfile
if "$project_root/bin/sync.sh" transfer "$work/run/work/e87/session" "$work/wrong-receiver" \
    all normal >"$work/misbind.out" 2>"$work/misbind.err"; then
    fail SYNC_RECEIVER_MISBIND
fi
grep -q SYNC_RECEIVER_MISBIND "$work/misbind.err" || fail SYNC_RECEIVER_MISBIND
pass SYNC_RECEIVER_MISBIND
mkdir -p "$work/checksum/sender-peer" "$work/checksum/receiver-peer" \
    "$work/checksum/sender-cut" "$work/checksum/receiver-cut"
printf 'same-id\tfact\talice\tvalue\tsender\tline-s\t-\t-\t-\t-\n' \
    >"$work/checksum/sender-cut/objects.tsv"
printf 'same-id\tfact\talice\tvalue\treceiver\tline-r\t-\t-\t-\t-\n' \
    >"$work/checksum/receiver-cut/objects.tsv"
printf 'same-id\t12345\t99\n' >"$work/checksum/sender-cut/inventory.tsv"
printf 'same-id\t12345\t99\n' >"$work/checksum/receiver-cut/inventory.tsv"
printf '%s\n' cut-s >"$work/checksum/sender-cut/cut-id"
printf '%s\n' cut-r >"$work/checksum/receiver-cut/cut-id"
(CDPATH='' cd -- "$work/checksum/sender-peer" && pwd) >"$work/checksum/sender-cut/peer-path"
(CDPATH='' cd -- "$work/checksum/receiver-peer" && pwd) >"$work/checksum/receiver-cut/peer-path"
"$project_root/bin/sync.sh" plan "$work/checksum/sender-cut" \
    "$work/checksum/receiver-cut" "$work/checksum/session" A B
grep -q '^same-id' "$work/checksum/session/manifest.tsv" || fail SYNC_CHECKSUM_IDENTITY_ALIAS
pass SYNC_CHECKSUM_IDENTITY_ALIAS
printf '%s\n' E81_E87_SELF_TEST_VALID
