#!/bin/sh
# Read-only comparison of selected actual records, independent from TLAPS.
set -eu
export LC_ALL=C
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
base=$here/../core-reference-semantics-preparation/cycle-01/p4/ops/qualification/batch-14/captures/p4-reproduction14-20261005-01
cd "$base"
sha256sum -c - <<'PINS'
57636b34e6c8c7d5999c00c2bfdf35990fe6da08e4225389bc803735f0b8466f  H-complete-pair/tlc.stdout
10076f82ca4a3536737b3cae869e31e07b82efd85d50a9c56e60dad15cfe9f37  M-global-D/tlc.stdout
PINS
record() {
  # Slicing stops at the next distinct variable. Nested resultInput.* fields
  # have different indentation and are not selected by the field checks.
  awk -v state="$2" -v slot="$3" '
    /^State [0-9]+:/ {selected=($2 == (state ":")); active=0}
    /^\/\\ / {active=selected && ($2 == slot)}
    active {print}
  ' "$1"
}
stdout_field() {
  awk '/^  stdout \|->$/ {getline;print; n++} END {if(n != 1) exit 1}'
}
field_block() {
  awk -v name="$1" '/^  [[:alnum:]]+ \|->/ {on=($1==name); if(on)n++}
     on {print} END {if(n != 1)exit 1}'
}
healthy() {
  trace=$(record H-complete-pair/tlc.stdout 14 "$1")
  for field in 'phase |-> "done"' '  localMissingMembers |-> {},' \
       '  borrowedIds |-> NoRecord,' '  resultPresent |-> TRUE,' '  status |-> 0,'; do
    printf '%s\n' "$trace" | grep -F "$field" >/dev/null
  done
  printf '%s\n' "$trace" | stdout_field
}
d=$(healthy dFirstAttempt)
e=$(healthy eFirstAttempt)
dr=$(record H-complete-pair/tlc.stdout 14 dFirstAttempt)
er=$(record H-complete-pair/tlc.stdout 14 eFirstAttempt)
for f in localAtResolveRows appliedClaim; do
  dt=$(printf '%s\n' "$dr" | field_block "$f")
  et=$(printf '%s\n' "$er" | field_block "$f")
  test "$dt" = "$et"
  test -n "$dt"
done
dreq=$(printf '%s\n' "$dr" | field_block request)
ereq=$(printf '%s\n' "$er" | field_block request)
test "$dreq" != "$ereq"
dsem=$(printf '%s\n' "$dreq" | sed -E '/^        (peer|slot) \|-> /d')
esem=$(printf '%s\n' "$ereq" | sed -E '/^        (peer|slot) \|-> /d')
test "$dsem" = "$esem"
test -n "$dsem"
mutant=$(record M-global-D/tlc.stdout 7 dFirstAttempt)
test "$d" = "$e"
test "$d" = "$(printf '%s\n' "$mutant" | stdout_field)"
test "$d" = '      "compatible\tdef-compatible\t0\tcompatible\nconflict-unique-login\tdef-unique\tu-d,u-e\tconflict\n",'
for field in 'phase |-> "done"' '  localMissingMembers |-> {"u-e"},' \
     '  borrowedIds |-> {"u-e"},' '  resultPresent |-> TRUE,' '  status |-> 0,'; do
  printf '%s\n' "$mutant" | grep -F "$field" >/dev/null
done
grep -Fx 'Error: Invariant DoneRequiresCompleteLocalResolve is violated.' M-global-D/tlc.stdout >/dev/null
printf '%s\n' 'PASS: S14 D1/E1 full frozen inventories, semantic request minus peer/slot, and applied claims agree.' \
  'PASS: S14 D1 and E1 have ordinary equal stdout and no missing/borrowed members.' \
  'PASS: S7 M-global-D D1 has exactly that stdout, with u-e missing locally and borrowed; local completeness was violated.'
