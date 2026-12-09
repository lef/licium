#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: inject five executor crash boundaries and prove resumability
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
base=$1 report=$2; mkdir -p "$base"; : >"$report"
for point in after-cut after-plan valid-prefix before-receipt after-receipt; do
    work="$base/$point"; mkdir -p "$work/peers" "$work/cuts" "$work/sessions"
    init_peer "$work/peers/A" sqlite; init_peer "$work/peers/B" flatfile
    "$backend" ingest "$work/peers/A" "$root/fixtures/a.tsv"; "$backend" ingest "$work/peers/A" "$root/fixtures/b.tsv"
    set +e
    sh "$root/bin/crash-worker.sh" "$point" "$work" >/dev/null 2>&1
    status=$?
    set -e
    [ "$status" -gt 128 ]
    case "$point" in
        after-cut) sync_once "$work" retry A B all normal ;;
        after-plan) "$sync" transfer "$work/sessions/crash" "$work/peers/B" all normal ;;
        valid-prefix) [ "$("$backend" count "$work/peers/B")" -eq 3 ]; "$sync" transfer "$work/sessions/crash" "$work/peers/B" all normal ;;
        before-receipt) "$sync" transfer "$work/sessions/crash" "$work/peers/B" all normal; printf 'complete\n' >"$work/receipt" ;;
        after-receipt) "$sync" transfer "$work/sessions/crash" "$work/peers/B" all normal ;;
    esac
    [ "$("$backend" count "$work/peers/B")" -eq 4 ]
    case "$point" in valid-prefix) printf 'valid-prefix\tpreserved\tcomplete\n' >>"$report" ;; *) printf '%s\tretry\tcomplete\n' "$point" >>"$report" ;; esac
done
LC_ALL=C sort -o "$report" "$report"
