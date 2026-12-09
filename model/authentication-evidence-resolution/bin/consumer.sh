#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-fixture
# SPEC: specs/placement.md
# Description: resolve and evaluate Evidence without access to a producer path or shared registry
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
backend=${SYNC_BACKEND:-"$root/../six-peer-conflict/bin/backend.sh"}
evaluate="$root/bin/evaluate.sh"
mode=$1
case $mode in
    inline) objects=$2; request=$3 ;;
    transient) store=$2; ref=$3; request=$4; objects="$store/$ref.tsv"; [ -f "$objects" ] || { printf 'rejected\tEVIDENCE_REF_UNAVAILABLE\n'; exit 0; } ;;
    repository)
        peer=$2; request=$3; objects=$(mktemp); trap 'rm -f "$objects"' EXIT HUP INT TERM
        if ! sh "$backend" export "$peer" >"$objects" 2>/dev/null; then printf 'rejected\tEVIDENCE_REF_UNAVAILABLE\n'; exit 0; fi
        ;;
    *) printf 'EVIDENCE_CONSUMER_USAGE\n' >&2; exit 1 ;;
esac
sh "$evaluate" "$objects" "$request"
