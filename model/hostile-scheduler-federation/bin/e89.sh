#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: converge five strongly connected hostile topologies
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
base=$1 report=$2
mkdir -p "$base"; : >"$report"

edges() {
    case "$1" in
        line) printf '%s\n' 'A B' 'B A' 'B C' 'C B' 'C D' 'D C' 'D E' 'E D' 'E F' 'F E' ;;
        star) for _e_p in B C D E F; do printf 'A %s\n%s A\n' "$_e_p" "$_e_p"; done ;;
        tree) printf '%s\n' 'A B' 'B A' 'A C' 'C A' 'B D' 'D B' 'B E' 'E B' 'C F' 'F C' ;;
        asymmetric-directed) printf '%s\n' 'A B' 'B C' 'C D' 'D E' 'E F' 'F A' 'A D' ;;
        partial-mesh) printf '%s\n' 'A B' 'B A' 'B C' 'C B' 'C D' 'D C' 'D E' 'E D' 'E F' 'F E' 'F A' 'A F' 'B E' 'E B' ;;
    esac
}
for topology in asymmetric-directed line partial-mesh star tree; do
    work="$base/$topology"; mkdir -p "$work/peers"
    for spec in 'A sqlite a.tsv' 'B flatfile b.tsv' 'C sqlite c.tsv' 'D flatfile d.tsv' 'E sqlite e.tsv' 'F flatfile f.tsv'; do
        set -- $spec; init_peer "$work/peers/$1" "$2"; "$backend" ingest "$work/peers/$1" "$root/fixtures/$3"
    done
    round=1
    while [ "$round" -le 7 ]; do
        while read -r from to; do sync_once "$work" "$topology-$round-$from-$to" "$from" "$to" all normal; done <<EOF
$(edges "$topology")
EOF
        round=$((round + 1))
    done
    assert_equal_inventory "$work"
    printf '%s\tfair-drain\tconverged\n' "$topology" >>"$report"
done
