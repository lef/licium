#!/bin/sh
# Bounded source-prepared launcher. Do not invoke without the documented E1/N2 gate.
set -eu

fail() {
  printf '%s\n' "$*" >&2
  exit 2
}

[ "$#" -eq 1 ] || fail 'usage: run-e5.sh N3|N3Witness'
kind=$1
case $kind in
  N3|N3Witness) ;;
  *) fail 'kind must be N3 or N3Witness' ;;
esac

root=$(git rev-parse --show-toplevel) || fail 'not in a git worktree'
cd "$root"
d=model/prepublic-p4-npeer
draft=$d/three-peer-draft
run=$draft/run-$kind-01
revision=4aaaeb704f3ecc225b82250f54a6cb795af7d385
draft_revision=dc2b7d63f992193b35415c326ec69e09a4aaf59b
tool=${TLC_TOOL_DIR:-${HOME:-}/.cache/licium-tlc-s3}
tool_pins=model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256

# The witness is admitted only after a completed N3 safety/deadlock check.
if [ "$kind" = N3Witness ]; then
  prior=$draft/run-N3-01
  [ -f "$prior/exit" ] && [ "$(sed -n '1p' "$prior/exit")" = 0 ] ||
    fail 'N3 did not exit successfully; witness not started'
  [ -f "$prior/outcome" ] &&
    [ "$(sed -n '1p' "$prior/outcome")" = normal-complete ] ||
    fail 'N3 is not recorded as normal-complete; witness not started'
  grep -Fq 'Model checking completed. No error has been found.' "$prior/stdout" ||
    fail 'N3 completion banner absent; witness not started'
  grep -Eq ', 0 states left on queue\.$' "$prior/stdout" ||
    fail 'N3 queue-zero line absent; witness not started'
fi

[ -d "$tool" ] || fail 'pinned TLC tool directory is unavailable'
[ -f "$tool_pins" ] || fail 'pinned TLC checksum list is unavailable'
[ -x /usr/bin/bwrap ] && [ -x /usr/bin/timeout ] && [ -x /usr/bin/nice ] &&
  [ -x /usr/bin/awk ] && [ -x /usr/bin/df ] ||
  fail 'required launcher utility unavailable'
[ -r /proc/meminfo ] && [ -r /proc/pressure/memory ] ||
  fail 'host memory gate inputs unavailable'
awk '/^MemAvailable:/ {ok=($2>=2560000)} END {exit !ok}' /proc/meminfo ||
  fail 'available-memory gate failed (need 2560000 kB)'
awk '/^full / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); ok=(a<1 && b<2)} END {exit !ok}' /proc/pressure/memory ||
  fail 'memory-pressure gate failed (full avg10 <1 and avg60 <2)'
df -Pk "$root" | awk 'NR==2 {ok=($4>=2097152)} END {exit !ok}' ||
  fail 'disk-space gate failed (need 2097152 kB available)'

# A fixed, exclusive destination prevents stale-output reuse and overwrites.
mkdir "$run" || fail "output already exists; refusing reuse: $run"
mkdir "$run/input" "$run/work"
finish() {
  status=$?
  trap - 0
  if [ ! -f "$run/outcome" ]; then
    printf '%s\n' preparation-incomplete > "$run/outcome"
  fi
  exit "$status"
}
trap finish 0
for f in P4InputsN.tla P4CandidateN.tla P4Expected.tla P4JudgeN.tla; do
  git show "$revision:$d/$f" > "$run/input/$f" ||
    fail "cannot extract pinned input: $f"
done
for f in P4N3.tla P4N3Witness.tla N3.cfg N3Witness.cfg; do
  git show "$draft_revision:$draft/$f" > "$run/input/$f" ||
    fail "cannot extract pinned draft source: $f"
done

# Remove only the machine-specific cache prefix from the supplied checksum list.
sed 's|  .*/licium-tlc-s3/|  |' "$tool_pins" > "$run/tools.sha256"
(cd "$tool" && sha256sum -c -) < "$run/tools.sha256" > "$run/tool-check" 2>&1 || {
  printf '%s\n' tool-pin-failed > "$run/outcome"
  fail 'TLC tool checksum verification failed'
}
(cd "$run/input" && sha256sum ./*.tla ./*.cfg) > "$run/inputs.sha256"

t0=$(date +%s)
rc=0
bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
  --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
  --ro-bind "$tool" /tool --ro-bind "$run/input" /model --bind "$run/work" /work \
  --dev /dev --proc /proc --tmpfs /tmp --chdir /model \
  /usr/bin/timeout -k 5 600 /usr/bin/nice -n 5 ../tool/jre/bin/java \
  -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC \
  -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m \
  -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
  -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
  -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
  -jar ../tool/tla2tools-1.7.4.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
  -metadir ../work/states -config "$kind.cfg" "P4$kind.tla" \
  > "$run/stdout" 2> "$run/stderr" || rc=$?
printf '%s\n' "$rc" > "$run/exit"
printf '%s\n' "$(($(date +%s) - t0))" > "$run/elapsed-seconds"

outcome=incomplete-or-failed
if [ "$kind" = N3 ]; then
  if [ "$rc" -eq 0 ] &&
    grep -qxF 'Model checking completed. No error has been found.' "$run/stdout" &&
    grep -Eq ', 0 states left on queue\.$' "$run/stdout" &&
    grep -Eq '^The depth of the complete state graph search is [0-9]+\.$' "$run/stdout"; then
    outcome=normal-complete
  elif [ "$rc" -eq 12 ] && grep -Eq '^Error: Invariant .* is violated\.$' "$run/stdout"; then
    outcome=safety-invariant-violation
  elif [ "$rc" -eq 11 ] && grep -Fq 'Deadlock reached.' "$run/stdout"; then
    outcome=deadlock
  fi
else
  if [ "$rc" -eq 12 ] &&
    grep -Fq 'Error: Invariant NoThreeMatchingCompletions is violated.' "$run/stdout"; then
    outcome=provisional-witness-trace-needs-independent-readback
  elif [ "$rc" -eq 0 ] &&
    grep -qxF 'Model checking completed. No error has been found.' "$run/stdout" &&
    grep -Eq ', 0 states left on queue\.$' "$run/stdout"; then
    outcome=witness-not-found
  fi
fi
printf '%s\n' "$outcome" > "$run/outcome"
printf '%s\n' "$outcome"
[ "$outcome" = normal-complete ]
