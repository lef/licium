#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: reopen synchronized storage and replay explicitly pinned historical requests
# Globals: E140_MUTANT may select RV24 historical reinterpretation
# Arguments: baseline eligibility, physical-state root, and fresh restart work directory
# Outputs: deterministic restart and pinned-view observation TSV
# Returns: zero only when both evaluators reconstruct the same pinned results
# State Effects: creates reopened exports and temporary evaluator inputs under the work directory
# Idempotency: a fresh work directory yields the same normalized replay relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
eligibility=${1:?eligibility report required}
physical=${2:?physical root required}
work=${3:?work required}
mkdir -p "$work/reopened" "$work/restarted-empty"
backend="$root/../six-peer-conflict/bin/backend.sh"
for placement in local-only synchronized; do
  for peer in A B C D E F; do
    "$backend" export "$physical/$placement/$peer" >"$work/reopened/$placement-$peer.tsv"
    cmp "$physical/$placement/final-$peer.tsv" "$work/reopened/$placement-$peer.tsv"
  done
done
inventory="$work/reopened/synchronized-B.tsv"
{
  printf 'root_ref\tdefinition\n'
  awk -F '\t' '$2=="root"{
    value=$5
    if(value~/definitions=/){sub(/^.*definitions=/,"",value);n=split(value,a,/,/);for(i=1;i<=n;i++)print $1"\t"a[i]}
    else {sub(/^.*definition=/,"",value);print $1"\t"value}
  }' "$inventory"
} >"$work/root-definitions.tsv"
requests="$root/fixtures/requests.tsv"
contexts="$root/fixtures/request-contexts.tsv"
if [ "${E140_MUTANT:-none}" = RV24 ]; then
  awk -F '\t' 'BEGIN{OFS="\t"}NR==1{print;next}$1=="Q15"{$3="receipt-merge-b-v2";$4="def-merge"}1' "$requests" >"$work/mutated-requests.tsv"
  awk -F '\t' 'BEGIN{OFS="\t"}NR==1{print;next}$1=="Q15"{$2="r-merge"}1' "$contexts" >"$work/mutated-contexts.tsv"
  requests="$work/mutated-requests.tsv"
  contexts="$work/mutated-contexts.tsv"
fi
for executor in posix sqlite; do
  E140_RECEIPTS="$inventory" E140_ROOT_DEFINITIONS="$work/root-definitions.tsv" \
    E140_REQUESTS="$requests" E140_REQUEST_CONTEXTS="$contexts" \
    sh "$root/bin/eligibility-$executor.sh" >"$work/restarted-$executor.tsv"
  awk 'NF' "$work/restarted-$executor.tsv" >"$work/restarted-$executor.normalized"
done
cmp "$work/restarted-posix.normalized" "$work/restarted-sqlite.normalized"
[ ! -e "$work/restarted-empty/prepared.tsv" ]
lookup_before() { awk -F '\t' -v q="$1" '$1==q&&$2=="synchronized"{print $3;exit}' "$eligibility"; }
lookup_after() { awk -F '\t' -v q="$1" '$1==q&&$2=="synchronized"{print $3;exit}' "$work/restarted-posix.tsv"; }
definition_for() { awk -F '\t' -v q="$1" '$1==q{print $4;exit}' "$requests"; }
view_for() { result=$1 definition=$2; if [ "$result" = eligible ]; then printf 'view:%s' "$definition"; else printf none; fi; }
printf 'case\tbefore_result\tbefore_view\tcache_after_restart\tafter_result\tafter_view\n'
before=$(lookup_before Q13); after=$(lookup_after Q13); definition=$(definition_for Q13)
printf 'prepared-merge\t%s\t%s\tempty\tmiss-rebuild:%s\t%s\n' "$before" "$(view_for "$before" def-merge)" "$after" "$(view_for "$after" "$definition")"
printf 'prepared:Q13\t%s\n' "$after" >"$work/restarted-empty/prepared.tsv"
for spec in old-future-v1:Q27 new-future-v2:Q08 left:Q15 right:Q16 merge:Q13; do
  name=${spec%%:*}; q=${spec#*:}; before=$(lookup_before "$q"); after=$(lookup_after "$q"); definition=$(definition_for "$q")
  before_definition=$(awk -F '\t' -v request="$q" '$1==request{print $4;exit}' "$root/fixtures/requests.tsv")
  printf '%s\t%s\t%s\tempty\t%s\t%s\n' "$name" "$before" "$(view_for "$before" "$before_definition")" "$after" "$(view_for "$after" "$definition")"
done
printf '\n'
