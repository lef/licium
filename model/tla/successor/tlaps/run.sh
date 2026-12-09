#!/bin/sh
set -eu
export PATH=/usr/bin:/bin LC_ALL=C
umask 077

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

[ "$#" -ge 1 ] && [ "$#" -le 2 ] ||
  fail 'usage: TLAPM=/absolute/path/bin/tlapm sh tlaps/run.sh NEW_OUTPUT_DIR [historical|successor]'
profile=${2-historical}
case $profile in
  historical) tool_lock=tool.sha256; expected_version=99030da ;;
  successor) tool_lock='tool-successor.sha256'; expected_version=922c3a2 ;;
  *) fail "unknown TLAPS profile: $profile" ;;
esac
case ${TLAPM:-} in
  /*/bin/tlapm) tool_root=$(CDPATH='' cd -P -- "${TLAPM%/bin/tlapm}" && pwd -P) ;;
  *) fail 'TLAPM must name an absolute distribution path ending in /bin/tlapm' ;;
esac
tool=$tool_root/bin/tlapm
[ -x "$tool" ] || fail "not executable: $tool"
here=$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd -P)
mkdir -- "$1"
out=$(CDPATH='' cd -P -- "$1" && pwd -P)
printf '%s\n' "$profile" >"$out/profile"

(cd "$here" && sha256sum -c source.sha256) >"$out/source-check.log" 2>&1 ||
  fail "source pin check failed: $out/source-check.log"
(cd "$tool_root" && sha256sum -c "$here/$tool_lock") >"$out/tool-check.log" 2>&1 ||
  fail "tool pin check failed: $out/tool-check.log"

# Audit the comparison input without using it as a proof module.
rc=0
(cd "$here" && diff -U0 --label P4Inputs.original --label P4Inputs.overlay \
  lineage/P4Inputs.original proofs/P4Inputs.tla) >"$out/computed-overlay.diff" 2>"$out/diff.stderr" || rc=$?
if [ "$rc" -ne 1 ] || ! cmp -s "$here/lineage/three-spans.diff" "$out/computed-overlay.diff"; then
  fail "checked overlay does not match the published three-span comparison: $out"
fi

scratch=$(mktemp -d "$out/.scratch.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir "$scratch/probe" "$scratch/probe/home" "$scratch/probe/tmp"
probe() (
  cd "$scratch/probe"
  env -i PATH=/usr/bin:/bin LC_ALL=C TZ=UTC HOME="$PWD/home" TMPDIR="$PWD/tmp" \
    timeout --kill-after=5s 15s "$tool" "$@"
)
probe --where >"$out/library-path" 2>"$out/library-path.stderr"
[ "$(cat "$out/library-path")" = "$tool_root/lib/tlapm/stdlib" ] ||
  fail "TLAPM selected a library outside its pinned distribution: $out/library-path"
probe --version >"$out/version" 2>"$out/version.stderr"
[ "$(cat "$out/version")" = "$expected_version" ] ||
  fail "unexpected TLAPM version for $profile: $out/version"
probe --config >"$out/config" 2>"$out/config.stderr"

printf 'module\tgenerated\tproved\texit\n' >"$out/results.tsv"
prove() (
  module=$1 generated=$2 proved=$3
  log=$out/$module
  work=$scratch/$module
  mkdir "$log" "$work" "$work/home" "$work/tmp"
  cp "$here"/proofs/*.tla "$work/"
  cd "$work"
  set -- --strict --threads 1 --nofp --timing --cache-dir .tlacache "$module.tla"
  printf '%s\n' "timeout --kill-after=5s 120s $tool $*" >"$log/command"
  date -u +%FT%TZ >"$log/start.utc"
  rc=0
  env -i PATH=/usr/bin:/bin LC_ALL=C TZ=UTC HOME="$PWD/home" TMPDIR="$PWD/tmp" \
    timeout --kill-after=5s 120s "$tool" "$@" >"$log/stdout" 2>"$log/stderr" || rc=$?
  printf '%s\n' "$rc" >"$log/exit"
  date -u +%FT%TZ >"$log/end.utc"
  if [ "$rc" -ne 0 ]; then
    printf '%s exited %s; raw logs: %s\n' "$module" "$rc" "$log" >&2
    exit "$rc"
  fi
  [ "$(awk '/^\(\* module .* total obligations \*\)$/ {print}' "$log/stdout")" = \
    "(* module \"$module\": $generated total obligations *)" ] ||
    fail "$module: unexpected generation summary; raw logs: $log"
  [ "$(awk '/^\[INFO\]: All .* obligations proved\.$/ {print}' "$log/stderr")" = \
    "[INFO]: All $proved obligations proved." ] ||
    fail "$module: unexpected strict proof summary; raw logs: $log"
  printf '%s\t%s\t%s\t%s\n' "$module" "$generated" "$proved" "$rc" >>"$out/results.tsv"
)

# Imported results are not substitutes for checking the prerequisite as a target.
prove P4LocalSuccess 218 217
prove P4Agreement 111 111
prove P4IndependentHistories 46 46
prove P4EffectiveCut 43 43
printf 'TLAPS: all four targets passed; logs and results: %s\n' "$out"
