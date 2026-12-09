#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/sync.md
# Description: capture inventory cuts and incrementally exchange immutable Objects
# Globals: SYNC_BACKEND may select the E74-E80 backend command
# Arguments: cut, plan, transfer, or status with command-specific operands
# Outputs: normalized status rows or stable failure identities
# Returns: zero on valid progress and nonzero on invalid session or Object identity
# State Effects: creates cuts and sessions and incrementally adds Objects to a receiver
# Idempotency: repeated cut reads and exact transfer replay do not duplicate Objects
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
backend=${SYNC_BACKEND:-"$project_root/../six-peer-conflict/bin/backend.sh"}

fail() {
    printf '%s%s\n' "$1" "${2:+: $2}" >&2
    exit 1
}
write_state() {
    printf '%s\n' "$2" >"$1/state"
}
make_inventory() {
    _sync_objects="$1"
    _sync_inventory="$2"
    _sync_row_file="$3"
    printf '' >"$_sync_inventory"
    _sync_rows="$_sync_row_file.rows"
    mkdir "$_sync_rows"
    printf '' >"$_sync_row_file.map"
    _sync_number=0
    while IFS= read -r _sync_row; do
        [ -n "$_sync_row" ] || continue
        _sync_number=$((_sync_number + 1))
        _sync_id=$(printf '%s\n' "$_sync_row" | cut -f 1)
        printf '%s\n' "$_sync_row" >"$_sync_rows/$_sync_number"
        printf '%s\t%s\n' "$_sync_number" "$_sync_id" >>"$_sync_row_file.map"
    done <"$_sync_objects"
    if [ "$_sync_number" -gt 0 ]; then
        (cd "$_sync_rows" && cksum *) >"$_sync_row_file.sums"
        awk -F '\t' '
            NR == FNR { id[$1]=$2; next }
            { n=split($0, field, /[[:space:]]+/); print id[field[n]] "\t" field[1] "\t" field[2] }
        ' "$_sync_row_file.map" "$_sync_row_file.sums" >"$_sync_inventory"
    fi
    rm -rf "$_sync_rows"
    rm "$_sync_row_file.map" "$_sync_row_file.sums" 2>/dev/null || true
    LC_ALL=C sort -o "$_sync_inventory" "$_sync_inventory"
}
cut_inventory() {
    _sync_peer="$1"
    _sync_cut="$2"
    _sync_cut_id="$3"
    [ ! -e "$_sync_cut" ] || fail SYNC_CUT_EXISTS "$_sync_cut"
    mkdir -p "$_sync_cut"
    "$backend" export "$_sync_peer" >"$_sync_cut/objects.tsv"
    make_inventory "$_sync_cut/objects.tsv" "$_sync_cut/inventory.tsv" "$_sync_cut/row.tmp"
    rm "$_sync_cut/row.tmp" 2>/dev/null || true
    printf '%s\n' "$_sync_cut_id" >"$_sync_cut/cut-id"
    (CDPATH='' cd -- "$_sync_peer" && pwd) >"$_sync_cut/peer-path"
}
plan_sync() {
    _sync_sender_cut="$1"
    _sync_receiver_cut="$2"
    _sync_session="$3"
    _sync_sender="$4"
    _sync_receiver="$5"
    [ ! -e "$_sync_session" ] || fail SYNC_SESSION_EXISTS "$_sync_session"
    mkdir -p "$_sync_session"
    printf '' >"$_sync_session/manifest.tsv"
    printf '' >"$_sync_session/payload.tsv"
    printf '' >"$_sync_session/accepted.tsv"
    awk -F '\t' '
        FILENAME == ARGV[1] { receiver[$1]=$0; next }
        FILENAME == ARGV[2] { different[$1]=!(($1 in receiver) && receiver[$1]==$0); next }
        different[$1] { print }
    ' "$_sync_receiver_cut/objects.tsv" "$_sync_sender_cut/objects.tsv" "$_sync_sender_cut/inventory.tsv" \
        >"$_sync_session/manifest.tsv"
    awk -F '\t' '
        FILENAME == ARGV[1] { wanted[$1]=1; next }
        $1 in wanted { print }
    ' "$_sync_session/manifest.tsv" "$_sync_sender_cut/objects.tsv" \
        >"$_sync_session/payload.tsv"
    printf 'sender\t%s\nreceiver\t%s\nreceiver_path\t%s\ncut\t%s\n' \
        "$_sync_sender" "$_sync_receiver" "$(sed -n '1p' "$_sync_receiver_cut/peer-path")" \
        "$(sed -n '1p' "$_sync_sender_cut/cut-id")" \
        >"$_sync_session/meta.tsv"
    write_state "$_sync_session" planned
}
session_value() {
    awk -F '\t' -v key="$2" '$1 == key { print $2; exit }' "$1/meta.tsv"
}
status_sync() {
    _sync_session="$1"
    _sync_total=$(awk 'END { print NR + 0 }' "$_sync_session/manifest.tsv")
    _sync_accepted=$(awk 'END { print NR + 0 }' "$_sync_session/accepted.tsv")
    _sync_missing=$((_sync_total - _sync_accepted))
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$(sed -n '1p' "$_sync_session/state")" \
        "$(session_value "$_sync_session" sender)" \
        "$(session_value "$_sync_session" receiver)" \
        "$_sync_total" "$_sync_accepted" "$_sync_missing" \
        retention-trust-head-unclaimed
}

