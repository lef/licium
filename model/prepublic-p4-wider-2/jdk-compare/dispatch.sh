#!/bin/sh
# Explicit future operation. Nothing schedules this comparison automatically.
set -eu
export LC_ALL=C
d=model/prepublic-p4-wider-2/jdk-compare
test "$#" -eq 1
id=$1
case $id in ''|*[!a-z0-9-]*|-*) exit 2;; esac
test ! -e "$d/runs/$id"
exec systemd-run --user --no-ask-password --collect --unit="p4-jdk21-$id" \
  --same-dir --property=Restart=no --property=KillMode=control-group \
  --property=MemoryMax=1536M --property=MemorySwapMax=128M --property=CPUQuota=100% \
  --property=Nice=5 --property=LimitCORE=0 --property=TasksMax=96 \
  /usr/bin/sh "$d/compare.sh" "$id"
