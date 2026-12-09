#!/bin/sh
set -eu

[ "$#" -eq 1 ] || exit 2
evaluated=$1
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit
work=$(mktemp -d /tmp/licium-e170-decision.XXXXXX)
trap 'rm -rf "$work"' EXIT HUP INT TERM

"$c/bin/decision-kernel.sh" none "$work/normal" >/dev/null
. "$c/bin/assert.sh"
for name in object-merge.tsv root-head-boundary.tsv archive-replay.tsv composition-counterexamples.tsv; do
  assert_file "$evaluated/$name" "$work/normal/$name" "decision-path.$name"
done

awk -F '\t' 'BEGIN{OFS="\t";print "case_id","status","prepared_count","result_count"} NR>1{accepted=($2=="compatible");print $1,$2,accepted,accepted}' \
  "$evaluated/pin-compatibility.tsv" >"$work/receipt-decisions.tsv"
assert_file "$work/receipt-decisions.tsv" "$work/normal/receipt-decisions.tsv" decision-path.receipt-decisions.tsv

awk -F '\t' 'NR==1{next} $2!=$3{exit 1} {n++} END{exit !(n==3)}' "$work/normal/parent-store.tsv"
awk -F '\t' 'NR==FNR{if(NR>1)expected[$1 SUBSEP $2 SUBSEP $3]++;next} FNR>1{actual[$1 SUBSEP $2 SUBSEP $3]++;n++} END{for(k in expected)if(expected[k]!=actual[k])exit 1;for(k in actual)if(actual[k]!=expected[k])exit 1;exit !(n==11)}' \
  "$c/fixtures/history-provenance.tsv" "$work/normal/provenance.tsv"
printf 'E170_E177_DECISION_PATHS_VALID paths=7\n'
