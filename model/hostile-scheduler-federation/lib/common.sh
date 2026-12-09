#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/scheduler.md
# Description: common Repository and anti-entropy helpers for E88-E94
set -eu

: "${HSF_ROOT:?HSF_ROOT must name experiment root}"
backend="$HSF_ROOT/../six-peer-conflict/bin/backend.sh"
sync="$HSF_ROOT/../filesystem-sync-contract/bin/sync.sh"

init_peer() {
    "$backend" init "$1" "$2"
    "$backend" ingest "$1" "$HSF_ROOT/fixtures/base.tsv"
}

sync_once() {
    _h_work=$1 _h_name=$2 _h_from=$3 _h_to=$4 _h_limit=$5 _h_order=$6
    mkdir -p "$_h_work/cuts" "$_h_work/sessions"
    "$sync" cut "$_h_work/peers/$_h_from" "$_h_work/cuts/$_h_name-s" "$_h_name-s"
    "$sync" cut "$_h_work/peers/$_h_to" "$_h_work/cuts/$_h_name-r" "$_h_name-r"
    "$sync" plan "$_h_work/cuts/$_h_name-s" "$_h_work/cuts/$_h_name-r" \
        "$_h_work/sessions/$_h_name" "$_h_from" "$_h_to"
    "$sync" transfer "$_h_work/sessions/$_h_name" "$_h_work/peers/$_h_to" \
        "$_h_limit" "$_h_order"
}

export_all() {
    _h_work=$1 _h_out=$2
    : >"$_h_out"
    for _h_peer in A B C D E F; do
        [ -d "$_h_work/peers/$_h_peer" ] || continue
        printf 'peer\t%s\n' "$_h_peer" >>"$_h_out"
        "$backend" export "$_h_work/peers/$_h_peer" >>"$_h_out"
    done
}

assert_equal_inventory() {
    _h_work=$1
    _h_first=
    for _h_peer in A B C D E F; do
        [ -d "$_h_work/peers/$_h_peer" ] || continue
        "$backend" export "$_h_work/peers/$_h_peer" >"$_h_work/export-$_h_peer.tsv"
        if [ -z "$_h_first" ]; then _h_first=$_h_peer
        else cmp "$_h_work/export-$_h_first.tsv" "$_h_work/export-$_h_peer.tsv"; fi
    done
}
