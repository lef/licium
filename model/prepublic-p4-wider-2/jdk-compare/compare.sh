#!/bin/sh
# Start via dispatch.sh only, after authorization.
set -eu
export LC_ALL=C
umask 077
test "$#" -eq 1
id=$1
case $id in ''|*[!a-z0-9-]*|-*) exit 2;; esac
base=model/prepublic-p4-wider-2
d=$base/jdk-compare
h=$base/host
peer=$h/runs/batch-02/parallel768
out=$d/runs/$id
test "$(systemctl --user show "p4-jdk21-$id.service" -p MainPID --value)" = "$$"
mkdir -p "$d/runs"
mkdir "$out"
disposition() { printf '%s\n' "$1" > "$out/disposition"; }
fail() { disposition "$1"; exit 1; }
disposition preflight
date -u +%FT%TZ > "$out/start.utc"
exec 9< "$h/plan.tsv"
flock -n 9 || fail held-c-queue
test -f "$peer/disposition" || fail comparator-pending
case $(cat "$peer/disposition") in exhausted|timeout|fatal-SIGSEGV) :;; *) fail comparator-unusable;; esac
# Reject a model failure elsewhere in the original queue, too.
for receipt in "$h"/runs/batch-02/*/disposition; do
    case $(cat "$receipt") in model-failure|checker-error) fail peer-model-error;; esac
done
cmp "$peer/jvm-arguments" "$d/jvm-arguments" || fail comparator-arguments-differ
cp "$peer/disposition" "$out/jdk17-disposition"
cp "$d/jvm-arguments" "$out/jvm-arguments"
resources() {
    awk '/^MemAvailable:/{seen=1; ok=$2>=1048576} END{exit !(seen && ok)}' /proc/meminfo &&
        df -Pk "$out" | awk 'NR==2{ok=$4>=3145728} END{exit !ok}'
}
admit() {
    awk '/^full /{split($2,a,"=");split($3,b,"=");ok=($2~/^avg10=[0-9.]+$/ && $3~/^avg60=[0-9.]+$/ && a[2]+0<1 && b[2]+0<2);print "full_avg10",a[2],"full_avg60",b[2]} END{exit !ok}' /proc/pressure/memory &&
    awk '/^MemAvailable:/{ok=$2>=2560000;print "available_MiB",int($2/1024)} END{exit !ok}' /proc/meminfo &&
    resources
}
admit > "$out/admission-initial" || fail admission-guard
sh "$d/verify.sh" > "$out/static-pins" 2>/dev/null || fail input-verification-failed
work=$(mktemp -d "$out/.scratch-XXXXXXXX")
pid=
watch=
cleanup() {
    if [ -n "$watch" ]; then kill "$watch" 2>/dev/null || :; fi
    if [ -n "$pid" ]; then kill "$pid" 2>/dev/null || :; fi
    rm -rf "$work"
}
trap cleanup 0
trap 'disposition interrupted; exit 1' HUP INT TERM
sha=52bc58323d9266538a6361a3cf8365fc1186dd9510d7f33f623681c4aabb7e72
jre=$HOME/.cache/licium-fable-2-jre/$sha/jre
jar=$HOME/.cache/licium-tlc-s3/tla2tools-1.7.4.jar
phase() {
    stage=$1
    cap=$2
    shift 2
    # Build the exact recorded argument vector. The probe changes the workload
    # to a flags dump and -version, with all preceding VM switches retained.
    set --
    while IFS= read -r arg; do
        if [ "$stage" = flags ] && [ "$arg" = -jar ]; then
            set -- "$@" -XX:+PrintFlagsFinal -version
            break
        fi
        set -- "$@" "$arg"
    done < "$d/jvm-arguments"
    admit > "$out/admission-$stage" || fail admission-guard
    date -u +%FT%TZ > "$out/$stage.start.utc"
    t0=$(date +%s)
    disposition "running-$stage"
    bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
        --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
        --dev /dev --proc /proc --tmpfs /tmp --ro-bind "$jre" /jre --ro-bind "$jar" /tlc.jar \
        --ro-bind "$h/cases/Row3" /model --bind "$work" /work --chdir /model \
        /usr/bin/timeout -k 3 "$cap" "$@" > "$work/$stage.out" 2> "$work/$stage.err" &
    pid=$!
    (
        next_size=0
        while kill -0 "$pid" 2>/dev/null; do
            cause=
            resources || cause=memory-or-disk-free-guard
            now=$(date +%s)
            if [ "$now" -ge "$next_size" ]; then
                du -sk "$work" | awk 'NR==1{ok=$1<3145728}END{exit !ok}' || cause=scratch-size-guard
                next_size=$((now + 30))
            fi
            if [ -n "$cause" ]; then
                printf '%s\n' "$cause" > "$out/$stage.guard"
                kill -TERM "$pid" 2>/dev/null || :
                sleep 5
                kill -KILL "$pid" 2>/dev/null || :
                break
            fi
            sleep 5
        done
    ) &
    watch=$!
    rc=0
    wait "$pid" || rc=$?
    pid=
    kill "$watch" 2>/dev/null || :
    wait "$watch" 2>/dev/null || :
    watch=
    date -u +%FT%TZ > "$out/$stage.end.utc"
    printf '%s\n' "$rc" > "$out/$stage.exit"
    printf '%s\n' "$(($(date +%s)-t0))" > "$out/$stage.wall-s"
    awk -f "$d/evidence.awk" "$work/$stage.out" "$work/$stage.err" > "$out/$stage.evidence"
    # Only byte counts, hashes and finite indicators leave the private scratch.
    for ext in out err; do
        f=$work/$stage.$ext
        printf '%s\t%s\t%s\n' "$ext" "$(wc -c < "$f")" "$(sha256sum < "$f" | cut -d' ' -f1)"
    done > "$out/$stage.streams"
    for f in "$work"/hs_err_pid*.log; do
        [ -f "$f" ] || continue
        awk '/SIGSEGV/{sig=1} /markWord::displaced_mark_helper/{frame=1}
             END{print "SIGSEGV",sig+0; print "known-markWord-frame",frame+0}' "$f" >> "$out/$stage.crash-indicators"
        rm "$f"
    done
    if [ -s "$out/$stage.guard" ]; then fail resource-guard; fi
}
phase flags 15
[ "$rc" -eq 0 ] || fail jvm-flags-rejected-or-probe-failed
awk -f "$d/flags.awk" "$work/flags.out" > "$out/effective-flags" || fail jvm-flags-unconfirmed
phase search 1800
e=$out/search.evidence
if grep -qx 'model-failure 1' "$e"; then fail model-failure
elif grep -qx 'tlc-error 1' "$e"; then fail checker-error
elif [ "$rc" -eq 0 ] && grep -qx 'complete 1' "$e" &&
     awk '$1=="counts" && $2~/^[0-9]+$/ && $3~/^[0-9]+$/ && $4=="0" && $5~/^[0-9]+$/ && $6=="final"{ok=1}END{exit !ok}' "$e"; then
    disposition exhausted
elif [ "$rc" -eq 124 ]; then disposition timeout
elif { [ "$rc" -eq 134 ] || [ "$rc" -eq 139 ]; } &&
     grep -qx 'SIGSEGV 1' "$e" "$out/search.crash-indicators" 2>/dev/null; then disposition fatal-SIGSEGV
else fail unexpected-stop
fi
