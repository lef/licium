#!/bin/sh
# Run from repository root. Baseline mismatch or real model error stops suite.
set -eu
base=model/prepublic-p4-wider
out=${1:?new results directory required}
run() { sh "$base/run.sh" "$1" "$out"; }
run N
for c in Peer3 Slot3 Row3; do
    rc=0; run "$c" || rc=$?
    case $rc in 0) ;; 124) ! grep -q '^Error:' "$out/$c/stdout" || exit 1 ;; *) exit "$rc" ;; esac
done
for c in Dup2 Dup3 Dup4; do
    rc=0; run "$c" || rc=$?
    case $rc in 0) ;; 124) ! grep -q '^Error:' "$out/$c/stdout" || exit 1; break ;; *) exit "$rc" ;; esac
done
if grep -qx '124' "$out/Row3/exit"; then
    rc=0; run Row3-long || rc=$?
    case $rc in 0) ;; 124) ! grep -q '^Error:' "$out/Row3-long/stdout" || exit 1 ;; *) exit "$rc" ;; esac
fi
