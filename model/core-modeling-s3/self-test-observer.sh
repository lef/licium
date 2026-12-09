#!/bin/sh
# shellcheck shell=sh
# Purpose: test concrete-state detection against retained traces and new near misses.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
out=${1:?fresh output directory required}
[ ! -e "$out" ] || exit 64
mkdir -p "$out"
source=$here/runs/mutant-latest-001/guard/command.log
old=$here/runs/witness-old-head-001/guard/command.log
sha256sum "$source" "$old" "$here/observe.awk" >"$out/source.sha256"
awk '1' "$source" >"$out/positive.log"
awk '/^\/\\ usedRoot = / {sub(/"R1"/, "\"R0\"")} {print}' "$source" >"$out/wrong-root.log"
awk '/^\/\\ view = / {sub(/Alice/, "Alicia")} {print}' "$old" >"$out/wrong-view.log"
awk '!/^State [0-9]+:/' "$source" >"$out/no-state.log"
printf 'case\texpected_exit\tactual_exit\n' >"$out/results.tsv"
for test in positive wrong-root wrong-view no-state; do
    expected=1
    [ "$test" != positive ] || expected=0
    name=mutant-latest
    [ "$test" != wrong-view ] || name=witness-old-head
    set +e
    awk -v case_name="$name" -v state_file="$out/$test.final-state.txt" \
        -f "$here/observe.awk" "$out/$test.log" >"$out/$test.observation.log"
    status=$?
    set -e
    printf '%s\t%s\t%s\n' "$test" "$expected" "$status" >>"$out/results.tsv"
    [ "$status" -eq "$expected" ] || exit 1
done
printf '%s\n' OBSERVER_SELF_TEST_COMPLETE
