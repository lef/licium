#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: preserve independent writes across partition and converge after rejoin
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
work=$1 report=$2; mkdir -p "$work/peers"
for spec in 'A sqlite a.tsv' 'B flatfile b.tsv' 'C sqlite c.tsv' 'D flatfile d.tsv' 'E sqlite e.tsv' 'F flatfile f.tsv'; do
    set -- $spec; init_peer "$work/peers/$1" "$2"; "$backend" ingest "$work/peers/$1" "$root/fixtures/$3"
done
round=1
while [ "$round" -le 3 ]; do
    sync_once "$work" "ab-$round" A B all normal; sync_once "$work" "bc-$round" B C all reverse
    sync_once "$work" "de-$round" D E all normal; sync_once "$work" "ed-$round" E D all reverse
    round=$((round + 1))
done
for local in 'A fa' 'B fb' 'C fc' 'D fd' 'E fe' 'F ff'; do
    set -- $local
    "$backend" export "$work/peers/$1" | cut -f1 | grep -Fx -q "$2"
done
if "$backend" export "$work/peers/A" | cmp - "$work/peers/F/state.tsv" >/dev/null 2>&1; then exit 1; fi
printf 'asymmetric-cut\tpartitioned\tnot-required\n' >"$report"
printf 'independent-write\tpartitioned\tpreserved\n' >>"$report"
round=1
while [ "$round" -le 7 ]; do
    for edge in 'A B' 'B C' 'C D' 'D E' 'E F' 'F A'; do set -- $edge; sync_once "$work" "join-$round-$1-$2" "$1" "$2" all normal; done
    round=$((round + 1))
done
assert_equal_inventory "$work"
printf 'late-peer\trejoined\tconverged\n' >>"$report"
printf 'partitioned-clusters\trejoined\tconverged\n' >>"$report"
