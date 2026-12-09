#!/bin/sh
set -eu

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd)
c=$repo/model/semantic-composition-audit
tmp=$(mktemp /tmp/licium-e170-audit.XXXXXX)
trap 'rm -f "$tmp"' EXIT HUP INT TERM
printf 'claim_id\tdisposition\tclosure\n' >"$tmp"

check_literal_and_object_collision() {
  awk -F '\t' '$3=="literal"&&$4=="y"{l=1}$3=="ref"&&$4=="y"{r=1}END{exit !(l&&r)}' "$repo/model/experiments/e2-literal-ref/expected-typed-values.tsv" &&
  awk -F '\t' '$1=="object-a"&&$2=="encoding-v1"&&$3=="encoding-v2"&&$4=="id-representation-mismatch"{ok=1}END{exit !ok}' "$repo/model/experiments/e28-immutable-put-contract/expected-collision-diagnostics.tsv" &&
  awk -F '\t' '$1=="OM01"&&$2=="rejected"&&$3=="OBJECT_IDENTITY_COLLISION"&&$4==$5&&$6==0{ok=1}END{exit !ok}' "$c/expected/object-merge.tsv"
}

check_shared_decision_path() {
  awk -F '\t' 'NR>1{$3==0&&$4==0&&$2!=""?n++:bad++}END{exit !(n==3&&bad==0)}' "$repo/model/cross-product-semantic-coherence/expected/head-consumption-controls.tsv" &&
  awk -F '\t' 'END{exit !(NR==1)}' "$repo/model/cross-product-semantic-coherence/expected/head-control-artifacts.tsv" &&
  grep -Fq '| One actual request／eligibility path | closed.' "$repo/model/reviews/e165-e169-final-implementation-review.md"
}

check_local_binding() {
  awk -F '\t' '$1=="Q02"&&$2=="local-only"&&$3=="RECEIPT_NOT_AVAILABLE"{a=1}$1=="Q02"&&$2=="synchronized"&&$3=="eligible"{b=1}$1=="Q22"&&$3=="ACCEPTED_BINDING_MISSING"{c++}END{exit !(a&&b&&c==2)}' "$repo/model/receipt-six-peer-convergence/expected/eligibility.tsv" &&
  awk -F '\t' 'NR>1&&NF{n++;if($4!=0)exit 1}END{exit !(n==8)}' "$repo/model/receipt-six-peer-convergence/expected/local-boundaries.tsv"
}

check_occurrence_provenance() {
  awk -F '\t' '$1=="combined-evidence"&&$2=="occurrences"&&$3=="two"{o=1}$1=="combined-view"&&$2=="semantic-associations"&&$3=="one"{s=1}END{exit !(o&&s)}' "$repo/model/protocol-neutral-evidence/expected/e121-convergence.tsv" &&
  awk -F '\t' 'NR==2&&$4==1&&$5==2&&$6==2{ok=1}END{exit !ok}' "$repo/model/public-candidate-semantics/expected/e162-evidence.tsv"
}

check_explicit_producer_binding() {
  awk -F '\t' 'NR>1{producer[$4]=1;binding[$3]=1;occ[$2]=1;n++}END{for(k in producer)p++;for(k in binding)b++;for(k in occ)o++;exit !(n==2&&p==2&&b==2&&o==2)}' "$repo/model/public-candidate-semantics/fixtures/e162-capstone-mapping-policy.tsv" &&
  awk -F '\t' '$1=="collapse-binding"&&$2==2&&$3==1&&$8=="binding-ref-count-1"{a=1}$1=="collapse-producer"&&$2==1&&$3==2&&$8=="producer-identity-count-1"{b=1}END{exit !(a&&b)}' "$repo/model/public-candidate-semantics/expected/e162-connected-mapping-controls.tsv"
}

check_finite_surface_inventory() {
  awk -F '\t' 'NR>1{n++;if($2=="accepted")accepted++;if($5!=0)exit 1}END{exit !(n==6&&accepted==3)}' "$repo/model/public-candidate-semantics/expected/e159-context-controls.tsv" &&
  ! grep -Fq 'SECRET-E159' "$repo/model/public-candidate-semantics/expected/e159-identities.tsv" &&
  grep -Fq 'SECRET-E159' "$repo/model/public-candidate-semantics/fixtures/e159-values.tsv" &&
  awk -F '\t' '$1=="MV01"&&$2=="E164_MV01_KILLED"&&$3=="ctx-soc/private-note/SECRET-E159"{ok=1}END{exit !ok}' "$repo/model/public-candidate-semantics/expected/e164-mutation-markers.tsv"
}

