#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit
work=$(mktemp -d /tmp/licium-e177.XXXXXX)
trap 'rm -rf "$work"' EXIT HUP INT TERM
report=$work/mutation-markers.tsv
printf 'mutation_id\tmarker\n' >"$report"

"$c/bin/decision-kernel.sh" none "$work/normal" >/dev/null
tab=$(printf '\t')
while IFS="$tab" read -r id _registry_fault _registry_marker; do
  [ "$id" = mutation_id ] && continue
  [ -n "$id" ] || continue
  mutant=$work/$id
  "$c/bin/decision-kernel.sh" "$id" "$mutant" >/dev/null

  case $id in
    SC01)
      awk -F '\t' '$1=="CX01"&&$5=="a>c"{ok=1} END{exit !ok}' "$work/normal/composition-counterexamples.tsv"
      awk -F '\t' '$1=="CX01"&&$5=="-"{ok=1} END{exit !ok}' "$mutant/composition-counterexamples.tsv"
      changed='composition-counterexamples.tsv'; marker=E177_SC01_RESULT_UNION_SUBSTITUTED
      ;;
    SC02)
      awk -F '\t' 'NR>1&&$2=="rejected"&&$4==$5{n++} END{exit !(n==2)}' "$work/normal/object-merge.tsv"
      awk -F '\t' '$1=="OM01"&&$2=="compatible"&&$3=="LWW_APPLIED"&&$4!=$5{a=1} $1=="OM02"&&$2=="compatible"&&$3=="LWW_APPLIED"&&$4!=$5{b=1} END{exit !(a&&b)}' "$mutant/object-merge.tsv"
      changed='object-merge.tsv'; marker=E177_SC02_OBJECT_LWW
      ;;
    SC03)
      awk -F '\t' '$1=="merge-root-stored"&&$3==2&&$4=="root-left,root-right"{ok=1} END{exit !ok}' "$work/normal/root-head-boundary.tsv"
      awk -F '\t' '$1=="merge-root-stored"&&$3==1&&$4=="root-merge"{ok=1} END{exit !ok}' "$mutant/root-head-boundary.tsv"
      changed='root-head-boundary.tsv'; marker=E177_SC03_IMPLICIT_HEAD_REDUCTION
      ;;
    SC04)
      awk -F '\t' 'NR>1&&$2!=$3{exit 1} END{exit !(NR==4)}' "$work/normal/parent-store.tsv"
      awk -F '\t' '$1=="parent-result-a"&&$2=="a>b"&&$3=="a>b;b>c;c>a"{bad=1} NR>1&&$1!="parent-result-a"&&$2!=$3{exit 1} END{exit !bad}' "$mutant/parent-store.tsv"
      changed='parent-store.tsv'; marker=E177_SC04_PARENT_OVERWRITE
      ;;
    SC05)
      awk -F '\t' 'NR>1{k=$1 SUBSEP $2;if(seen[k]++)exit 1;n++} END{exit !(n==11)}' "$work/normal/provenance.tsv"
      awk -F '\t' 'NR>1{if(seen[$3]++)exit 1;n++} END{exit !(n==3)}' "$mutant/provenance.tsv"
      changed='provenance.tsv'; marker=E177_SC05_PROVENANCE_COLLAPSE
      ;;
    SC06)
      awk -F '\t' '$1=="PIN05"&&$2=="incompatible"&&$3==0&&$4==0{ok=1} END{exit !ok}' "$work/normal/receipt-decisions.tsv"
      awk -F '\t' '$1=="PIN05"&&$2=="compatible"&&$3==1&&$4==1{ok=1} END{exit !ok}' "$mutant/receipt-decisions.tsv"
      changed='receipt-decisions.tsv'; marker=E177_SC06_WRONG_RECEIPT_CLOSURE
      ;;
    SC07)
      awk -F '\t' '$1=="CX05"&&$5=="-"{ok=1} END{exit !ok}' "$work/normal/composition-counterexamples.tsv"
      awk -F '\t' '$1=="CX05"&&$5=="relationship:guardian;role:admin"{ok=1} END{exit !ok}' "$mutant/composition-counterexamples.tsv"
      changed='composition-counterexamples.tsv'; marker=E177_SC07_CONTEXT_UNION
      ;;
    SC08)
      awk -F '\t' '$1=="AR01"&&$2=="ARCHIVE_CLOSURE_MISMATCH"&&$5==0{ok=1} END{exit !ok}' "$work/normal/archive-replay.tsv"
      awk -F '\t' '$1=="AR01"&&$2=="COMPLETE"&&$3==3&&$4==1&&$5==1{ok=1} END{exit !ok}' "$mutant/archive-replay.tsv"
      [ "$(awk 'NR>1{n++} END{print n+0}' "$work/normal/historical-view.tsv")" -eq 0 ]
      awk -F '\t' '$1=="AR01"&&$2=="current>decoy"&&$3=="current-decoy"{ok=1} END{exit !ok}' "$mutant/historical-view.tsv"
      changed='archive-replay.tsv historical-view.tsv'; marker=E177_SC08_CURRENT_FOR_HISTORY
      ;;
    *) printf 'E177_UNKNOWN_MUTATION id=%s\n' "$id" >&2; exit 1 ;;
  esac

  for artifact in object-merge.tsv root-head-boundary.tsv composition-counterexamples.tsv receipt-decisions.tsv parent-store.tsv provenance.tsv archive-replay.tsv historical-view.tsv; do
    case " $changed " in
      *" $artifact "*) ! cmp -s "$work/normal/$artifact" "$mutant/$artifact" ;;
      *) cmp -s "$work/normal/$artifact" "$mutant/$artifact" ;;
    esac
  done
  printf '%s\t%s\n' "$id" "$marker" >>"$report"
done <"$c/fixtures/mutations.tsv"
printf '\n' >>"$report"

. "$c/bin/assert.sh"
assert_file "$c/expected/mutation-markers.tsv" "$report" mutation-markers.tsv
printf 'E170_E177_MUTATIONS_VALID mutations=8 decision_paths=7\n'
