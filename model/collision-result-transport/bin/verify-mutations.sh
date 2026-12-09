#!/bin/sh
# Tier: 3
# Role: decision-site mutation verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/licium-e185-mutations.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
"$c/bin/evaluate-posix.sh" "$work/normal" >/dev/null

run() {
  id=$1
  LICIUM_MUTATION=$id "$c/bin/evaluate-posix.sh" "$work/$id" >/dev/null
}
emit() { printf '%s\t%s\n' "$1" "$2" >>"$work/actual.tsv"; }
printf '%b\n' 'mutation_id\tmarker' >"$work/actual.tsv"

run CM01
awk -F '\t' '$1=="functional-object"&&$5==1{ok=1}END{exit !ok}' "$work/CM01/model-comparison.tsv"
emit CM01 LWW_KILLED
run CM02
awk -F '\t' '$1=="multivalue-substrate"&&$2==1&&$3==1{ok=1}END{exit !ok}' "$work/CM02/model-comparison.tsv"
emit CM02 CANDIDATE_DROP_KILLED
run CM03
awk -F '\t' '$1=="representation-identity"&&$4==1{ok=1}END{exit !ok}' "$work/CM03/taxonomy.tsv"
emit CM03 OCCURRENCE_COLLAPSE_KILLED
run CM04
awk -F '\t' '$1=="TX00"&&$3!=$4&&$5==1{ok=1}END{exit !ok}' "$work/CM04/atomicity.tsv"
emit CM04 PARTIAL_APPLY_KILLED
run CM05
awk -F '\t' '$1=="root-b"&&$3!=$4&&$5=="REPLAYED_WRONG_REPRESENTATION"{ok=1}END{exit !ok}' "$work/CM05/root-pins.tsv"
emit CM05 ID_ONLY_ROOT_KILLED
run CM06
awk -F '\t' '$1=="resolution-stored"&&$2==1&&$3=="root-resolution"{ok=1}END{exit !ok}' "$work/CM06/headset.tsv"
emit CM06 AUTOMATIC_HEAD_REDUCTION_KILLED
run CM07
awk -F '\t' '$1=="branch-plus-untrusted"&&$2==3&&$5==1{ok=1}END{exit !ok}' "$work/CM07/headset.tsv"
emit CM07 UNTRUSTED_INJECTION_KILLED
run CM08
awk -F '\t' '$1=="RT01"&&$2=="REUSED_UNCHECKED_DOMAIN_RESULT"&&$3==1{ok=1}END{exit !ok}' "$work/CM08/result-transport.tsv"
emit CM08 UNCHECKED_RESULT_KILLED
run CM09
awk -F '\t' '$1=="RT09"&&$2=="COPIED_FOREIGN_RESULT"&&$6==1{ok=1}END{exit !ok}' "$work/CM09/result-transport.tsv"
emit CM09 FOREIGN_COPY_KILLED
run CM10
awk -F '\t' '$1=="RT04"&&$2=="REUSED_WITHOUT_CONTEXT_PIN"&&$3==1{ok=1}END{exit !ok}' "$work/CM10/result-transport.tsv"
emit CM10 PIN_OMISSION_KILLED
run CM11
awk -F '\t' '$1=="OB03"&&$5==1&&$7==1{ok=1}END{exit !ok}' "$work/CM11/observations.tsv"
emit CM11 RECURSIVE_OBSERVATION_KILLED
run CM12
awk -F '\t' '$1=="after-resolution"&&$2==1&&$3==1&&$4==0{ok=1}END{exit !ok}' "$work/CM12/history.tsv"
emit CM12 HISTORY_DELETE_KILLED

awk 'NR>1' "$work/actual.tsv" | LC_ALL=C sort >"$work/body"
{ printf '%b\n' 'mutation_id\tmarker'; cat "$work/body"; } >"$work/report.tsv"
"$c/bin/assert.sh" "$c/expected/mutation-markers.tsv" "$work/report.tsv"
printf '%s\n' 'E185_MUTATIONS_VALID mutations=12'
