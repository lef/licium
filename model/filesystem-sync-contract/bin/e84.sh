#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: exercise six-peer continuous-write prefix convergence and drain
# Globals: none
# Arguments: WORKSPACE REPORT ORDER
# Outputs: writes the normalized E84 report
# Returns: zero only when five-round prefix and final inventory convergence hold
# State Effects: creates six peers and seventeen rounds of cuts and sessions
# Idempotency: a fresh workspace and order yield the same normalized report
# size-exception: deterministic six-peer epoch orchestration is kept visible as one experiment
set -eu

SYNC_PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
export SYNC_PROJECT_ROOT
# shellcheck source=../lib/common.sh
. "$SYNC_PROJECT_ROOT/lib/common.sh"
work="$1"
report="$2"
order="$3"
mkdir -p "$work/peers" "$work/rounds"
: >"$work/latency.tsv"

for _e84_peer in A B C D E F; do
    case "$_e84_peer" in A|B|C) _e84_kind=sqlite ;; *) _e84_kind=flatfile ;; esac
    init_peer "$work/peers/$_e84_peer" "$_e84_kind"
done

next_peer() {
    case "$1" in A) printf B ;; B) printf C ;; C) printf D ;; D) printf E ;; E) printf F ;; F) printf A ;; esac
}

peer_order() {
    if [ "$order" = reverse ]; then printf '%s\n' F E D C B A; else printf '%s\n' A B C D E F; fi
}

expected_prefix() {
    _e84_threshold="$1"
    _e84_expected="$2"
    _e84_expected_epoch=1
    while [ "$_e84_expected_epoch" -le "$_e84_threshold" ]; do
        _e84_expected_num=$(printf '%02d' "$_e84_expected_epoch")
        for _e84_expected_peer in A B C D E F; do
            printf 'cw-%s-%s\ncw-root-%s-%s\n' \
                "$_e84_expected_num" "$_e84_expected_peer" \
                "$_e84_expected_num" "$_e84_expected_peer"
        done
        _e84_expected_epoch=$((_e84_expected_epoch + 1))
    done | LC_ALL=C sort >"$_e84_expected"
}

assert_prefix() {
    _e84_threshold="$1"
    _e84_phase="$2"
    expected_prefix "$_e84_threshold" "$work/expected-prefix.tsv"
    for _e84_assert_peer in A B C D E F; do
        peer_export "$work/peers/$_e84_assert_peer" >"$work/current.tsv"
        awk -F '\t' '
            FILENAME == ARGV[1] { wanted[$1]=1; next }
            $1 in wanted { print $1 }
        ' "$work/expected-prefix.tsv" "$work/current.tsv" | LC_ALL=C sort \
            >"$work/actual-prefix.tsv"
        cmp "$work/expected-prefix.tsv" "$work/actual-prefix.tsv" || {
            printf '%s: %s %s\n' SYNC_PREFIX_STARVATION "$_e84_phase" \
                "$_e84_assert_peer" >&2
            exit 1
        }
    done
    printf '%s\t%s\t6\n' "$_e84_phase" "$_e84_threshold" >>"$work/latency.tsv"
}

run_round() {
    _e84_round="$1"
    _e84_dir="$work/rounds/$_e84_round"
    mkdir -p "$_e84_dir/cuts" "$_e84_dir/sessions"
    for _e84_sender in A B C D E F; do
        capture_cut "$work/peers/$_e84_sender" "$_e84_dir/cuts/$_e84_sender" \
            "cut-$_e84_round-$_e84_sender"
    done
    for _e84_sender in A B C D E F; do
        _e84_receiver=$(next_peer "$_e84_sender")
        plan_session "$_e84_dir/cuts/$_e84_sender" "$_e84_dir/cuts/$_e84_receiver" \
            "$_e84_dir/sessions/$_e84_sender-$_e84_receiver" "$_e84_sender" "$_e84_receiver"
    done
    peer_order | while IFS= read -r _e84_sender; do
        _e84_receiver=$(next_peer "$_e84_sender")
        transfer_session "$_e84_dir/sessions/$_e84_sender-$_e84_receiver" \
            "$work/peers/$_e84_receiver" all normal
    done
}

_e84_epoch=1
while [ "$_e84_epoch" -le 12 ]; do
    _e84_num=$(printf '%02d' "$_e84_epoch")
    for _e84_peer in A B C D E F; do
        _e84_parent=r0
        if [ "$_e84_epoch" -gt 1 ]; then
            _e84_previous=$(printf '%02d' "$((_e84_epoch - 1))")
            _e84_parent="cw-root-$_e84_previous-$_e84_peer"
        fi
        printf '%s\n' \
            "cw-$_e84_num-$_e84_peer	fact	$_e84_peer	epoch	$_e84_num	line-$_e84_peer	-	-	-	-" \
            "cw-root-$_e84_num-$_e84_peer	root	$_e84_peer	-	-	-	-	$_e84_parent	cw-$_e84_num-$_e84_peer,g0	-" \
            >"$work/epoch-$_e84_num-$_e84_peer.tsv"
        put_bundle "$work/peers/$_e84_peer" "$work/epoch-$_e84_num-$_e84_peer.tsv"
    done
    run_round "active-$_e84_num"
    if [ "$_e84_epoch" -ge 5 ]; then
        assert_prefix "$((_e84_epoch - 4))" "active-$_e84_num"
    fi
    _e84_epoch=$((_e84_epoch + 1))
done

for _e84_peer in A B C D E F; do
    peer_export "$work/peers/$_e84_peer" |
        awk -F '\t' '$1 ~ /^cw-(root-)?0[1-8]-/ { print $1 }' | LC_ALL=C sort >"$work/prefix-$_e84_peer"
    [ "$(awk 'END { print NR + 0 }' "$work/prefix-$_e84_peer")" -eq 96 ] || {
        printf '%s: %s\n' SYNC_PREFIX_STARVATION "$_e84_peer" >&2; exit 1;
    }
    printf 'active-prefix\t%s\t96\tconverged-through-8\n' "$_e84_peer" >>"$work/report.tsv"
done
for _e84_peer in B C D E F; do
    cmp "$work/prefix-A" "$work/prefix-$_e84_peer" || {
        printf '%s: %s\n' SYNC_PREFIX_STARVATION "$_e84_peer" >&2; exit 1;
    }
done

_e84_drain=1
while [ "$_e84_drain" -le 5 ]; do
    run_round "drain-$_e84_drain"
    if [ "$_e84_drain" -le 4 ]; then
        assert_prefix "$((8 + _e84_drain))" "drain-$_e84_drain"
    fi
    _e84_drain=$((_e84_drain + 1))
done
[ "$(awk 'END { print NR + 0 }' "$work/latency.tsv")" -eq 12 ] || {
    printf '%s\n' SYNC_PREFIX_STARVATION >&2
    exit 1
}
peer_export "$work/peers/A" >"$work/full-A.tsv"
for _e84_peer in A B C D E F; do
    peer_export "$work/peers/$_e84_peer" >"$work/full-$_e84_peer.tsv"
    cmp "$work/full-A.tsv" "$work/full-$_e84_peer.tsv" || {
        printf '%s: %s\n' SYNC_DRAIN_DIVERGENCE "$_e84_peer" >&2; exit 1;
    }
    [ "$(peer_count "$work/peers/$_e84_peer")" -eq 146 ] || exit 1
    printf 'drained\t%s\t146\tfull-through-12\n' "$_e84_peer" >>"$work/report.tsv"
done
LC_ALL=C sort "$work/report.tsv" >"$report"
