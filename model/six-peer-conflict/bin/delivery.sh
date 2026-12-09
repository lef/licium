#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/delivery.md
# Description: deliver a sender Object inventory to a receiver in a selected order
# Globals: none
# Arguments: SOURCE_PEER DESTINATION_PEER normal|reverse
# Outputs: no output on success and backend failure identities on stderr
# Returns: zero when the complete bundle is accepted
# State Effects: may atomically add Objects to the destination peer
# Idempotency: redelivery of an unchanged source inventory changes no destination state
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
backend="$script_dir/backend.sh"

[ "$#" -eq 3 ] || { printf '%s\n' E75_DELIVERY_USAGE >&2; exit 1; }
source_peer="$1"
destination_peer="$2"
order="$3"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM

"$backend" export "$source_peer" >"$work/export.tsv"
case "$order" in
    normal) sed -n 'p' "$work/export.tsv" >"$work/bundle.tsv" ;;
    reverse) LC_ALL=C sort -r "$work/export.tsv" >"$work/bundle.tsv" ;;
    *) printf '%s: %s\n' E75_DELIVERY_ORDER_INVALID "$order" >&2; exit 1 ;;
esac
"$backend" ingest "$destination_peer" "$work/bundle.tsv"
