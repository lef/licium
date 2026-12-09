#!/bin/sh
set -u
d=model/prepublic-p4-wider-2/host
# Refuse to run two batches concurrently. The kernel releases the lock on exit.
exec 9< "$d/plan.tsv"
flock -n 9 || exit 73
rc=0
/usr/bin/python3 -B "$d/scheduler.py" "$1" || rc=$?
if [ -f "$d/runs/$1/summary.tsv" ]; then
    /usr/bin/python3 -B "$d/report.py" "$1" || exit 1
fi
exit "$rc"
