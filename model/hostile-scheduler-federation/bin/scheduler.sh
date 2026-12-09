#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 3
# role: porcelain
# SPEC: specs/scheduler.md
# Description: replay deterministic hostile Sync schedule traces
# Globals: none
# Arguments: TRACE WORK
# Outputs: normalized operation count or stable failure identity
# Returns: zero on complete replay, 137 on CRASH, nonzero on invalid trace or Sync failure
# State Effects: creates peer, cut, session, link, event, and final-state artifacts under WORK
# Idempotency: replay is deterministic only into a fresh WORK path
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
trace=$1 work=$2
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
mkdir -p "$work/peers" "$work/cuts" "$work/sessions"
touch "$work/links.tsv" "$work/events.tsv"
sequence=0
trace_ops=0

need_peer() { [ -d "$work/peers/$1" ] || { printf 'SCHEDULER_PEER_MISSING: %s\n' "$1" >&2; exit 1; }; }
link_state() { awk -F '\t' -v f="$1" -v t="$2" '$1==f && $2==t { s=$3 } END { print s }' "$work/links.tsv"; }
set_link() {
    awk -F '\t' -v f="$1" -v t="$2" '!( $1==f && $2==t )' "$work/links.tsv" >"$work/links.new"
    printf '%s\t%s\t%s\n' "$1" "$2" "$3" >>"$work/links.new"
    LC_ALL=C sort "$work/links.new" >"$work/links.tsv"
    rm "$work/links.new"
}
plan_named() {
    _s_name=$1 _s_from=$2 _s_to=$3
    need_peer "$_s_from"; need_peer "$_s_to"
    [ "$(link_state "$_s_from" "$_s_to")" = up ] || { printf 'SCHEDULER_LINK_DOWN\n' >&2; exit 1; }
    "$sync" cut "$work/peers/$_s_from" "$work/cuts/$_s_name-s" "$_s_name-s"
    "$sync" cut "$work/peers/$_s_to" "$work/cuts/$_s_name-r" "$_s_name-r"
    "$sync" plan "$work/cuts/$_s_name-s" "$work/cuts/$_s_name-r" \
        "$work/sessions/$_s_name" "$_s_from" "$_s_to"
}
deliver_named() {
    _s_name=$1
    [ -d "$work/sessions/$_s_name" ] || { printf 'SCHEDULER_SESSION_MISSING\n' >&2; exit 1; }
    _s_receiver=$(awk -F '\t' '$1=="receiver" { print $2 }' "$work/sessions/$_s_name/meta.tsv")
    "$sync" transfer "$work/sessions/$_s_name" "$work/peers/$_s_receiver" "$2" "$3"
}
drain_rounds() {
    _s_round=1
    while [ "$_s_round" -le "$1" ]; do
        while IFS="$(printf '\t')" read -r _s_from _s_to _s_state; do
            [ "$_s_state" = up ] || continue
            sequence=$((sequence + 1)); _s_name="drain-$_s_round-$sequence"
            plan_named "$_s_name" "$_s_from" "$_s_to"
            deliver_named "$_s_name" all normal
        done <"$work/links.tsv"
        _s_round=$((_s_round + 1))
    done
}

while IFS="$(printf '\t')" read -r op a b c rest; do
    [ -n "$op" ] || continue
    trace_ops=$((trace_ops + 1))
    sequence=$((sequence + 1))
    case "$op" in
        INIT) case "$b" in sqlite|flatfile) ;; *) printf 'SCHEDULER_BACKEND_INVALID\n' >&2; exit 1;; esac; init_peer "$work/peers/$a" "$b" ;;
        WRITE) need_peer "$a"; [ -f "$root/fixtures/$b" ] || { printf 'SCHEDULER_FIXTURE_MISSING\n' >&2; exit 1; }; "$backend" ingest "$work/peers/$a" "$root/fixtures/$b" ;;
        LINK) need_peer "$a"; need_peer "$b"; case "$c" in up|down) ;; *) printf 'SCHEDULER_LINK_STATE_INVALID\n' >&2; exit 1;; esac; set_link "$a" "$b" "$c" ;;
        PLAN) plan_named "$a" "$b" "$c" ;;
        DELIVER) deliver_named "$a" "$b" "$c" ;;
        CRASH) printf 'crash\t%s\n' "$a" >>"$work/events.tsv"; kill -9 "$$"; exit 88 ;;
        RESTART) printf 'restart\t%s\n' "$a" >>"$work/events.tsv" ;;
        DRAIN) drain_rounds "$a" ;;
        *) printf 'SCHEDULER_OPERATION_INVALID: %s\n' "$op" >&2; exit 1 ;;
    esac
done <"$trace"
export_all "$work" "$work/final.tsv"
printf 'operations\t%s\n' "$trace_ops"
