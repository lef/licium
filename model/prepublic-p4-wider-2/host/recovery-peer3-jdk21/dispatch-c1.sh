#!/bin/bash
set -euo pipefail
[[ $# = 0 ]] || exit 64
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
exec systemd-run --user --no-ask-password --unit=licium-peer3-jdk21-0421-c1-01 \
    -p Type=exec -p Restart=no -p KillMode=mixed -p RuntimeMaxSec=infinity \
    -p MemoryMax=1536M -p MemorySwapMax=128M -p CPUQuota=100% \
    -p Nice=5 -p LimitCORE=0 -p TasksMax=96 /bin/bash "$here/run.sh" c1
