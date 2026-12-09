#!/usr/bin/env bash
# Independent search acquisition; this is not a W5/W6 slot runner.
set -euo pipefail
umask 027
export PATH=/usr/bin:/bin LC_ALL=C LANG=C TZ=UTC
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS JDK_JAVA_OPTIONS
repo=$(pwd -P)
here=$repo/model/prepublic-p4-full14
p4=model/core-reference-semantics-preparation/cycle-01/p4
w5=$p4/ops/qualification/batch-14
java=$HOME/.cache/licium-tlc-s3/jre/bin/java
jar=$HOME/.cache/licium-tlc-s3/tla2tools-1.7.4.jar
jre_pins=$p4/ops/qualification/m-partial-arrival-discovery-tools.sha256
id=${1:?unique run ID required}
[[ $id =~ ^[a-zA-Z0-9_-]+$ && $# == 1 && -f $here/run-full14.sh ]]
out=$here/runs/$id
mkdir -p "$here/runs"
mkdir "$out"
printf '%s\n' "$repo" > "$out/cwd"
git rev-parse HEAD > "$out/head"
date -u +%FT%T.%NZ > "$out/start.utc"

# Keep the model bytes fixed for all 14 executions; compare both checkout and
# the copies to tracked pins before executing a model.
pin_blob=$(git rev-parse "HEAD:$w5/primary14-source.sha256")
printf '%s\n' "$pin_blob" > "$out/source-pin-blob"
git cat-file blob "$pin_blob" | head -n 18 > "$out/source-pins.sha256"
[[ $(wc -l < "$out/source-pins.sha256") == 18 ]]
sha256sum -c "$out/source-pins.sha256" > "$out/source-check.before"
mkdir "$out/source" "$out/cases"
while read -r hash file; do
    cp -- "$file" "$out/source/${file##*/}"
    printf '%s  %s\n' "$hash" "source/${file##*/}"
done < "$out/source-pins.sha256" > "$out/source.sha256"
(cd "$out" && sha256sum -c source.sha256) > "$out/source-copy-check.before"

tool_blob=$(git rev-parse "HEAD:$jre_pins")
printf '%s\n' "$tool_blob" > "$out/tool-pin-blob"
git cat-file blob "$tool_blob" | awk -F '\t' '$1=="tlc-jar" || $1~/^runtime:/ {print $4 "  " $2}' > "$out/search-tools.sha256"
[[ $(wc -l < "$out/search-tools.sha256") -gt 80 ]]
sha256sum -c "$out/search-tools.sha256" > "$out/search-tools-check.before"
sha256sum -- "$here/run-full14.sh" /usr/bin/{bash,env,time,timeout,setsid,nice,prlimit,sha256sum,df,du,ps,awk,date,sleep,kill} > "$out/runner-tools.sha256"
"$java" -version > "$out/java-version.stdout" 2> "$out/java-version.stderr"

case_blob=$(git rev-parse "HEAD:$w5/CASE-BINDINGS.tsv")
printf '%s\n' "$case_blob" > "$out/case-bindings-blob"
git cat-file blob "$case_blob" > "$out/case-bindings.tsv"
[[ $(wc -l < "$out/case-bindings.tsv") == 15 ]]
cat /proc/meminfo > "$out/host-memory.before"
df -Pk "$out" > "$out/host-fs.before"

guard_ok() {
    local scratch=$1 pid=${2-} mem fs rss=0 scratch_kb=0
    mem=$(awk '$1=="MemAvailable:" {print $2}' /proc/meminfo)
    fs=$(df -Pk "$out" | awk 'NR==2 {print $4}')
    [[ ! -d $scratch ]] || scratch_kb=$(du -sk -- "$scratch" | awk '{print $1}')
    if [[ -n $pid ]]; then
        # setsid creates a dedicated process group. Sum its conservative RSS
        # (shared pages may be counted more than once). Two jobs at most.
        rss=$(ps -eo pgid=,rss= | awk -v group="$pid" '$1==group {n+=$2} END {print n+0}')
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$(date -u +%FT%T.%NZ)" "$mem" "$fs" "$scratch_kb" "$rss"
    [[ $mem -ge 2097152 && $fs -ge 1048576 && $scratch_kb -lt 65536 && $rss -lt 983040 ]]
}

run_case() {
    local name=$1 config=$2 entry=$3 limit=180 cpu=180 result=0 pid breaches=0
    local dst=$out/cases/$name
    local scratch=$dst/scratch
    local -a cmd
    if [[ $name == N ]]; then limit=660; cpu=600; fi
    mkdir "$dst" "$scratch"
    printf '%s\n' "$repo" > "$dst/cwd"
    sha256sum "$out/source/$name.cfg" "$out/source/$entry.tla" > "$dst/inputs.sha256"
    printf '%s\n' 'PATH=/usr/bin:/bin' 'LC_ALL=C' 'LANG=C' 'TZ=UTC' 'MALLOC_ARENA_MAX=2' > "$dst/environment"
    printf 'utc\tmem_available_kb\tfs_available_kb\tscratch_kb\tprocess_group_rss_kb\n' > "$dst/resource.tsv"
    cmd=(/usr/bin/setsid /usr/bin/env -i PATH=/usr/bin:/bin LC_ALL=C LANG=C TZ=UTC MALLOC_ARENA_MAX=2
        /usr/bin/timeout --foreground --signal=TERM --kill-after=7s "$limit"
        /usr/bin/time -v -o "$dst/time.txt" /usr/bin/nice -n 5
        /usr/bin/prlimit --as=2147483648 --cpu="$cpu" --fsize=33554432 --core=0 --
        "$java" -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC
        -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m
        -XX:-UseCompressedOops -XX:-UseCompressedClassPointers
        -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError "-Djava.io.tmpdir=$scratch"
        -jar "$jar" -workers 1 -fp 0 -seed 1 -fpmem 0.1 -metadir "$scratch/states"
        -config "$out/source/$config" "$out/source/$entry.tla")
    printf '%q ' "${cmd[@]}" > "$dst/command.shell"
    printf '\n' >> "$dst/command.shell"
    date -u +%FT%T.%NZ > "$dst/start.utc"
    if ! guard_ok "$scratch" >> "$dst/resource.tsv"; then
        printf 'prelaunch_resource_refusal\n' > "$dst/guard"
        date -u +%FT%T.%NZ > "$dst/end.utc"
        return 0
    fi
    "${cmd[@]}" > "$dst/stdout" 2> "$dst/stderr" &
    pid=$!
    printf '%s\n' "$pid" > "$dst/process-group"
    while kill -0 "$pid" 2>/dev/null; do
        if guard_ok "$scratch" "$pid" >> "$dst/resource.tsv"; then
            breaches=0
        elif (( ++breaches >= 3 )); then
            printf 'active_resource_breach\n' > "$dst/guard"
            /usr/bin/kill -TERM -- "-$pid" 2>/dev/null || :
            sleep 1
            /usr/bin/kill -KILL -- "-$pid" 2>/dev/null || :
            break
        fi
        sleep 1
    done
    wait "$pid" || result=$?
    printf '%s\n' "$result" > "$dst/exit"
    date -u +%FT%T.%NZ > "$dst/end.utc"
    ps -eo pgid=,pid=,stat= | awk -v id="$pid" '$1==id' > "$dst/process-group.after"
    if [[ -s $dst/process-group.after ]]; then
        /usr/bin/kill -TERM -- "-$pid" 2>/dev/null || :
        sleep 1
        /usr/bin/kill -KILL -- "-$pid" 2>/dev/null || :
        ps -eo pgid=,pid=,stat= | awk -v id="$pid" '$1==id' > "$dst/process-group.drained"
    fi
    if [[ ! -s $dst/process-group.after || ( -f $dst/process-group.drained && ! -s $dst/process-group.drained ) ]]; then
        find "$scratch" -depth -delete
    fi
    sha256sum "$dst/stdout" "$dst/stderr" > "$dst/output.sha256"
    printf '%s\t%s\t%s\n' "$(date -u +%FT%T.%NZ)" "$name" "$result"
}

# N typically dominates wall clock. All 13 other cases run in one second
# lane so at most two separately guarded 512-MiB JVM heaps are active.
run_case N N.cfg P4Judge &
n_pid=$!
while IFS=$'\t' read -r name config hash entry _; do
    [[ $name != case && $name != N ]] || continue
    run_case "$name" "${config##*/}" "$entry"
done < "$out/case-bindings.tsv"
wait "$n_pid"
(cd "$out" && sha256sum -c source.sha256) > "$out/source-copy-check.after"
sha256sum -c "$out/search-tools.sha256" > "$out/search-tools-check.after"
date -u +%FT%T.%NZ > "$out/end.utc"
