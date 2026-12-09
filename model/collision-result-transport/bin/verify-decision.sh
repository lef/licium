#!/bin/sh
# Tier: 3
# Role: independent six-criterion model decision
# SPEC: model/PLAN-E178-E185.md
set -eu
[ "$#" -eq 4 ] || exit 64
posix=$1
sqlite=$2
posix_convergence=$3
sqlite_convergence=$4
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/licium-e185-decision.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
parity=0
if cmp -s "$posix/model-comparison.tsv" "$sqlite/model-comparison.tsv" && cmp -s "$posix/headset.tsv" "$sqlite/headset.tsv" && cmp -s "$posix/history.tsv" "$sqlite/history.tsv" && cmp -s "$posix_convergence" "$sqlite_convergence"; then parity=1; fi
untrusted=$(awk -F '\t' 'NR>1&&$5!=0{bad=1}END{print bad?0:1}' "$posix/headset.tsv")
awk -F '\t' 'NR>1{print $1"\t"$5}' "$posix_convergence" >"$work/arrival.tsv"
awk -F '\t' -v parity="$parity" -v untrusted="$untrusted" 'BEGIN{OFS="\t"}FNR==NR{arrival[$1]=($2==1);next}FNR==1{print "model","information_preserved","arrival_order_independent","historical_replay","untrusted_noninterference","backend_parity","no_mandatory_entry_id","criteria_passed","decision";next}{information=($7==0);history=($6=="REPLAYABLE");noid=($8==0);passed=information+arrival[$1]+history+untrusted+parity+noid;print $1,information,arrival[$1],history,untrusted,parity,noid,passed,(passed==6?"design-candidate":"not-adopted")}' "$work/arrival.tsv" "$posix/model-comparison.tsv" >"$work/decision.tsv"
"$c/bin/assert.sh" "$c/expected/decision.tsv" "$work/decision.tsv"
printf '%s\n' 'E185_MODEL_DECISION_VALID criteria=6'
