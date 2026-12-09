#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/scenario.md
# Description: shared deterministic peer and Sync helpers for E81-E87 scenarios
set -eu

: "${SYNC_PROJECT_ROOT:?SYNC_PROJECT_ROOT must name the experiment root}"

sync_command="$SYNC_PROJECT_ROOT/bin/sync.sh"
backend_command="$SYNC_PROJECT_ROOT/../six-peer-conflict/bin/backend.sh"
base_fixture="$SYNC_PROJECT_ROOT/fixtures/base.tsv"

init_peer() {
    _common_peer="$1"
    _common_kind="$2"
    "$backend_command" init "$_common_peer" "$_common_kind"
    "$backend_command" ingest "$_common_peer" "$base_fixture"
}

put_bundle() {
    "$backend_command" ingest "$1" "$2"
}

capture_cut() {
    "$sync_command" cut "$1" "$2" "$3"
}

plan_session() {
    "$sync_command" plan "$1" "$2" "$3" "$4" "$5"
}

transfer_session() {
    "$sync_command" transfer "$1" "$2" "$3" "$4"
}

peer_export() {
    "$backend_command" export "$1"
}

peer_count() {
    "$backend_command" count "$1"
}

manifest_ids() {
    cut -f 1 "$1/manifest.tsv" | paste -sd, -
}

write_state_row() {
    printf '%s\n' "$2" >"$1"
}
