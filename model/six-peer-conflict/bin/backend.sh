#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/backend.md
# Description: provide one deterministic Object store over SQLite or flat files
# Globals: SQLITE3 may select the sqlite3 executable
# Arguments: init DIR KIND, ingest DIR BUNDLE, export DIR, or count DIR
# Outputs: exported Objects, counts, or stable failure identities
# Returns: zero on success and nonzero on invalid state or input
# State Effects: init and ingest atomically replace state inside the selected peer directory
# Idempotency: init on an empty path and exact Object replay are idempotent
set -eu

sqlite3_bin=${SQLITE3:-sqlite3}

fail() {
    printf '%s%s\n' "$1" "${2:+: $2}" >&2
    exit 1
}

backend_kind() {
    [ -f "$1/backend" ] || fail E74_BACKEND_STATE_MISSING "$1"
    sed -n '1p' "$1/backend"
}

init_backend() {
    _peer_dir="$1"
    _kind="$2"
    case "$_kind" in sqlite|flatfile) ;; *) fail E74_BACKEND_KIND_INVALID "$_kind" ;; esac
    if [ -e "$_peer_dir" ]; then
        [ -f "$_peer_dir/backend" ] && [ "$(backend_kind "$_peer_dir")" = "$_kind" ] ||
            fail E74_BACKEND_ALIAS "$_peer_dir"
        return 0
    fi
    mkdir -p "$_peer_dir"
    printf '%s\n' "$_kind" >"$_peer_dir/backend"
    case "$_kind" in
        sqlite)
            "$sqlite3_bin" -batch "$_peer_dir/state.sqlite" \
                'CREATE TABLE objects(object_id TEXT PRIMARY KEY, kind TEXT NOT NULL, subject TEXT NOT NULL, predicate TEXT NOT NULL, value TEXT NOT NULL, lineage TEXT NOT NULL, target TEXT NOT NULL, parents TEXT NOT NULL, members TEXT NOT NULL, rule TEXT NOT NULL);'
            ;;
        flatfile)
            printf '' >"$_peer_dir/state.tsv"
            ;;
    esac
}

export_backend() {
    _peer_dir="$1"
    case "$(backend_kind "$_peer_dir")" in
        sqlite)
            "$sqlite3_bin" -batch -noheader -tabs "$_peer_dir/state.sqlite" \
                'SELECT object_id,kind,subject,predicate,value,lineage,target,parents,members,rule FROM objects ORDER BY object_id;'
            ;;
        flatfile)
            LC_ALL=C sort "$_peer_dir/state.tsv"
            ;;
        *) fail E74_BACKEND_KIND_INVALID "$_peer_dir" ;;
    esac
}

validate_rows() {
    _rows="$1"
    awk -F '\t' '
        NF != 10 { print "E75_OBJECT_SHAPE_INVALID: line " NR > "/dev/stderr"; exit 1 }
        $1 == "" || $1 == "-" { print "E75_OBJECT_ID_INVALID: line " NR > "/dev/stderr"; exit 1 }
    ' "$_rows"
}

validate_id_identity() {
    _rows="$1"
    awk -F '\t' '
        {
            if (($1 in row) && row[$1] != $0) {
                print "E75_OBJECT_ID_COLLISION: " $1 > "/dev/stderr"
                exit 1
            }
            row[$1] = $0
        }
    ' "$_rows"
}

replace_backend() {
    _peer_dir="$1"
    _rows="$2"
    case "$(backend_kind "$_peer_dir")" in
        sqlite)
            _new_db="$_peer_dir/state.sqlite.new.$$"
            trap 'rm -f "$_new_db"' EXIT HUP INT TERM
            "$sqlite3_bin" -batch "$_new_db" \
                'CREATE TABLE objects(object_id TEXT PRIMARY KEY, kind TEXT NOT NULL, subject TEXT NOT NULL, predicate TEXT NOT NULL, value TEXT NOT NULL, lineage TEXT NOT NULL, target TEXT NOT NULL, parents TEXT NOT NULL, members TEXT NOT NULL, rule TEXT NOT NULL);'
            if [ -s "$_rows" ]; then
                "$sqlite3_bin" -batch "$_new_db" ".mode tabs" ".import $_rows objects"
            fi
            mv "$_new_db" "$_peer_dir/state.sqlite"
            trap - EXIT HUP INT TERM
            ;;
        flatfile)
            _new_file="$_peer_dir/state.tsv.new.$$"
            trap 'rm -f "$_new_file"' EXIT HUP INT TERM
            cp "$_rows" "$_new_file"
            mv "$_new_file" "$_peer_dir/state.tsv"
            trap - EXIT HUP INT TERM
            ;;
    esac
}

ingest_backend() {
    _peer_dir="$1"
    _bundle="$2"
    [ -f "$_bundle" ] || fail E75_BUNDLE_MISSING "$_bundle"
    _work="$_peer_dir/ingest.$$"
    mkdir "$_work"
    trap 'rm -rf "$_work"' EXIT HUP INT TERM
    export_backend "$_peer_dir" >"$_work/current.tsv"
    cp "$_bundle" "$_work/bundle.tsv"
    validate_rows "$_work/bundle.tsv"
    if [ "${E140_MUTANT:-none}" = RV21 ]; then
        awk -F '\t' '
            FILENAME == ARGV[1] { replacement[$1]=1; incoming[++n]=$0; next }
            !($1 in replacement) { print }
            END { for (i=1; i<=n; i++) print incoming[i] }
        ' "$_work/bundle.tsv" "$_work/current.tsv" | LC_ALL=C sort -u >"$_work/merged.tsv"
    else
        {
            sed -n 'p' "$_work/current.tsv"
            sed -n 'p' "$_work/bundle.tsv"
        } | LC_ALL=C sort -u >"$_work/merged.tsv"
    fi
    validate_id_identity "$_work/merged.tsv"
    replace_backend "$_peer_dir" "$_work/merged.tsv"
    rm -rf "$_work"
    trap - EXIT HUP INT TERM
}

case "${1:-}" in
    init) [ "$#" -eq 3 ] || fail E74_BACKEND_USAGE init; init_backend "$2" "$3" ;;
    ingest) [ "$#" -eq 3 ] || fail E74_BACKEND_USAGE ingest; ingest_backend "$2" "$3" ;;
    export) [ "$#" -eq 2 ] || fail E74_BACKEND_USAGE export; export_backend "$2" ;;
    count) [ "$#" -eq 2 ] || fail E74_BACKEND_USAGE count; export_backend "$2" | awk 'END { print NR + 0 }' ;;
    *) fail E74_BACKEND_USAGE 'init|ingest|export|count' ;;
esac
