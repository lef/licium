#!/bin/sh
# One constructive run only. Requires confirmed dummy custody and a Java slot.
# From the repository root: sh .../run.sh FRESH_ABS_EVIDENCE SOURCE_COMMIT CUSTODY_COMMIT
set -eu
umask 077
fail() { printf '%s\n' "$*" >&2; exit 2; }

quiet() {
  if pgrep -x 'java|tlapm|go|z3' >/dev/null; then return 1; fi
  awk '/^MemAvailable:/ {ok=($2>=2560000)} END {exit !ok}' /proc/meminfo &&
  awk '/^full / {split($2,a,"="); split($3,b,"="); ok=(a[2]+0<1 && b[2]+0<2)} END {exit !ok}' /proc/pressure/memory &&
  awk '/^some / {split($2,a,"="); split($3,b,"="); ok=(a[2]+0<10 && b[2]+0<10)} END {exit !ok}' /proc/pressure/cpu
}

if [ "${1-}" = --scoped ]; then
  [ "$#" -eq 5 ] || exit 64
  run=$2 scratch=$3 tool=$4 repo=$5
  cg=$(sed -n 's/^0:://p' /proc/self/cgroup)
  [ -n "$cg" ] || exit 75
  base=/sys/fs/cgroup$cg
  [ "$(cat "$base/memory.high")" = 671088640 ] || exit 75
  [ "$(cat "$base/memory.max")" = 805306368 ] || exit 75
  [ "$(cat "$base/memory.swap.max")" = 0 ] || exit 75
  [ "$(cat "$base/pids.max")" = 64 ] || exit 75
  awk '{exit !(NF==2 && $1==$2 && $1+0>0)}' "$base/cpu.max" || exit 75
  quiet || exit 75
  sleep 30
  quiet || exit 75
  df -Pk "$repo" "$scratch" "$run" | awk 'NR>1 {if ($4<2097152) bad=1} END {exit (NR<4 || bad)}' || exit 75
  for f in memory.high memory.max memory.swap.max pids.max cpu.max; do
    printf '%s %s\n' "$f" "$(cat "$base/$f")"
  done
  LC_ALL=C awk '/^MemAvailable:/' /proc/meminfo
  LC_ALL=C awk '/^full /' /proc/pressure/memory
  LC_ALL=C awk '/^some /' /proc/pressure/cpu
  t0=$(date +%s)
  rc=0
  nice -n 10 sh "$scratch/record.sh" "$run/raw" \
    /usr/bin/bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
    --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
    --ro-bind "$tool" /tool --ro-bind "$run/input" /model --bind "$scratch/work" /work \
    --dev /dev --proc /proc --tmpfs /tmp --chdir /model \
    /usr/bin/nice -n 5 ../tool/jre/bin/java \
    -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC \
    -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m \
    -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
    -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
    -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
    -jar ../tool/tla2tools-1.7.4.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
    -metadir ../work/states -config N3WitnessDirect.cfg P4N3WitnessDirect.tla || rc=$?
  printf '%s\n' "$(($(date +%s) - t0))" > "$run/elapsed-seconds"
  for f in memory.peak memory.events memory.swap.current; do
    printf '%s\n' "$f"; cat "$base/$f"
  done
  exit "$rc"
fi

[ "$#" -eq 3 ] || exit 64
case $1 in /*) ;; *) fail 'evidence path must be absolute' ;; esac
run=$1
root=$(git rev-parse --show-toplevel)
cd "$root"
d=model/prepublic-p4-npeer
draft=$d/three-peer-draft
direct=$draft/witness-direct
base_revision=4aaaeb704f3ecc225b82250f54a6cb795af7d385
draft_revision=dc2b7d63f992193b35415c326ec69e09a4aaf59b
source_revision=$(git rev-parse --verify "$2^{commit}")
custody_revision=$(git rev-parse --verify "$3^{commit}")
[ "$2" = "$source_revision" ] && [ "$3" = "$custody_revision" ] || fail 'full commit pins required'
tool=${TLC_TOOL_DIR:-${HOME:-}/.cache/licium-tlc-s3}
tool=$(CDPATH='' cd "$tool" && pwd -P)
tool_pins=model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256
git show "$source_revision:$direct/run.sh" | cmp -s - "$direct/run.sh" || fail 'runner differs from source pin'

# Read the attributed E1 prior receipts and match the known N2 exploration.
sh "$d/isolated-final/read-admission.sh"
prior=$d/evidence/n2-after-isolated-01
[ "$(cat "$prior/exit")" = 0 ] || fail 'N2 unsuccessful'
grep -qxF 'Model checking completed. No error has been found.' "$prior/stdout" || fail 'N2 completion banner missing'
grep -qxF '203441 states generated, 68041 distinct states found, 0 states left on queue.' "$prior/stdout" || fail 'N2 counts differ'
grep -qxF 'The depth of the complete state graph search is 24.' "$prior/stdout" || fail 'N2 depth differs'

for f in /usr/bin/bwrap /usr/bin/nice /usr/bin/awk /usr/bin/df; do
  [ -x "$f" ] || fail 'required launcher utility unavailable'
done
mkdir "$run" || exit 73
mkdir "$run/input"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/licium-n3-witness-direct.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
mkdir "$scratch/work"
git show "$custody_revision:$draft/custody/record.sh" > "$scratch/record.sh"
for f in P4InputsN.tla P4CandidateN.tla P4Expected.tla P4JudgeN.tla; do
  git show "$base_revision:$d/$f" > "$run/input/$f"
done
for f in P4N3.tla P4N3Witness.tla; do
  git show "$draft_revision:$draft/$f" > "$run/input/$f"
done
for f in P4N3WitnessDirect.tla N3WitnessDirect.cfg; do
  git show "$source_revision:$direct/$f" > "$run/input/$f"
done
printf 'base=%s\ndraft=%s\ndirect=%s\ncustody=%s\n' \
  "$base_revision" "$draft_revision" "$source_revision" "$custody_revision" > "$run/revisions"
git show "$source_revision:$tool_pins" | sed 's|  .*/licium-tlc-s3/|  |' > "$run/tools.sha256"
(cd "$tool" && sha256sum --strict -c -) < "$run/tools.sha256" > "$run/tool-check" 2>&1 || fail 'tool pins differ'
(cd "$run/input" && LC_ALL=C sha256sum ./*.tla ./*.cfg) > "$run/inputs.sha256"
rc=0
systemd-run --user --scope --quiet -p MemoryHigh=640M -p MemoryMax=768M \
  -p MemorySwapMax=0 -p CPUQuota=100% -p TasksMax=64 \
  /bin/sh "$direct/run.sh" --scoped "$run" "$scratch" "$tool" "$root" \
  > "$run/scope.stdout" 2> "$run/scope.stderr" || rc=$?
printf '%s\n' "$rc" > "$run/scope.exit"
exit "$rc"
