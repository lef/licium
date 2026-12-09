#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: project and synchronize only a public pinned evaluation closure
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
work=$1 report=$2; mkdir -p "$work/peers"
init_peer "$work/peers/A" sqlite; init_peer "$work/peers/B" flatfile; init_peer "$work/peers/P" flatfile
"$backend" ingest "$work/peers/A" "$root/fixtures/closure-all.tsv"
"$backend" export "$work/peers/A" | awk -F '\t' '$1=="root-auth-v1" || $1=="definition-auth-v1" || $1=="profile-login-v1" || $1=="login-public-v1"' >"$work/closure.tsv"
"$backend" ingest "$work/peers/P" "$work/closure.tsv"
sync_once "$work" closure P B all reverse
"$backend" export "$work/peers/B" >"$work/received.tsv"
grep -F -q 'root-auth-v1' "$work/received.tsv"; grep -F -q 'definition-auth-v1' "$work/received.tsv"; grep -F -q 'profile-login-v1' "$work/received.tsv"
if grep -F 'forbidden-secret-v1' "$work/received.tsv" >/dev/null; then printf 'FEDERATION_SECRET_LEAK\n' >&2; exit 1; fi
printf '%s\n' \
 'forbidden-secret	projection	not-present' \
 'pinned-closure	root-definition-profile	replayable' \
 'public-evaluable-objects	sync	complete' >"$report"
