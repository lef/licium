# Unrestricted N3 recovery run

Private verification only; no change to the E5 model, configuration, or
historical run. The original `run-N3-01/work/states` contains spilled queue
files and live trace/fingerprint files, but no committed `*.chkpt` files and
no checkpoint completion banner. Those files are not a recovery candidate.

The new run uses the eight exact E5 inputs, TLC 1.7.4 and its pinned JRE.
`N3.cfg` still selects `Spec`, `NormalSafety`, `NormalTerminalOutput` and
deadlock checking, with no search constraints. The one-worker fixed seed,
fingerprint settings, JVM limits and isolated bwrap launch are retained.
Only the execution control changes: TLC attempts a checkpoint every minute;
there is no runtime deadline for the unrestricted search.

From this private worktree, with exclusive ownership of the Java slot:

```sh
d="$PWD/model/prepublic-p4-npeer/three-peer-draft/recovery-full"
stamp="$(date -u +%Y%m%dT%H%M%SZ)-$$"
bash "$d/run.sh" smoke "smoke-$stamp"
systemd-run --user --unit="licium-n3-$stamp" --quiet \
  -p Type=exec -p MemoryHigh=640M -p MemoryMax=768M -p MemorySwapMax=0 \
  -p CPUQuota=100% -p TasksMax=64 -p RuntimeMaxSec=infinity -p KillMode=mixed \
  /bin/bash "$d/run.sh" n3 "n3-$stamp"
```

Check the actual cgroup controls and quiet host twice, thirty seconds apart,
before launching the pilot. Only after TLC emits its committed checkpoint
banner, stop the owned launcher's process group, wait for writers to be gone,
and preserve the whole checkpoint directory and its SHA-256 manifest. Recover
from a verified separate copy. TLC may update or delete the copy; the
preserved directory is never passed to the JVM. If the pilot reaches a
verdict before the first checkpoint, no checkpoint/resume claim is available.

The private capture root is `${XDG_STATE_HOME:-$HOME/.local/state}/licium-n3-recovery`.
Raw streams are directed to fresh 0600 files there, outside TLC's scratch
tree; per-stage command, exit, elapsed time and checksums remain next to them.
Checkpoint blobs and live queues stay off the branch. A 2 GiB free-space
reserve check runs during each stage; a reserve stop is incomplete, not a
TLC verdict. One session owns each process group and launches the stages
serially. The transient service has no arbitrary wall-time stop.

After terminal completion, run `bash "$d/read-result.sh" "$run"` from another
process. The deliberate interrupted pilot's exit is not a model verdict.
For a successful recovered result, require evidence of TLC recovery plus
the normal completion banner, the final queue-zero summary and depth, zero
TLC and harness exits, and the checked resource counters. This is a finite
model result, not a proof for arbitrary peers or a witness run.
