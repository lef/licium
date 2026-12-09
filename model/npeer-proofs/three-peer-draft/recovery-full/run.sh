#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C TZ=UTC
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
source_run=$here/../run-N3-01
root=$(git -C "$here" rev-parse --show-toplevel)
tool=${TLC_TOOL_DIR:-$HOME/.cache/licium-tlc-s3}
store=${XDG_STATE_HOME:-$HOME/.local/state}/licium-n3-recovery
[[ $# = 2 && $2 =~ ^[a-zA-Z0-9-]+$ && $2 != -* ]] || exit 64
mode=$1
id=$2
mkdir -p "$store"
[[ ! -L $store && -O $store && $(stat -c %a "$store") = 700 ]] || exit 73
run=$store/$id
mkdir "$run"
pid=
stop_requested=

request_stop() {
    stop_requested=$1
    if [[ -n $pid ]]; then
        kill -KILL -- "-$pid" 2>/dev/null || :
    fi
}
trap 'request_stop TERM' TERM
trap 'request_stop INT' INT

space() {
    df -Pk "$run" | awk 'NR==2 {ok=($4>=2097152)} END {exit !ok}'
}
quiet() {
    ! pgrep -x 'java|tlapm|go|z3' >/dev/null &&
        awk '/^MemAvailable:/ {ok=($2>=2560000)} END {exit !ok}' /proc/meminfo &&
        awk '/^full / {split($2,a,"="); split($3,b,"="); ok=(a[2]+0<1 && b[2]+0<2)} END {exit !ok}' /proc/pressure/memory &&
        awk '/^some / {split($2,a,"="); split($3,b,"="); ok=(a[2]+0<10 && b[2]+0<10)} END {exit !ok}' /proc/pressure/cpu
}

manifest() {
    local dir=$1 manifest_path=$2
    (cd "$dir" && find . -type f -print0 | sort -z | xargs -0 -r sha256sum) > "$manifest_path"
    [[ -s $manifest_path ]]
}

capture() {
    local name=$1 policy=$2 rc=0 start=$SECONDS
    shift 2
    mkdir "$run/$name"
    local out=$run/$name
    printf '%q ' "$@" > "$out/command"
    printf '\n' >> "$out/command"
    setsid "$@" > "$out/stdout" 2> "$out/stderr" &
    pid=$!
    printf '%s\n' "$pid" > "$out/launcher-pid"
    while kill -0 "$pid" 2>/dev/null; do
        if [[ -n $stop_requested ]] && kill -KILL -- "-$pid" 2>/dev/null; then
            break
        fi
        if ! space; then
            printf '%s\n' disk-reserve-stop > "$out/interruption"
            kill -KILL -- "-$pid" 2>/dev/null || :
            break
        fi
        if { [[ $policy = checkpoint ]] && grep -q '^Checkpointing completed at (' "$out/stdout"; } ||
           { [[ $policy = smoke-stop ]] && grep -qx 'interruption-ready' "$out/stdout"; }; then
            printf '%s\n' "$policy" > "$out/interruption"
            kill -KILL -- "-$pid" 2>/dev/null || :
            break
        fi
        sleep 1
    done
    wait "$pid" || rc=$?
    # Let bwrap's PID namespace die before inspecting any files left by Java.
    while [[ -e /proc/$pid ]] || ps -eo pgid=,stat= | awk -v p="$pid" '$1==p && $2 !~ /^Z/ {live=1} END {exit !live}'; do
        sleep 1
    done
    pid=
    printf '%s\n' "$rc" > "$out/exit"
    printf '%s\n' "$((SECONDS-start))" > "$out/elapsed-seconds"
    (cd "$out" && sha256sum stdout stderr exit elapsed-seconds command) > "$out/capture.sha256"
    sync -f "$out"
    if [[ -n $stop_requested ]]; then
        printf 'external-%s\n' "$stop_requested" > "$out/operator-stop"
        exit 75
    fi
}

if [[ $mode = smoke ]]; then
    for n in success failure interrupted; do
        mkdir "$run/work"
        # The fixture shell expands its positional argument.
        # shellcheck disable=SC2016
        case $n in
            success) capture "$n" keep bash -c 'printf "healthy\n"; printf "notice\n" >&2; touch "$1"' bash "$run/work/marker" ;;
            failure) capture "$n" keep bash -c 'printf "partial\n"; printf "problem\n" >&2; touch "$1"; exit 23' bash "$run/work/marker" ;;
            interrupted) capture "$n" smoke-stop bash -c 'touch "$1"; printf "before-stop\n" >&2; printf "interruption-ready\n"; exec sleep 600' bash "$run/work/marker" ;;
        esac
        [[ -f $run/work/marker ]]
        rm -- "$run/work/marker"
        rmdir -- "$run/work"
    done
    exec bash "$here/read-smoke.sh" "$run"
fi
[[ $mode = n3 ]] || exit 64

