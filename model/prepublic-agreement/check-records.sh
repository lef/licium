#!/bin/sh
# Portable, read-only verification of captured evidence; does not invoke TLAPS.
set -eu
export LC_ALL=C
cd "$(dirname -- "$0")"
cycle=../core-reference-semantics-preparation/cycle-01
for r in runs/*; do
  for f in command config end.utc exit lineage.sha256 ORACLE.md run.sh \
      source.sha256 start.utc stderr stdout tool.sha256 version; do test -f "$r/$f"; done
  (cd "$r/work" && sha256sum -c ../source.sha256 >/dev/null)
  cmp -s "$r/work/P4Candidate.tla" "$cycle/p4/P4Candidate.tla"
  cmp -s "$r/work/P4Inputs.tla" "$cycle/post-p4-pilot/proof/parametric/runs/param01/P4Inputs.tla"
  cmp -s "$r/work/P4LocalSuccess.tla" "$cycle/post-p4-safety/local/P4LocalSuccess.tla"
  grep -Eq '^timeout --kill-after=5s 120s [^ ]+/tlapm --strict --threads 1 --nofp --timing --cache-dir .tlacache P4[A-Za-z]+.tla$' "$r/command"
  grep -Fx 99030da "$r/version" >/dev/null
done
passed() {
  r=runs/$1
  test "$(cat "$r/exit")" = 0
  grep -Fx "[INFO]: All $3 obligations proved." "$r/stderr" >/dev/null
  cmp -s "$2.tla" "$r/work/$2.tla"
  printf 'PASS: %s -> %s (%s obligations)\n' "$1" "$2" "$3"
}
failed() {
  test "$(cat "runs/$1/exit")" = "$2"
  grep -F "$3" "runs/$1/stderr" >/dev/null
}
failed agreement01 10 '4/92 obligations failed.'
failed agreement02 10 '1/99 obligations failed.'
failed agreement03 3 'Unexpected end of (sub)proof'
failed agreement04 10 '1/103 obligations failed.'
failed independent01 10 '2/18 obligations failed.'
failed independent02 10 '1/26 obligations failed.'
passed agreement05 P4Agreement 108
passed independent03 P4IndependentHistories 46
passed effective01 P4EffectiveCut 43
cmp -s P4Agreement.tla runs/independent03/work/P4Agreement.tla
cmp -s P4Agreement.tla runs/effective01/work/P4Agreement.tla
cmp -s P4IndependentHistories.tla runs/effective01/work/P4IndependentHistories.tla
cmp -s "$cycle/post-p4-safety/local/P4LocalSuccess.tla" "$cycle/post-p4-safety/local/runs/resume07/P4LocalSuccess.tla"
test "$(cat "$cycle/post-p4-safety/local/runs/resume07/exit")" = 0
grep -Fx '[INFO]: All 204 obligations proved.' "$cycle/post-p4-safety/local/runs/resume07/stderr" >/dev/null
sh ./check-captures.sh
