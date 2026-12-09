#!/bin/sh
# Run from the repository root. A unique batch owns one service and output tree.
set -eu
d=model/prepublic-p4-wider-2/host
batch=${1:?fresh batch id required}
case "$batch" in ''|*[!a-z0-9-]*|-*) exit 2;; esac
test ! -e "$d/runs/$batch"
exec systemd-run --user --no-ask-password --collect --unit="p4-wider2-$batch" \
    --same-dir --property=Restart=no --property=KillMode=control-group \
    --property=MemoryMax=1536M --property=MemorySwapMax=128M --property=CPUQuota=100% \
    --property=Nice=5 --property=LimitCORE=0 --property=TasksMax=96 \
    /usr/bin/sh "$d/queue.sh" "$batch"
