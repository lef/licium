#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C TZ=UTC
mode=${1:-default}
[[ $# -le 1 && ( $mode = default || $mode = c1 ) ]] || exit 64
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
host=$(cd "$here/.." && pwd -P)
previous=$HOME/.local/state/licium/tlc-recovery/peer3-resumed/20261205t144045z-70516
case $mode in
    default) run=${previous%/*}/jdk21-0421-01 ;;
    c1) run=${previous%/*}/jdk21-0421-c1-01 ;;
esac
stamp=26-12-05-06-33-01
state=$previous/work/states/$stamp
pin=52bc58323d9266538a6361a3cf8365fc1186dd9510d7f33f623681c4aabb7e72
jarpin=936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88
statepin=ffe60f47cd43f82eeb7a880f332bf01fbd66de72cb9223ca8c9cc241d819d782
jdk=$HOME/.cache/licium-fable-2-jre/$pin
jar=$HOME/.cache/licium-tlc-s3/tla2tools-1.7.4.jar
cg=/sys/fs/cgroup$(sed -n 's/^0:://p' /proc/self/cgroup)
[[ $cg != /sys/fs/cgroup && $(<"$cg/memory.max") = 1610612736 &&
   $(<"$cg/memory.swap.max") = 134217728 && $(<"$cg/pids.max") = 96 &&
   $(ulimit -c) = 0 ]]
awk '{exit !(NF==2 && $1==$2 && $1+0>0)}' "$cg/cpu.max"
# Fixed, exclusive destination, also blocks repeats after a preflight failure.
mkdir -- "$run"
reason=
finish() {
    local rc=$?
    trap - EXIT
    for f in memory.peak memory.events memory.swap.current; do
        [[ ! -r $cg/$f ]] || cp -- "$cg/$f" "$run/final.$f"
    done
    if [[ ! -e $run/disposition ]]; then
        printf '%s\n' "${reason:-preflight-incomplete}" > "$run/disposition"
    fi
    printf '%s\n' "$rc" > "$run/harness-exit"
    sync -f "$run"
    exit "$rc"
}
trap finish EXIT
trap 'reason=operator-stop' TERM INT
for f in memory.max memory.swap.max pids.max cpu.max; do cp -- "$cg/$f" "$run/checked.$f"; done
free_above() {
    df -Pk "$1" | awk -v min="$2" 'NR==2 {ok=($4>=min)} END {exit !ok}'
}
guard() {
    awk '/^MemAvailable:/ {ok=($2>=1048576)} END {exit !ok}' /proc/meminfo ||
        { reason=memory-guard; return 1; }
    free_above "$run" "$1" || { reason=disk-free-guard; return 1; }
    if ! mountpoint -q /mnt/c || ! free_above /mnt/c "$1"; then
        reason='host-volume-free-guard'
        return 1
    fi
}
exclusive() {
    ! pgrep -x 'java|tlapm|go|z3' >/dev/null || { reason=concurrent-heavy-process; return 1; }
}
[[ -f $previous/harness-exit && -d $state && ! -L $state ]]
exclusive || exit 75
source_kib=$(du -sk -- "$state" | awk '{print $1}')
[[ $source_kib =~ ^[0-9]+$ ]] && ((source_kib < 3145728))
guard "$((3145728 + source_kib + 262144))" || exit 75
mkdir "$run/model" "$run/work" "$run/work/states" "$run/capture" "$run/verify-jdk"
git -C "$host" rev-parse HEAD > "$run/worktree-head"
(
    cd "$previous/capture"
    sha256sum --strict -c capture.sha256
    grep -q '^Checkpointing completed at (2026-12-05 19:21:19)' stdout
) > "$run/prior-capture-check"
[[ -z $(find "$state" ! -type d ! -type f -print -quit) ]]
(cd "$state" && find . -type f -print0 | sort -z | xargs -0 -r sha256sum) > "$run/checkpoint.sha256"
[[ $(wc -l < "$run/checkpoint.sha256") = 231 ]]
printf '%s  %s\n' "$statepin" "$run/checkpoint.sha256" | sha256sum --strict -c - > "$run/stopped-manifest-check"
printf '%s  %s\n%s  %s\n' "$pin" "$jdk/archive" "$jarpin" "$jar" |
    sha256sum --strict -c - > "$run/tools-check"
tar -xzf "$jdk/archive" -C "$run/verify-jdk" --no-same-owner
tree=$run/verify-jdk/jdk-21.0.13.1+2-jre
diff --no-dereference -qr "$tree" "$jdk/jre" > "$run/jre-tree-check"
grep -qxF 'JAVA_RUNTIME_VERSION="21.0.13.1+2-LTS"' "$tree/release"
grep -qxF 'OS_ARCH="aarch64"' "$tree/release"
[[ -x $tree/bin/java ]]
for f in P4Candidate.tla P4Expected.tla P4Inputs.tla P4Judge.tla N.cfg; do
    cmp "$host/cases/Peer3/$f" "$previous/model/$f"
    cp -- "$host/cases/Peer3/$f" "$run/model/$f"
done
sed -n 's|  cases/Peer3/|  |p' "$host/cases.sha256" > "$run/model.sha256"
cmp "$run/model.sha256" "$previous/model.sha256"
(cd "$run/model" && sha256sum --strict -c "$run/model.sha256") > "$run/model-check"
cp -a --reflink=auto -- "$state" "$run/work/states/"
(cd "$run/work/states/$stamp" && sha256sum --strict -c "$run/checkpoint.sha256") > "$run/copy-check"
[[ $(find "$run/work/states/$stamp" -type f | wc -l) = 231 ]]
sync -f "$run"
exclusive || exit 75
guard 3145728 || exit 75
[[ -z $reason ]]

cap=$run/capture
mapfile -t old < "$previous/capture/argv"
mapfile -t jvm < "$previous/historical-argv-check"
# Verify the old sandbox layout before replacing exactly its three host mounts.
[[ ${#old[@]} = 69 && ${old[23]} = '/jre' && ${old[26]} = '/tlc.jar' &&
    ${old[29]} = '/model' && ${old[32]} = '/work' ]] || {
    printf '%s\n' unexpected-prior-argv-layout > "$run/disposition"
    exit 75
}
cmp <(printf '%s\n' "${old[@]:35:25}" "${old[@]:64}") <(printf '%s\n' "${jvm[@]}")
cmp <(printf '%s\n' "${old[@]:60:4}") <(printf '%s\n' -checkpoint 5 -recover "../work/states/$stamp")
cmd=("${old[@]}")
cmd[22]=$jdk/jre
cmd[28]=$run/model
cmd[31]=$run/work
[[ ${cmd[25]} = "$jar" ]]
if [[ $mode = c1 ]]; then
    cmd=("${cmd[@]:0:36}" -XX:TieredStopAtLevel=1 "${cmd[@]:36}")
fi
printf '%s\n' "${cmd[@]}" > "$cap/argv"
date -u +%FT%TZ > "$cap/start.utc"
setsid "${cmd[@]}" > "$cap/stdout" 2> "$cap/stderr" &
pid=$!
printf '%s\n' "$pid" > "$cap/launcher-pid"
next=0
while kill -0 "$pid" 2>/dev/null; do
    guard 3145728 || :
    if grep -q '^Recovery completed\.' "$cap/stdout" &&
       ! grep -Eq '^Recovery completed\. [0-9]+ states examined\. 1808392 states on queue\.$' "$cap/stdout"; then
        reason=recovered-queue-mismatch
    fi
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
