#!/bin/sh
# From the private worktree root. One named dispatch; never retry or chain.
set -eu
case ${1-} in N3|N3Witness) ;; *) exit 64 ;; esac
[ "$#" = 1 ] || exit 64
d=model/prepublic-p4-npeer/three-peer-draft
[ ! -e "$d/run-$1-01" ] && [ ! -L "$d/run-$1-01" ] || exit 73
# The inner shell, not the host shell, expands the script's parameters.
# shellcheck disable=SC2016
exec systemd-run --user --scope --quiet -p MemoryHigh=640M -p MemoryMax=768M \
  -p MemorySwapMax=0 -p CPUQuota=100% -p TasksMax=64 /bin/sh -eu -c '
  cg=$(sed -n "s/^0:://p" /proc/self/cgroup); test -n "$cg"
  base=/sys/fs/cgroup$cg
  test "$(cat "$base/memory.high")" = 671088640
  test "$(cat "$base/memory.max")" = 805306368
  test "$(cat "$base/memory.swap.max")" = 0
  test "$(cat "$base/pids.max")" = 64
  awk "{exit !(NF==2 && \$1==\$2 && \$1+0>0)}" "$base/cpu.max"
  quiet() {
    if pgrep -x "java|tlapm|go|z3" >/dev/null; then return 1; fi
    awk "/^MemAvailable:/ { ok=(\$2>=2560000) } END {exit !ok}" /proc/meminfo &&
    awk "/^full / {split(\$2,a,\"=\"); split(\$3,b,\"=\"); ok=(a[2]+0<1 && b[2]+0<2)} END {exit !ok}" /proc/pressure/memory &&
    awk "/^some / {split(\$2,a,\"=\"); split(\$3,b,\"=\"); ok=(a[2]+0<10 && b[2]+0<10)} END {exit !ok}" /proc/pressure/cpu
  }
  quiet || exit 75
  sleep 30
  quiet || exit 75
  rc=0
  nice -n 10 sh "$1/run-e5.sh" "$2" || rc=$?
  for f in memory.peak memory.events memory.swap.current; do
    printf "%s\n" "$f"; cat "$base/$f"
  done
  exit "$rc"
' sh "$d" "$1"