tab=$(printf '\t')
while IFS="$tab" read -r id claim source target operator law counter severity authority evidence detector disposition closure; do
  [ "$id" = claim_id ] && continue
  [ -n "$id" ] || continue
  [ -f "$repo/$authority" ] || { printf 'E177_AUDIT_AUTHORITY_MISSING id=%s\n' "$id" >&2; exit 1; }
  [ -f "$repo/$evidence" ] || { printf 'E177_AUDIT_EVIDENCE_MISSING id=%s\n' "$id" >&2; exit 1; }
  [ -n "$claim$source$target$operator$law$counter$severity$detector$disposition$closure" ] || exit 1
  case $severity:$disposition in
    high:SUPPORTED|high:BOUNDED|high:MODEL_CORRECTION_REQUIRED|high:CLAIM_DOWNGRADE_REQUIRED|medium:SUPPORTED|medium:BOUNDED|medium:MODEL_CORRECTION_REQUIRED|medium:CLAIM_DOWNGRADE_REQUIRED) : ;;
    *) printf 'E177_AUDIT_NONTERMINAL id=%s\n' "$id" >&2; exit 1 ;;
  esac
  case $detector in
    operator-mismatch-count)
      awk -F '\t' '$1=="composition"&&$2==4096&&$3==2360&&$4==262144&&$5==185436{ok=1}END{exit !ok}' "$repo/$evidence"
      ;;
    post-merge-conflict)
      awk -F '\t' '$1=="CX04"&&$2=="complete"&&$3=="conflict"&&$5=="UNIQUE_COLOR_CONFLICT"{ok=1}END{exit !ok}' "$repo/$evidence"
      ;;
    literal-ref-and-object-collision) check_literal_and_object_collision ;;
    shared-decision-path-review) check_shared_decision_path ;;
    local-binding-control) check_local_binding ;;
    current-used-zero)
      awk -F '\t' 'NR>1{n++;if($5!=0)exit 1;if($2=="COMPLETE")complete++;if($2=="ARCHIVE_CLOSURE_MISMATCH")mismatch++}END{exit !(n==8&&complete==1&&mismatch==7)}' "$repo/$evidence"
      ;;
    occurrence-provenance-count) check_occurrence_provenance ;;
    head-vs-conflict-separation)
      awk -F '\t' '$1=="merge-publication-accepted"&&$2==3&&$3==1&&$4=="root-merge"{ok=1}END{exit !ok}' "$repo/$evidence" &&
      awk -F '\t' '$1=="CX04"&&$3=="conflict"{ok=1}END{exit !ok}' "$c/expected/composition-counterexamples.tsv"
      ;;
    closure-role-deletion)
      awk -F '\t' '$1=="AR00"&&$2=="COMPLETE"&&$3==3&&$4==1&&$5==0{complete=1} NR>1&&$2=="ARCHIVE_CLOSURE_MISMATCH"&&$3==0&&$4==0&&$5==0{missing++}END{exit !(complete&&missing==7)}' "$repo/$evidence"
      ;;
    explicit-producer-binding) check_explicit_producer_binding ;;
    finite-surface-inventory) check_finite_surface_inventory ;;
    semantic-vs-ancestry-count)
      awk -F '\t' 'NR>1{n++;if($2!=1||$3!=0||$4<3||$5<4)exit 1}END{exit !(n==3)}' "$repo/$evidence"
      ;;
    *) printf 'E177_AUDIT_UNKNOWN_DETECTOR id=%s detector=%s\n' "$id" "$detector" >&2; exit 1 ;;
  esac
  printf '%s\t%s\t%s\n' "$id" "$disposition" "$closure" >>"$tmp"
done <"$c/fixtures/audit-matrix.tsv"
printf '\n' >>"$tmp"

awk -F '\t' 'NR==1{next}NF!=4{exit 1}$3!="included"&&$3!="excluded"{exit 1}{n++}END{exit !(n==7)}' "$c/fixtures/audit-scope.tsv"
. "$c/bin/assert.sh"
assert_file "$c/expected/audit-dispositions.tsv" "$tmp" audit-dispositions.tsv
printf 'E170_E177_AUDIT_VALID claims=12 property_detectors=12 scope_rows=7\n'
