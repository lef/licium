#!/bin/sh
# Requires separate owner release after the competing workloads drain.
set -eu
umask 077
export LC_ALL=C

die() { echo "$1" >&2; exit "$2"; }
[ "$#" -eq 5 ] && [ "$1" = --released-and-drained ] ||
  die 'usage: sh run-indexed-once.sh --released-and-drained MODULE {exact|opaque-three} TOOL_DIR FRESH_CAPTURE_DIR' 2
module=$2
dialect=$3
case "$module" in P4LocalSuccessN|P4RecordedOutputsN|P4SameHistoryAgreementN|P4IndependentAgreementN) ;; *) die 'unknown module' 2 ;; esac
case "$dialect" in exact|opaque-three) ;; *) die 'unknown dialect' 2 ;; esac
d=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
base=$(cd "$d/.." && pwd -P)
repo=$(cd "$base/../.." && pwd -P)
tool=$(cd "$4" && pwd -P)
out=$5
case "$out" in /*) ;; *) out=$PWD/$out ;; esac
pin_path=publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/tool-successor.sha256
proof_path=${d#"$repo/"}
pins=$repo/$pin_path

pressure_low() {
  awk '/^MemAvailable:/ {ok=($2 >= 2560000)} END {exit !ok}' /proc/meminfo &&
  awk '/^full / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); ok=(a<1 && b<2)} END {exit !ok}' /proc/pressure/memory &&
  awk '/^some / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); ok=(a<10 && b<10)} END {exit !ok}' /proc/pressure/cpu
}
resources() {
  sed -n '/^MemAvailable:/p' /proc/meminfo
  for name in cpu memory; do
    printf '%s\n' "/proc/pressure/$name"
    cat "/proc/pressure/$name"
  done
}

[ ! -e "$out" ] && [ ! -L "$out" ] || die 'capture already exists' 73
pressure_low || die 'host pressure high at first sample' 75
sleep 30
pressure_low || die 'host pressure high at second sample' 75
mkdir -- "$out" || die 'capture directory could not be claimed' 73
printf '%s\n' 'operator supplied --released-and-drained; isolation is not machine-verifiable' > "$out/admission"
(cd "$tool" && sha256sum -c "$pins") > "$out/tool-check"
(cd "$repo" && sha256sum "$pin_path" "$proof_path/base.sha256" \
  "$proof_path/run-indexed-once.sh") > "$out/runner-and-pins.sha256"

work=$(mktemp -d)
trap 'rm -rf -- "$work"' 0
mkdir "$work/source" "$work/stage"
cp "$base/P4InputsN.tla" "$base/P4CandidateN.tla" "$base/P4StatementsN.tla" "$work/source"
(cd "$work/source" && sha256sum -c "$d/base.sha256") > "$out/base-check"
cp "$work/source/"*.tla "$work/stage"
cp "$d/P4LocalSuccessN.tla" "$d/P4RecordedOutputsN.tla" "$work/stage"
case "$module" in
  P4SameHistoryAgreementN|P4IndependentAgreementN)
    cp "$base/agreements-proof/P4SameHistoryAgreementN.tla" "$work/stage" ;;
esac
if [ "$module" = P4IndependentAgreementN ]; then
  cp "$base/agreements-proof/P4IndependentAgreementN.tla" "$work/stage"
fi

src=$work/source/P4InputsN.tla
over=$work/stage/P4InputsN.tla
if [ "$dialect" = opaque-three ]; then
  # Pinned original byte windows only. Do not replace callers, change
  # recursive bodies in the canonical file, or add any operator equations.
  {
    sed -n '1,79p' "$src"
    printf '%s\n' 'CONSTANT CommaTokens(_, _)'
    sed -n '87,93p' "$src"
    printf '%s\n' 'CONSTANT AsciiLess(_, _)'
    sed -n '102,104p' "$src"
    printf '%s\n' 'CONSTANT SerializeConflictRows(_)'
    sed -n '114,$p' "$src"
  } > "$over"
  [ "$(sed -n '80p' "$over")" = 'CONSTANT CommaTokens(_, _)' ]
  [ "$(sed -n '88p' "$over")" = 'CONSTANT AsciiLess(_, _)' ]
  [ "$(sed -n '92p' "$over")" = 'CONSTANT SerializeConflictRows(_)' ]
  {
    sed -n '1,79p' "$over"
    sed -n '80,86p' "$src"
    sed -n '81,87p' "$over"
    sed -n '94,101p' "$src"
    sed -n '89,91p' "$over"
    sed -n '105,113p' "$src"
    sed -n '93,$p' "$over"
  } > "$work/restored"
  cmp "$src" "$work/restored"
  printf '%s\n' 'byte-identical after reversing only the three opaque declarations' > "$out/overlay-check"
  rc=0
  diff -u --label source/P4InputsN.tla --label stage/P4InputsN.tla \
    "$src" "$over" > "$out/overlay.diff" || rc=$?
  [ "$rc" -eq 1 ]
else
  cmp "$src" "$over"
  printf '%s\n' 'byte-identical; no overlay' > "$out/overlay-check"
fi
for input in P4CandidateN.tla P4StatementsN.tla; do
  cmp "$work/source/$input" "$work/stage/$input"
done
(cd "$work/stage" && sha256sum ./*.tla) > "$out/inputs.sha256"
printf '%s\n' "module=$module" "dialect=$dialect" 'wall-limit-seconds=120' \
  'bwrap --unshare-net; fresh scratch and cache; pinned tool' \
  "tlapm --strict --threads 1 --nofp --timing --cache-dir .tlacache $module.tla" > "$out/settings"
pressure_low || die 'host pressure rose before proof process' 75
resources > "$out/start-resources"
t0=$(date +%s)
rc=0
bwrap --unshare-net --die-with-parent --ro-bind /usr /usr --symlink usr/bin /bin \
  --symlink usr/lib /lib --ro-bind /etc /etc --proc /proc --dev /dev --tmpfs /tmp \
  --ro-bind "$tool" /tool --bind "$work/stage" /work --chdir /work --clearenv \
  --setenv LC_ALL C --setenv PATH /usr/bin:/bin --setenv HOME /tmp \
  --setenv TMPDIR /tmp --setenv TZ UTC \
  -- timeout --kill-after=5s 120s /tool/bin/tlapm --strict --threads 1 --nofp \
     --timing --cache-dir .tlacache "$module.tla" \
     > "$out/raw-stdout" 2> "$out/raw-stderr" || rc=$?
printf '%s\n' "$rc" > "$out/exit"
printf '%s\n' "$(($(date +%s) - t0))" > "$out/elapsed-seconds"
resources > "$out/end-resources"
{
  grep -nF 'total obligations' "$out/raw-stdout" || :
  grep -nE 'All [0-9]+ obligations proved|[0-9]+/[0-9]+ obligations failed|Could not prove or check|File ' "$out/raw-stderr" || :
} > "$out/obligation-index"
printf '%s\n' 'requires manual target/obligation/dependency review; no automatic proof admission' > "$out/verdict"
exit "$rc"
