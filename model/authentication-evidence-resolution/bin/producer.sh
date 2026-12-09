#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-fixture
# SPEC: specs/placement.md
# Description: place one Evidence bundle in a transient store or Repository peer
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
backend=${SYNC_BACKEND:-"$root/../six-peer-conflict/bin/backend.sh"}
case $1 in
    transient)
        bundle=$2 store=$3 ref=$4
        mkdir -p "$store"
        cp "$bundle" "$store/$ref.tsv"
        ;;
    repository)
        bundle=$2 peer=$3 kind=$4
        sh "$backend" init "$peer" "$kind"
        sh "$backend" ingest "$peer" "$bundle"
        ;;
    *) printf 'EVIDENCE_PRODUCER_USAGE\n' >&2; exit 1 ;;
esac
