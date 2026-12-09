#!/bin/sh
# Tier: 3
# Role: actual OIDC and signed M2M to local Result integration
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 0 ] || exit 64
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$c/../.." && pwd)
work=${TMPDIR:-/tmp}/licium-e184-integration.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"

sh "$repo/model/protocol-neutral-evidence/bin/run.sh" "$work/protocol"
cmp "$work/protocol/view-a.tsv" "$work/protocol/view-b.tsv"
cmp "$work/protocol/view-a.tsv" "$work/protocol/view-combined.tsv"
awk -F '\t' 'BEGIN{OFS="\t";print "evidence_id","semantic_id","value","occurrence_id","binding_ref","disposition","local_evaluation","copied_foreign_result","protocol_vocabulary"}{print $1,$2,$5,$6,$7,"FOREIGN_EVIDENCE_REEVALUATED",1,0,0}' "$work/protocol/evidence-combined.tsv" >"$work/protocol-result.tsv"
cp -R "$c/fixtures" "$work/fixtures"
semantic_id=$(awk -F '\t' 'NR==1{print $1}' "$work/protocol/view-combined.tsv")
value=$(awk -F '\t' 'NR==1{print $4}' "$work/protocol/view-combined.tsv")
[ "$semantic_id" = entity-lef ]
awk -F '\t' -v value="$value" 'BEGIN{OFS="\t"}NR==1{print;next}{$12=value;print}' "$c/fixtures/evaluation-source.tsv" >"$work/fixtures/evaluation-source.tsv"
LICIUM_FIXTURE_DIR=$work/fixtures "$c/bin/evaluate-posix.sh" "$work/local-evaluation" >/dev/null
awk -F '\t' '$1=="RT09"&&$2=="FOREIGN_RESULT_REEVALUATED"&&$3==0&&$4==1&&$5=="identity-view-lef"&&$6==0{ok=1}END{exit !ok}' "$work/local-evaluation/result-transport.tsv"
awk -F '\t' '$1=="RT00"&&$2=="REUSED_VERIFIED_RESULT"&&$3==1&&$4==0&&$5=="identity-view-lef"{ok=1}END{exit !ok}' "$work/local-evaluation/result-transport.tsv"
"$c/bin/assert.sh" "$c/expected/protocol-result.tsv" "$work/protocol-result.tsv"
[ "$(wc -l <"$work/protocol/evidence-combined.tsv" | tr -d ' ')" -eq 2 ]
[ "$(wc -l <"$work/protocol/view-combined.tsv" | tr -d ' ')" -eq 1 ]
if grep -Eiq 'oidc|jwt|jwks|pkce|saml|ed25519|signature|http://' "$work/protocol-result.tsv" "$work/protocol/view-combined.tsv"; then
  printf '%s\n' 'E184_PROTOCOL_VOCABULARY_LEAK' >&2
  exit 1
fi
printf '%s\n' 'E184_ACTUAL_PROTOCOL_RESULT_VALID producers=2 occurrences=2 transport_decisions=2 local_evaluations=2 copied_results=0 protocol_vocabulary=0'
