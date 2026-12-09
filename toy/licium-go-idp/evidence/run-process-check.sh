#!/bin/sh
# Run from the toy module root, inside the admitted single-subject scope.
# Each call captures one command; it neither retries nor runs the other one.
set -eu
umask 077
export LC_ALL=C
case ${1-} in test|vet) ;; *) exit 64 ;; esac
[ "$#" = 1 ] || exit 64
mode=$1
out=evidence/process-$mode-01
[ -f cmd/process_e2e_test.go ] && [ ! -e "$out" ] && [ ! -L "$out" ] || exit 73
cg=$(sed -n 's/^0:://p' /proc/self/cgroup); test -n "$cg"
base=/sys/fs/cgroup$cg
test "$(cat "$base/memory.high")" = 671088640
test "$(cat "$base/memory.max")" = 805306368
test "$(cat "$base/memory.swap.max")" = 0
test "$(cat "$base/pids.max")" = 64
awk '{exit !(NF==2 && $1==$2 && $1+0>0)}' "$base/cpu.max"
quiet() {
  if pgrep -x 'java|tlapm|go|z3' >/dev/null; then return 1; fi
  awk '/^MemAvailable:/ {ok=($2>=3276800)} END {exit !ok}' /proc/meminfo &&
  awk '/^full / {split($2,a,"="); split($3,b,"="); ok=(a[2]+0<1 && b[2]+0<2)} END {exit !ok}' /proc/pressure/memory &&
  awk '/^some / {split($2,a,"="); split($3,b,"="); ok=(a[2]+0<10 && b[2]+0<10)} END {exit !ok}' /proc/pressure/cpu
}
quiet || exit 75
sleep 30
quiet || exit 75
go=$HOME/.cache/licium-go-toolchain-20261205/go/bin/go
want=59c65090beeda377c09007eb8fae1c6aadf0a7b551e65ee13d461092d29e8005
got=$(sha256sum < "$go"); test "${got%% *}" = "$want"
export GOENV=off GOWORK=off GOTOOLCHAIN=local GOPROXY=off GOSUMDB=off GOTELEMETRY=off
export CGO_ENABLED=0 GOOS=linux GOARCH=arm64 GOMAXPROCS=1 GOFLAGS='-p=1 -mod=readonly'
unset LICIUM_PROCESS_E2E LICIUM_PROCESS_ORDER LICIUM_PROCESS_DB LICIUM_PROCESS_TRACE
mkdir "$out"
printf '%s\n' "$want" > "$out/go-executable.sha256"
sha256sum go.mod go.sum adapter/*.go cmd/*.go store/*.go > "$out/inputs.sha256"
case $mode in test) set -- test -count=1 ./... ;; vet) set -- vet ./... ;; esac
printf 'go %s\n' "$*" > "$out/command"
t0=$(date +%s)
rc=0; timeout -k 5 180 nice -n 10 "$go" "$@" > "$out/stdout" 2> "$out/stderr" || rc=$?
printf '%s\n' "$rc" > "$out/exit"
printf '%s\n' "$(($(date +%s)-t0))" > "$out/elapsed-seconds"
for f in memory.peak memory.events memory.swap.current; do cat "$base/$f" > "$out/$f"; done
sha256sum -c "$out/inputs.sha256" > "$out/inputs-readback"
exit "$rc"