transfer_sync() {
    _sync_session="$1"
    _sync_receiver="$2"
    _sync_limit="$3"
    _sync_order="$4"
    _sync_receiver_path=$(CDPATH='' cd -- "$_sync_receiver" && pwd)
    [ "$_sync_receiver_path" = "$(session_value "$_sync_session" receiver_path)" ] ||
        fail SYNC_RECEIVER_MISBIND
    [ "$(sed -n '1p' "$_sync_session/state")" != failed ] || fail SYNC_SESSION_FAILED
    case "$_sync_order" in normal|reverse) ;; *) fail SYNC_ORDER_INVALID "$_sync_order" ;; esac
    case "$_sync_limit" in all) _sync_limit=2147483647 ;; *[!0-9]*|'') fail SYNC_LIMIT_INVALID ;; esac
    _sync_work="$_sync_session/work.$$"
    mkdir "$_sync_work"
    trap 'rm -rf "$_sync_work"' EXIT HUP INT TERM
    cut -f 1 "$_sync_session/manifest.tsv" >"$_sync_work/all.ids"
    if [ -s "$_sync_session/accepted.tsv" ]; then
        grep -Fvx -f "$_sync_session/accepted.tsv" "$_sync_work/all.ids" >"$_sync_work/pending.ids" || true
    else
        cp "$_sync_work/all.ids" "$_sync_work/pending.ids"
    fi
    if [ "$_sync_order" = reverse ]; then
        LC_ALL=C sort -r "$_sync_work/pending.ids" >"$_sync_work/ordered.ids"
    else
        LC_ALL=C sort "$_sync_work/pending.ids" >"$_sync_work/ordered.ids"
    fi
    awk -v limit="$_sync_limit" 'NR <= limit { print }' "$_sync_work/ordered.ids" \
        >"$_sync_work/selected.ids"
    awk -F '\t' '
        FILENAME == ARGV[1] { wanted[$1]=1; next }
        $1 in wanted { print }
    ' "$_sync_work/selected.ids" "$_sync_session/payload.tsv" >"$_sync_work/selected.tsv"
    if [ -s "$_sync_work/selected.tsv" ]; then
        make_inventory "$_sync_work/selected.tsv" "$_sync_work/selected.inventory" \
            "$_sync_work/checksum"
        awk -F '\t' '
            FILENAME == ARGV[1] { wanted[$1]=1; next }
            $1 in wanted { print }
        ' "$_sync_work/selected.ids" "$_sync_session/manifest.tsv" \
            >"$_sync_work/expected.inventory"
        cmp "$_sync_work/expected.inventory" "$_sync_work/selected.inventory" ||
            fail SYNC_PAYLOAD_MISMATCH
        "$backend" export "$_sync_receiver" >"$_sync_work/current.tsv"
        awk -F '\t' -v collision="$_sync_work/collision.id" \
            -v mutant="${E140_MUTANT:-none}" '
            FILENAME == ARGV[1] { current[$1]=$0; next }
            FILENAME == ARGV[2] { offered[$1]=$0; next }
            {
                if (($1 in current) && current[$1] != offered[$1]) {
                    if (mutant == "RV21") {
                        print $1
                        next
                    }
                    print $1 > collision
                    exit
                }
                print $1
            }
        ' "$_sync_work/current.tsv" "$_sync_session/payload.tsv" \
            "$_sync_work/selected.ids" >"$_sync_work/prefix.ids"
        awk -F '\t' '
            FILENAME == ARGV[1] { wanted[$1]=1; next }
            $1 in wanted { print }
        ' "$_sync_work/prefix.ids" "$_sync_session/payload.tsv" >"$_sync_work/prefix.tsv"
        if [ -s "$_sync_work/prefix.tsv" ]; then
            if "$backend" ingest "$_sync_receiver" "$_sync_work/prefix.tsv" \
                >"$_sync_work/ingest.out" 2>"$_sync_work/ingest.err"; then
                sed -n 'p' "$_sync_work/prefix.ids" >>"$_sync_session/accepted.tsv"
                LC_ALL=C sort -u -o "$_sync_session/accepted.tsv" "$_sync_session/accepted.tsv"
            else
                sed -n '1p' "$_sync_work/ingest.err" >&2
                exit 1
            fi
        fi
        if [ -s "$_sync_work/collision.id" ]; then
            write_state "$_sync_session" failed
            fail SYNC_OBJECT_ID_VARIANT "$(sed -n '1p' "$_sync_work/collision.id")"
        fi
    fi
    _sync_total=$(awk 'END { print NR + 0 }' "$_sync_session/manifest.tsv")
    _sync_accepted=$(awk 'END { print NR + 0 }' "$_sync_session/accepted.tsv")
    if [ "$_sync_total" -eq "$_sync_accepted" ]; then
        write_state "$_sync_session" complete
    else
        write_state "$_sync_session" incomplete
    fi
    rm -rf "$_sync_work"
    trap - EXIT HUP INT TERM
}

case "${1:-}" in
    cut) [ "$#" -eq 4 ] || fail SYNC_USAGE cut; cut_inventory "$2" "$3" "$4" ;;
    plan) [ "$#" -eq 6 ] || fail SYNC_USAGE plan; plan_sync "$2" "$3" "$4" "$5" "$6" ;;
    transfer) [ "$#" -eq 5 ] || fail SYNC_USAGE transfer; transfer_sync "$2" "$3" "$4" "$5" ;;
    status) [ "$#" -eq 2 ] || fail SYNC_USAGE status; status_sync "$2" ;;
    *) fail SYNC_USAGE 'cut|plan|transfer|status' ;;
esac
