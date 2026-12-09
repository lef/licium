#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C TZ=UTC
[[ $# = 1 && $1 =~ ^[a-z0-9][a-z0-9-]*$ ]] || exit 64
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
host=$(cd "$here/.." && pwd -P)
root=$(git -C "$here" rev-parse --show-toplevel)
base=$HOME/.local/state/licium/tlc-recovery
archive=$base/batch-02-peer3-checkpoint-1803
store=$base/peer3-resumed
tool=$HOME/.cache/licium-tlc-s3
stamp=26-12-05-06-33-01
mkdir -p -- "$store"
[[ ! -L $store && -O $store && $(stat -c %a "$store") = 700 ]] || exit 73
exec 9>"$store/one-recovery.lock"
flock -n 9 || exit 75
run=$store/$1
mkdir -- "$run"
reason=
cg=/sys/fs/cgroup$(sed -n 's/^0:://p' /proc/self/cgroup)
finish() {
    local rc=$?
    trap - EXIT
    for f in memory.peak memory.events memory.swap.current; do
        [[ ! -r $cg/$f ]] || cp -- "$cg/$f" "$run/final.$f"
    done
    printf '%s\n' "$rc" > "$run/harness-exit"
    sync -f "$run"
    exit "$rc"
}
trap finish EXIT
trap 'reason=operator-stop' TERM INT
[[ $cg != /sys/fs/cgroup && $(<"$cg/memory.max") = 1610612736 &&
   $(<"$cg/memory.swap.max") = 134217728 && $(<"$cg/pids.max") = 96 &&
   $(ulimit -c) = 0 ]]
awk '{exit !(NF==2 && $1==$2 && $1+0>0)}' "$cg/cpu.max"
for f in memory.max memory.swap.max pids.max cpu.max; do cp -- "$cg/$f" "$run/checked.$f"; done
guard() {
    awk '/^MemAvailable:/ {ok=($2>=1048576)} END {exit !ok}' /proc/meminfo ||
        { reason=memory-guard; return 1; }
    df -Pk "$run" | awk -v minimum="$1" 'NR==2 {ok=($4>=minimum)} END {exit !ok}' ||
        { reason=disk-free-guard; return 1; }
    if ! mountpoint -q /mnt/c ||
        ! df -Pk /mnt/c | awk -v minimum="$1" 'NR==2 {ok=($4>=minimum)} END {exit !ok}'; then
        reason='host-volume-free-guard'
        return 1
    fi
}
exclusive() {
    ! pgrep -x 'java|tlapm|go|z3' >/dev/null ||
        { reason=concurrent-heavy-process; return 1; }
}
stop() { printf '%s\n' "$reason" > "$run/disposition"; exit 75; }
# Keep the original 3 GiB reserve after allocating up to 1.1 GiB for this copy.
exclusive || stop
guard 4299162 || stop
[[ $(stat -c %a "$archive") = 700 && ! -L $archive ]]
printf '%s  %s\n' f50ca648fb4704d170cca8d92169fd25ac5dfa97c1f2cd248c71454dc3751b88 \
    "$archive/files.sha256" | sha256sum --strict -c - > "$run/archive-pin-check"
[[ $(wc -l < "$archive/files.sha256") = 190 ]]
cmp -- "$archive/checkpoint.before" "$archive/checkpoint.after"
cmp -- "$archive/markers.before.sha256" "$archive/markers.after.sha256"
git -C "$root" rev-parse HEAD > "$run/worktree-head"
mkdir "$run/model" "$run/work" "$run/work/states" "$run/capture"
for f in P4Candidate.tla P4Expected.tla P4Inputs.tla P4Judge.tla N.cfg; do
    cmp "$host/cases/Peer3/$f" "$root/model/prepublic-p4-wider/cases/Peer3/$f"
    cp -- "$host/cases/Peer3/$f" "$run/model/$f"
done
sed -n 's|  cases/Peer3/|  |p' "$host/cases.sha256" > "$run/model.sha256"
[[ $(wc -l < "$run/model.sha256") = 5 ]]
(cd "$run/model" && sha256sum --strict -c "$run/model.sha256") > "$run/model-check"
cmp <(sort "$run/model.sha256") <(sort "$archive/model.sha256")
sed 's|  .*/licium-tlc-s3/|  |' "$root/model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256" > "$run/tools.sha256"
(cd "$tool" && sha256sum --strict -c "$run/tools.sha256") > "$run/tool-check"
grep -qxF 'JAVA_RUNTIME_VERSION="17.0.20.1+1"' "$tool/jre/release"
[[ -z $(find "$archive/states/$stamp" ! -type d ! -type f -print -quit) ]]
cp -a --reflink=auto -- "$archive/states/$stamp" "$run/work/states/"
cp -- "$archive/files.sha256" "$run/checkpoint.sha256"
(cd "$run/work" && sha256sum --strict -c "$run/checkpoint.sha256") > "$run/checkpoint-copy-check"
[[ $(find "$run/work/states/$stamp" -type f | wc -l) = 190 ]]
sync -f "$run"
exclusive || stop
guard 3145728 || stop
[[ -z $reason ]] || stop

java=(/jre/bin/java -Xms32m -Xmx768m -Xss4m -XX:+UseParallelGC
    -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m
    -XX:-UseCompressedOops -XX:-UseCompressedClassPointers
    -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError '-XX:ErrorFile=/work/hs_err_pid%p.log'
    -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture
    -jar /tlc.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1)
legacy=("${java[@]}" -metadir ../work/states -config N.cfg P4Judge.tla)
printf '%s\n' "${legacy[@]}" > "$run/historical-argv-check"
cmp -- "$archive/jvm-arguments" "$run/historical-argv-check"
cmd=(/usr/bin/bwrap --unshare-all --die-with-parent --hostname fixture --clearenv
     --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin
     --dev /dev --proc /proc --tmpfs /tmp
     --ro-bind "$tool/jre" /jre --ro-bind "$tool/tla2tools-1.7.4.jar" /tlc.jar
     --ro-bind "$run/model" /model --bind "$run/work" /work --chdir /model
     "${java[@]}" -checkpoint 5 -recover "../work/states/$stamp"
     -metadir ../work/states -config N.cfg P4Judge.tla)
cap=$run/capture
printf '%s\n' "${cmd[@]}" > "$cap/argv"
date -u +%FT%TZ > "$cap/start.utc"
setsid "${cmd[@]}" > "$cap/stdout" 2> "$cap/stderr" 9>&- &
pid=$!
printf '%s\n' "$pid" > "$cap/launcher-pid"
next=0
while kill -0 "$pid" 2>/dev/null; do
    guard 3145728 || :
    if [[ -z $reason ]] && (( SECONDS >= next )); then
        size=$(du -sk -- "$run/work") || { reason=work-size-check-failed; size=0; }
        printf '%s\t%s\n' "$(date -u +%FT%TZ)" "${size%%[[:space:]]*}" >> "$run/work-kib.tsv"
        (( ${size%%[[:space:]]*} < 3145728 )) || reason=work-size-guard
        next=$((SECONDS+30))
    fi
    if [[ -n $reason ]] && kill -KILL -- "-$pid" 2>/dev/null; then break; fi
    sleep 5
done
rc=0
wait "$pid" || rc=$?
while ps -eo pgid=,stat= | awk -v p="$pid" '$1==p && $2 !~ /^Z/ {live=1} END {exit !live}'; do sleep 1; done
printf '%s\n' "$rc" > "$cap/exit"
date -u +%FT%TZ > "$cap/end.utc"
(cd "$cap" && sha256sum stdout stderr exit argv start.utc end.utc) > "$cap/capture.sha256"
if [[ -n $reason ]]; then
    result=$reason
elif ! grep -Eq '^Recovery completed\. [0-9,]+ states examined\. [0-9,]+ states on queue\.$' "$cap/stdout"; then
    result=recovery-not-confirmed
elif [[ $rc = 0 ]] &&
     grep -qxF 'Model checking completed. No error has been found.' "$cap/stdout" &&
     grep -Eq '^[0-9,]+ states generated, [0-9,]+ distinct states found, 0 states left on queue\.$' "$cap/stdout" &&
     grep -Eq '^The depth of the complete state graph search is [0-9]+\.$' "$cap/stdout"; then
    result=normal-complete
elif [[ $rc = 12 ]] && grep -Eq '^Error: Invariant .* is violated\.$' "$cap/stdout"; then
    result=safety-invariant-violation
elif [[ $rc = 11 ]] && grep -Fq 'Deadlock reached.' "$cap/stdout"; then
    result=deadlock
else
    result=incomplete-or-failed
fi
printf '%s\n' "$result" > "$run/disposition"
[[ $result = normal-complete ]]
