#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: verify exact replay and same-ID variant behavior through the actual filesystem sync contract
# Globals: none
# Arguments: none
# Outputs: one stable success marker
# Returns: zero only when replay is idempotent and collision preserves canonical bytes plus valid prefix
# State Effects: creates and removes only one private temporary tree
# Idempotency: repeated runs use fresh state and produce the same marker
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo_root=$(CDPATH='' cd -- "$root/../.." && pwd)
kernel="$root/bin/kernel.sh"
sync="$repo_root/model/filesystem-sync-contract/bin/sync.sh"
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-sync-controls.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM

receiver="$work/receiver"; sender="$work/sender"
sh "$kernel" init "$receiver" sqlite "$root/fixtures/local-c.tsv"
sh "$kernel" put-object "$receiver" "$root/fixtures/base-objects.tsv"
sh "$kernel" export "$receiver" >"$work/before-replay.tsv"
sh "$kernel" put-object "$receiver" "$root/fixtures/base-objects.tsv"
sh "$kernel" export "$receiver" >"$work/after-replay.tsv"
cmp "$work/before-replay.tsv" "$work/after-replay.tsv"

sh "$kernel" init "$sender" flatfile "$root/fixtures/local-a.tsv"
sh "$kernel" put-object "$sender" "$root/fixtures/collision-bundle.tsv"
sh "$sync" cut "$sender" "$work/sender-cut" collision-sender
sh "$sync" cut "$receiver" "$work/receiver-cut" collision-receiver
sh "$sync" plan "$work/sender-cut" "$work/receiver-cut" "$work/session" sender receiver
if sh "$sync" transfer "$work/session" "$receiver" all normal >"$work/transfer.out" 2>"$work/transfer.err"; then
    printf 'CORE_V1_COLLISION_TRANSFER_ACCEPTED\n' >&2; exit 1
fi
sh "$sync" status "$work/session" | grep '^failed' >/dev/null
sh "$kernel" export "$receiver" >"$work/after-collision.tsv"
awk -F '\t' '$1=="assoc-a-valid"{prefix=1}$1=="def-main"&&$7=="sem-v1"{canonical=1}$1=="def-main"&&$7=="sem-v9"{variant=1}END{exit !(prefix&&canonical&&!variant)}' "$work/after-collision.tsv"
printf 'CORE_V1_SYNC_CONTROLS_VALID\n'
