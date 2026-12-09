#!/bin/sh
# Run from repository root. Fresh results only; never overwrite evidence.
set -eu
case_id=${1:?case required}
base=model/prepublic-p4-wider
case "$case_id" in
    N) limit=600 ;;
    Peer3|Slot3) limit=100 ;;
    Row3) limit=900 ;;
    Row3-long) limit=1800 ;;
    Dup2|Dup3|Dup4) limit=420 ;;
    *) exit 2 ;;
esac
out=${2:-$base/runs}/$case_id
src=$base/cases/$case_id
if [ "$case_id" = Row3-long ]; then src=$base/cases/Row3; fi
cache=${TLC_CACHE:-$HOME/.cache/licium-tlc-s3}
pins=model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$(dirname "$out")"
mkdir "$out"
sed 's|  .*/licium-tlc-s3/|  |' "$pins" > "$scratch/tools.sha256"
(cd "$cache" && sha256sum --quiet -c "$scratch/tools.sha256")
artifact=publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz
for file in N.cfg P4Expected.tla P4Judge.tla P4Inputs.tla P4Candidate.tla; do
    tar xOzf "$artifact" "./tlc/$file" > "$scratch/original"
    cmp "$scratch/original" "$base/cases/N/$file"
done
if [ "$case_id" != N ]; then
    baseline=$(dirname "$out")/N
    grep -qx '0' "$baseline/exit"
    grep -qxF '203441 states generated, 68041 distinct states found, 0 states left on queue.' "$baseline/stdout"
    grep -qxF 'The depth of the complete state graph search is 24.' "$baseline/stdout"
    grep -qxF 'Model checking completed. No error has been found.' "$baseline/stdout"
    for prior in "$(dirname "$out")"/*/stdout; do
        if [ -f "$prior" ] && grep -q '^Error:' "$prior"; then exit 1; fi
    done
fi
if [ "$case_id" = Row3-long ]; then
    original=$(dirname "$out")/Row3
    grep -qx '124' "$original/exit"
    if grep -q '^Error:' "$original/stdout" "$original/stderr"; then exit 1; fi
    (cd "$src" && sha256sum --quiet -c -) < "$original/inputs.sha256"
fi
(cd "$src" && sha256sum ./*.tla N.cfg) > "$out/inputs.sha256"
mkdir "$scratch/work"
t0=$(date +%s)
rc=0
# Do not expose the host cwd, home, hostname or environment to the JVM.
# Timeout lives INSIDE bwrap so TERM/kill addresses the actual worker.
start_tlc() {
exec bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
    --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
    --dev /dev --proc /proc --tmpfs /tmp --ro-bind "$cache" /tool \
    --ro-bind "$src" /model --bind "$scratch/work" /work --chdir /model \
    /usr/bin/timeout -k 3 "$limit" /usr/bin/nice -n 5 \
    ../tool/jre/bin/java -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC \
    -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m \
    -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
    -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
    -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
    -jar ../tool/tla2tools-1.7.4.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
    -metadir ../work/states -config N.cfg P4Judge.tla
}
if [ "$case_id" = Row3-long ]; then
    start_tlc > "$out/stdout" 2> "$out/stderr" &
    process=$!
    (
        while kill -0 "$process" 2>/dev/null; do
            reason=
            if ! awk '/^MemAvailable:/ {good=($2 >= 1048576)} END {exit !good}' /proc/meminfo; then
                reason=host-memory-guard
            elif ! df -Pk "$scratch" | awk 'NR==2 {good=($4 >= 2097152)} END {exit !good}'; then
                reason='scratch-space-guard'
            else
                for log in "$(dirname "$out")"/Dup*/stdout; do
                    if [ -f "$log" ] && grep -q '^Error:' "$log"; then reason=sibling-model-error; break; fi
                done
            fi
            if [ -n "$reason" ]; then
                printf '%s\n' "$reason" > "$out/guard-reason"
                kill -TERM "$process" 2>/dev/null || :
                break
            fi
            sleep 5
        done
    ) &
    guard=$!
    wait "$process" || rc=$?
    kill "$guard" 2>/dev/null || :
    wait "$guard" 2>/dev/null || :
else
    (start_tlc) > "$out/stdout" 2> "$out/stderr" || rc=$?
fi
printf '%s\n' "$rc" > "$out/exit"
printf '%s\n' "$(($(date +%s) - t0))" > "$out/elapsed-seconds"
printf '%s\n' "$limit" > "$out/limit-seconds"
(cd "$src" && sha256sum --quiet -c -) < "$out/inputs.sha256"
exit "$rc"
