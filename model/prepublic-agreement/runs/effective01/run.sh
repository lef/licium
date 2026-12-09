#!/bin/sh
set -eu
export PATH=/usr/bin:/bin LC_ALL=C
unset TLA_LIBRARY TLAPM_CACHE_DIR TLAPM_SMT_SOLVER
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
cycle=$here/../core-reference-semantics-preparation/cycle-01
tool=$HOME/.cache/tlaps-1.6.0-pre-aarch64-linux-gnu/tlapm/bin/tlapm
overlay=$cycle/post-p4-pilot/proof/parametric/runs/param01
model=$cycle/p4
label=${1:?fresh label}; module=${2:-P4Agreement}
case "$label:$module" in *[!A-Za-z0-9_:-]*) exit 2;; esac
mkdir -p "$here/runs"
out=$here/runs/$label
mkdir "$out" "$out/work"
w=$out/work
cp "$here/run.sh" "$here/ORACLE.md" "$out/"
cp "$model/P4Candidate.tla" "$overlay/P4Inputs.tla" "$cycle/post-p4-safety/local/P4LocalSuccess.tla" "$here/P4Agreement.tla" "$w/"
if test "$module" != P4Agreement; then cp "$here/$module.tla" "$w/"; fi
if test "$module" = P4EffectiveCut; then
  cp "$here/P4IndependentHistories.tla" "$w/"
  cp "$here/EFFECTIVE-ORACLE.md" "$out/"
fi
cd "$w"
sha256sum *.tla > ../source.sha256
sha256sum "$model/P4Inputs.tla" "$overlay/three-spans.diff" > ../lineage.sha256
sha256sum -c - <<PINS
9097fb9da3116ada758531097d7031eb840151032f97a24480ac1084d59ada53  P4Candidate.tla
47f15dc499e42e9c285976f144a9e460716fde5186347529e21d7815d4d36eab  P4Inputs.tla
b00abdefe35ec714e4c28b0f2d2951abc8e102ef6f0dbfde5626c3941fb2830f  P4LocalSuccess.tla
0d9e8f6380c4a3ecfa79851f911394a9c7df2687b152b9ae0d38d23f71448182  $model/P4Inputs.tla
8a6f5e6dad79f8d9d2447c04714d6deedb5ec896634b27e90dd7486f4df72c8d  $overlay/three-spans.diff
PINS
stdlib=$("$tool" --where)
backends=$stdlib/../backends/bin
sha256sum "$tool" "$backends/z3" "$backends/ls4" "$backends/ptl_to_trp" "$stdlib/TLAPS.tla" > ../tool.sha256
"$tool" --version > ../version 2>&1
"$tool" --config > ../config 2>&1
set -- --strict --threads 1 --nofp --timing --cache-dir .tlacache "$module.tla"
printf '%s\n' "timeout --kill-after=5s 120s $tool $*" > ../command
date -u +%FT%TZ > ../start.utc
rc=0
timeout --kill-after=5s 120s "$tool" "$@" > ../stdout 2> ../stderr || rc=$?
printf '%s\n' "$rc" > ../exit
date -u +%FT%TZ > ../end.utc
# Raw runner snapshot, untouched proof sources and stdout/stderr are retained.
test "$rc" = 0 || exit "$rc"
grep -Eq '^\[INFO\]: All [1-9][0-9]* obligations proved\.$' ../stderr
