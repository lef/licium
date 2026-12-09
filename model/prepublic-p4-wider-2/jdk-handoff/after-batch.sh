#!/bin/sh
# One authorized handoff only. Run from the repository root.
set -eu
umask 077
export LC_ALL=C GIT_OPTIONAL_LOCKS=0
base=model/prepublic-p4-wider-2
host=$base/host
batch=$host/runs/batch-02
peer=$batch/parallel768
pkg=$base/jdk-compare
id=jdk21-01
out=$pkg/runs/$id
ticket=$base/jdk-handoff/once
pin=aa800e7592e48993ec6a2eceb680f883c0535c2f
client=$1
terminal=$2
mkdir "$ticket"  # Also rejects rearming after a failed guard or a crash.
event() { printf '%s\t%s\n' "$(date -u +%FT%TZ)" "$1" >> "$ticket/events.tsv"; }
result=unexpected-handoff-stop
details=
finish() {
    rc=$?
    trap - 0 HUP INT TERM
    exec 9<&-
    printf '%s\n' "$result" > "$ticket/outcome"
    event "$result"
    msg="C1 JDK21 $id outcome: $result. $details See jdk-handoff/once and jdk-compare/runs/$id. No retry."
    # Delivery can be retried without rearming or dispatching the comparison.
    while :; do
        current=$("$client" pane get w6:p1 2>/dev/null | jq -r '.result.pane | select(.agent=="codex") | .terminal_id') || current=
        if [ -n "$current" ] && [ "$current" != "$terminal" ]; then
            event notification-target-changed; break
        fi
        if [ "$current" = "$terminal" ] && "$client" pane run w6:p1 "$msg"; then
            event notified; break
        fi
        sleep 60
    done
    exit "$rc"
}
stop() { result=$1; exit 1; }
trap finish 0
trap 'stop interrupted' HUP INT TERM
event waiting-for-batch-02-lock
exec 9< "$host/plan.tsv"
flock -x 9
event acquired-after-batch-lock
[ -f "$batch/status" ] || stop batch-status-unavailable
grep -Fxq 'finished scheduled rows' "$batch/status" || stop batch-stopped-or-incomplete
[ ! -e "$out" ] || stop comparison-id-already-used
# Compare precisely the package inputs invoked by the prepared launcher.
for file in dispatch.sh compare.sh verify.sh flags.awk evidence.awk jvm-arguments row3.sha256; do
    want=$(git rev-parse --verify "$pin:$pkg/$file") || stop package-pin-unavailable
    got=$(git hash-object --no-filters "$pkg/$file") || stop package-unreadable
    [ "$want" = "$got" ] || stop package-bytes-differ
done
[ -f "$peer/disposition" ] && [ -f "$peer/exit" ] || stop peer-receipt-missing
peer_status=$(cat "$peer/disposition")
peer_rc=$(cat "$peer/exit")
case "$peer_status/$peer_rc" in
    exhausted/0|timeout/124|fatal-SIGSEGV/134|fatal-SIGSEGV/139|fatal-SIGSEGV/-6|fatal-SIGSEGV/-11) :;;
    *) stop peer-receipt-unusable;;
esac
awk -F '\t' -v status="$peer_status" -v rc="$peer_rc" '
  $1=="parallel768" {n++; ok=($2=="Row3" && $3=="Parallel" && $4==768 && $5==1800 &&
      $6=="17.0.20.1+1" && $7==1 && $8=="none" && $15==rc && $16==status)}
  END{exit !(n==1 && ok)}' "$batch/summary.tsv" || stop peer-ledger-mismatch
cmp -s "$peer/jvm-arguments" "$pkg/jvm-arguments" || stop peer-argument-mismatch
printf '%s\t%s\n' "$peer_status" "$peer_rc" > "$ticket/jdk17-peer.tsv"
awk '/^full / {split($2,a,"=");split($3,b,"=");print "full_avg10",a[2],"full_avg60",b[2];
    ok=($2~/^avg10=[0-9.]+$/ && $3~/^avg60=[0-9.]+$/ && a[2]+0<1 && b[2]+0<2)} END{exit !ok}' \
    /proc/pressure/memory > "$ticket/psi" || stop psi-guard
awk '/^MemAvailable:/{print "available_MiB",int($2/1024);ok=$2>=2560000}END{exit !ok}' \
    /proc/meminfo > "$ticket/memory" || stop memory-guard
df -Pk "$pkg" | awk 'NR==2{print "free_MiB",int($4/1024);ok=$4>=3145728}END{exit !ok}' \
    > "$ticket/disk" || stop disk-guard
event checks-passed
# Release the handoff descriptor. The unmodified package takes the same
# lock nonblocking before either VM. A competing holder yields a recorded stop.
exec 9<&-
event dispatch-once
sh "$pkg/dispatch.sh" "$id" > /dev/null 2>&1 || stop service-dispatch-failed
while systemctl --user is-active --quiet "p4-jdk21-$id.service"; do sleep 15; done
[ -f "$out/disposition" ] || stop no-comparison-receipt
state=$(cat "$out/disposition")
case "$state" in
    exhausted|timeout|fatal-SIGSEGV|resource-guard|admission-guard|model-failure|checker-error|unexpected-stop|jvm-flags-unconfirmed|jvm-flags-rejected-or-probe-failed|held-c-queue|input-verification-failed|comparator-pending|comparator-unusable|comparator-arguments-differ|peer-model-error|interrupted) result=$state;;
    *) stop missing-terminal-disposition;;
esac
if [ -f "$out/search.evidence" ]; then
    details=$(awk '$1=="counts" && NF==6 && $6~/^(unreported|last-progress|final)$/ {
        for(i=2;i<=5;i++) if($i!~/^(NA|[0-9]+)$/) exit 1
        print "Generated "$2", distinct "$3", queue "$4", depth "$5" ("$6")."}' "$out/search.evidence")
fi
