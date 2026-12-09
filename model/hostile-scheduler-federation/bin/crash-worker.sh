#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test-helper
# SPEC: specs/scheduler.md
# Description: terminate an executor at a named stable Sync boundary
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
point=$1 work=$2
"$sync" cut "$work/peers/A" "$work/cuts/crash-s" crash-s
"$sync" cut "$work/peers/B" "$work/cuts/crash-r" crash-r
[ "$point" != after-cut ] || kill -9 "$$"
"$sync" plan "$work/cuts/crash-s" "$work/cuts/crash-r" "$work/sessions/crash" A B
[ "$point" != after-plan ] || kill -9 "$$"
case "$point" in
    valid-prefix) "$sync" transfer "$work/sessions/crash" "$work/peers/B" 1 normal; kill -9 "$$" ;;
    before-receipt) "$sync" transfer "$work/sessions/crash" "$work/peers/B" all normal; kill -9 "$$" ;;
    after-receipt) "$sync" transfer "$work/sessions/crash" "$work/peers/B" all normal; printf 'complete\n' >"$work/receipt"; kill -9 "$$" ;;
esac
