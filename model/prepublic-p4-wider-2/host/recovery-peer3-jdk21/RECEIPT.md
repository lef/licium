# C Peer3: JDK 21 recovery from the 04:21 JST stopped checkpoint

This is the same historical three-peer/two-slots-per-peer model as the
[previous run](../recovery-peer3/RECEIPT.md), not N3. The owner authorized
continuing from a copy with JDK 21, and then continuing to retry until the
search finishes. This launcher is one separately attributable attempt;
it has no automatic restart, no time cap and no fresh-search fallback.

The private run directory is
`~/.local/state/licium/tlc-recovery/peer3-resumed/jdk21-0421-01`.
The attached unit is `licium-peer3-jdk21-0421-01.service`. An exclusive,
fixed destination prevents reusing this attempt. Raw stdout and stderr go
directly into separate mode-0600 `capture/` files. The stopped JDK 17
state and original 18:03 checkpoint are never bound into this sandbox.

The launcher checks the retained JDK 17 capture manifest, latest checkpoint
banner, the stopped tree's pinned 231-entry SHA-256 manifest, the distinct
working copy against that manifest, 5 exact model inputs, and the JDK 21
installed tree against its pinned archive. It pins TLC 1.7.4 by SHA-256.
The runtime is Temurin 21.0.13.1+2-LTS AArch64. It compares the prior JVM
and TLC arguments against the historical argv and uses exactly the same
sandbox/JVM/TLC arguments except for the three host mount paths to the
JDK and fresh model/work copies. The TLC arguments still include
`-workers 1 -fp 0 -seed 1 -fpmem 0.1 -checkpoint 5` and `-recover`.

The original CPU, memory, swap, task and core constraints remain in force:
100% of one CPU, 1536 MiB cgroup maximum memory, 128 MiB swap, 96 tasks,
nice 5 and no core dump. Existing guards require 1 GiB host MemAvailable,
3 GiB free space on ext4 and visible `/mnt/c`, and less than 3 GiB live
work. Copy admission additionally budgets its measured size and 256 MiB
for the JDK verification. The first expected recovery queue count is
1,808,392 from the binary checkpoint, not a nearby progress sample.

At launch: Bash syntax, ShellCheck and historical argv comparison passed;
user service started at 22:24 UTC with `RuntimeMaxUSec=infinity`. Its
source state manifest matched
`ffe60f47cd43f82eeb7a880f332bf01fbd66de72cb9223ca8c9cc241d819d782`.
All 231 files in the distinct copy verified, as did the five model pins and
the JDK 21 and TLC tool pins. TLC reported `Recovery completed. 9902545
states examined. 1808392 states on queue.` The queue matched the binary
header. By 22:25:47 UTC, the resumed run advanced to 9,902,690 distinct,
1,808,426 queued at depth 23, with 9,903,058 on the resumed generated-state
counter and empty stderr at that observation.

Await terminal validation with
`bash read-result.sh <private-run-directory>` after the wrapper exits.
Any final count would describe a mixed-JVM checkpoint continuation, not
a cold JDK 21 exploration or a controlled runtime comparison.

Follow-on attempts must use a new private run ID and a separate clone of
the latest viable **stopped** checkpoint. The sibling `prepare-retry.sh`
is the handoff inspector: it verifies completed capture custody, checkpoint
markers, the numbered queue segment interval, trace offsets and a new
full-tree manifest without modifying the stopped tree. It does not dispatch
or claim recoverability. Preserve each failure and the previous verified
source until the newer candidate actually recovers. Never restart the
transient unit under the same ID or enter a progress-blind automatic loop.

## Terminal: December 6, 07:30:45 JST

TLC did recover and advance, but **did not exhaust the state graph**.
Last sample at 07:29:47 JST: depth 23, 10,199,538 generated (resume
counter), 9,968,602 distinct, 1,810,828 queued. Child exit 134, wrapper
exit 1, disposition `incomplete-or-failed`. On Temurin 21.0.13.1+2 the
fatal report again names SIGSEGV in the C2-compiled
`tlc2.tool.impl.Tool.evalApplImpl`. Same method and compiler tier as the
JDK 17 failure does not establish the same faulting instruction or root
cause. No model verdict. The cgroup recorded no OOM or OOM kill; no
resource guard stop was reported.

Private stdout SHA-256 `8fb52c0c30891876a2073b22e59642e83295d0bdb4119aa0f669fe83783d1732`;
stderr empty; private `work/hs_err_pid2.log` SHA-256
`d3f279b973a5675fd50abf560bfa3331d847dc91ef8fdafbf20a36fed3a5e4ff`.
There was no new completed checkpoint banner before the crash. The next
attempt should use a new clone of the successfully recovered 04:21
generation, not the last sampled position or this failed run's mutable work.
