#!/bin/sh
# From repository root, only after all four unchanged proof targets close.
# Local and Effective can be labeled timeout-scale checks; report each distinction.
set -eu
d=model/prepublic-p4-npeer
local_proof=${1:?successful LocalSuccess proof evidence required}
other_proofs=${2:?successful Agreement and IndependentHistories evidence required}
effective_proof=${3:?successful EffectiveCut proof evidence required}
tool=${4:?pinned JRE and TLC directory required}
out=${5:?fresh N2 output directory required}

check_proof() {
  proof=$1 target=$2 generated=$3 closed=$4
  grep -qxF '0' "$proof/$target/exit"
  grep -qxF "(* module \"$target\": $generated total obligations *)" "$proof/$target/stdout"
  grep -qxF "[INFO]: All $closed obligations proved." "$proof/$target/stderr"
}
check_proof "$local_proof" P4LocalSuccess 218 217
check_proof "$other_proofs" P4Agreement 111 111
check_proof "$other_proofs" P4IndependentHistories 46 46
check_proof "$effective_proof" P4EffectiveCut 43 43

awk '/^MemAvailable:/ {found=($2 >= 2560000)} END {exit !found}' /proc/meminfo
awk '/^full / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); found=(a<1 && b<2)} END {exit !found}' /proc/pressure/memory
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
df -Pk "$scratch" | awk 'NR==2 {found=($4 >= 2097152)} END {exit !found}'
pins=model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256
sed 's|  .*/licium-tlc-s3/|  |' "$pins" > "$scratch/tools.sha256"
tool=$(cd "$tool" && pwd -P)
mkdir -p "$(dirname "$out")"
mkdir "$out"
(cd "$tool" && sha256sum -c -) < "$scratch/tools.sha256" > "$out/tool-check"

archive=publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz
tar -xOf "$archive" ./tlc/P4Expected.tla | cmp - "$d/P4Expected.tla"
mkdir "$scratch/input" "$scratch/work"
for f in P4InputsN.tla P4CandidateN.tla P4Expected.tla P4JudgeN.tla P4N2.tla N2.cfg; do
  cp "$d/$f" "$scratch/input/$f"
done
(cd "$scratch/input" && sha256sum ./*.tla N2.cfg) > "$out/inputs.sha256"

t0=$(date +%s)
rc=0
bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
  --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
  --ro-bind "$tool" /tool --ro-bind "$scratch/input" /model --bind "$scratch/work" /work \
  --dev /dev --proc /proc --tmpfs /tmp --chdir /model \
  /usr/bin/timeout -k 5 600 /usr/bin/nice -n 5 \
  ../tool/jre/bin/java -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC \
  -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m \
  -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
  -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
  -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
  -jar ../tool/tla2tools-1.7.4.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
  -metadir ../work/states -config N2.cfg P4N2.tla > "$scratch/stdout" 2> "$scratch/stderr" || rc=$?
# Keep all lines; only relative spelling of in-namespace paths is changed.
for log in stdout stderr; do
  sed -e 's@/model/@./@g' -e 's@/work/@work/@g' -e 's@/tool/@tool/@g' -e 's@/tmp/@tmp/@g' "$scratch/$log" > "$out/$log"
done
printf '%s\n' "$rc" > "$out/exit"
printf '%s\n' "$(($(date +%s) - t0))" > "$out/elapsed-seconds"

(cd "$d" && sha256sum --quiet -c -) < "$out/inputs.sha256"
[ "$rc" -eq 0 ]
grep -qxF 'Model checking completed. No error has been found.' "$out/stdout"
grep -qxF '203441 states generated, 68041 distinct states found, 0 states left on queue.' "$out/stdout"
grep -qxF 'The depth of the complete state graph search is 24.' "$out/stdout"