finalize() {
    local rc=$?
    trap - EXIT
    for f in memory.peak memory.events memory.swap.current; do
        if [[ -n ${cgbase:-} && -r $cgbase/$f ]]; then
            cp -- "$cgbase/$f" "$run/final.$f"
        fi
    done
    printf '%s\n' "$rc" > "$run/harness.exit"
    sync -f "$run"
    exit "$rc"
}
trap finalize EXIT
cgbase=/sys/fs/cgroup$(sed -n 's/^0:://p' /proc/self/cgroup)
[[ $cgbase != /sys/fs/cgroup && $(<"$cgbase/memory.high") = 671088640 &&
    $(<"$cgbase/memory.max") = 805306368 && $(<"$cgbase/memory.swap.max") = 0 &&
    $(<"$cgbase/pids.max") = 64 ]]
awk '{exit !(NF==2 && $1==$2 && $1+0>0)}' "$cgbase/cpu.max"
for f in cpu.max memory.high memory.max memory.swap.max pids.max; do
    cp -- "$cgbase/$f" "$run/checked.$f"
done
quiet && space || exit 75
sleep 30
[[ -z $stop_requested ]] || exit 75
quiet && space || exit 75
date -u +%FT%TZ > "$run/quiet-preflight-passed"
git -C "$root" rev-parse HEAD > "$run/worktree-head"

mkdir "$run/input" "$run/pilot-work" "$run/resume-work"
cp -- "$source_run"/input/{P4CandidateN.tla,P4Expected.tla,P4InputsN.tla,P4JudgeN.tla,P4N3.tla,P4N3Witness.tla,N3.cfg,N3Witness.cfg} "$run/input/"
src_rel=$(realpath --relative-to="$root" "$source_run")
git -C "$root" show "HEAD:$src_rel/inputs.sha256" > "$run/inputs.sha256"
cmp "$source_run/inputs.sha256" "$run/inputs.sha256"
sed 's|  .*/licium-tlc-s3/|  |' "$root/model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256" > "$run/tools.sha256"
[[ $(wc -l < "$run/inputs.sha256") = 8 ]]
(cd "$run/input" && sha256sum --strict -c "$run/inputs.sha256") > "$run/input-check"
(cd "$tool" && sha256sum --strict -c "$run/tools.sha256") > "$run/tool-check"

model() {
    local name=$1 policy=$2 work=$3
    shift 3
    [[ -z $stop_requested ]] || exit 75
    capture "$name" "$policy" /usr/bin/nice -n 10 /usr/bin/bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
        --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
        --ro-bind "$tool" /tool --ro-bind "$run/input" /model --bind "$work" /work \
        --dev /dev --proc /proc --tmpfs /tmp --chdir /model \
        /usr/bin/nice -n 5 ../tool/jre/bin/java -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC \
        -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m \
        -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
        -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
        -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
        -jar ../tool/tla2tools-1.7.4.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
        -checkpoint 1 "$@" -metadir ../work/states -config N3.cfg P4N3.tla
}

model pilot checkpoint "$run/pilot-work"
final=pilot
if [[ -f $run/pilot/interruption && $(<"$run/pilot/interruption") = checkpoint ]]; then
    [[ $(<"$run/pilot/exit") = 137 ]]
    mapfile -t dirs < <(find "$run/pilot-work/states" -mindepth 1 -maxdepth 1 -type d)
    [[ ${#dirs[@]} = 1 ]]
    find "${dirs[0]}" -type f -name '*.chkpt' -print > "$run/checkpoint-components"
    [[ -s $run/checkpoint-components ]]
    mv -- "${dirs[0]}" "$run/checkpoint"
    manifest "$run/checkpoint" "$run/checkpoint.sha256"
    sync -f "$run/checkpoint"
    mkdir "$run/resume-work/states"
    cp -a --reflink=auto -- "$run/checkpoint" "$run/resume-work/states/recovery"
    (cd "$run/resume-work/states/recovery" && sha256sum --strict -c "$run/checkpoint.sha256") > "$run/recovery-copy-check"
    quiet && space || exit 75
    date -u +%FT%TZ > "$run/quiet-resume-preflight-passed"
    final=resume
    model resume keep "$run/resume-work" -recover ../work/states/recovery
fi
out=$run/$final
result=incomplete-or-failed
if [[ $final = resume ]] &&
   ! grep -Eiq 'recovery completed|recovered [0-9,]+ states' "$out/stdout"; then
    result=recovery-not-confirmed
elif [[ $(<"$out/exit") = 0 ]] &&
     grep -qxF 'Model checking completed. No error has been found.' "$out/stdout" &&
     grep -Eq ', 0 states left on queue\.$' "$out/stdout" &&
     grep -Eq '^The depth of the complete state graph search is [0-9]+\.$' "$out/stdout"; then
    result=normal-complete
elif [[ $(<"$out/exit") = 12 ]] && grep -Eq '^Error: Invariant .* is violated\.$' "$out/stdout"; then
    result=safety-invariant-violation
elif [[ $(<"$out/exit") = 11 ]] && grep -Fq 'Deadlock reached.' "$out/stdout"; then
    result=deadlock
fi
printf '%s\n' "$final" > "$run/final-stage"
printf '%s\n' "$result" > "$run/outcome"
[[ $result = normal-complete ]]
