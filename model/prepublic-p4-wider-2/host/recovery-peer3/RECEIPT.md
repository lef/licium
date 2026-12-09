# REQUEST-2 C: Peer3 recovery from the 18:03 JST checkpoint

This is the historical **three peers × two slots** Peer3 case, not N3
three peers × one slot. The preceding 10,800-second comparison still ended
with exit 124, not exhaustive completion. Recovery was separately authorized.

The [original archive receipt](../checkpoints/PEER3-RECOVERY.ja.md) describes
190 files and 1,098,197,522 bytes, copied while the original JVM was active.
Its manifest pins bytes, not a coherent snapshot guarantee: the comparison
of pre/post marker hashes and the structural readback of trace offsets and
queue segments do not substitute for a positive TLC recovery banner and
post-recovery progress. The archive is never bound into the sandbox.

The only attempt is user service
`licium-peer3-20261205t144045z-70516.service` (dispatched 14:40:45 UTC);
private retained state and original streams are at
`~/.local/state/licium/tlc-recovery/peer3-resumed/20261205t144045z-70516/`.
No fresh search fallback or automatic restart. The host launcher checks
the pinned archive manifest, all 190 files in a fresh clone, the five
historical model inputs, exact original JVM argv, and pinned TLC 1.7.4 /
Temurin 17.0.20.1+1 tool files before admitting a Java process.

The new invocation keeps the original bwrap isolation and `N.cfg / Spec /
NormalSafety / NormalTerminalOutput / CHECK_DEADLOCK TRUE`, with one worker,
fixed FP 0 and seed 1, `-fpmem 0.1`, Parallel GC / Xmx 768 MiB and one
active processor. It adds `-recover` and five-minute checkpoint requests in
the retained copy, replacing the old wall deadline with no runtime cap.
It keeps CPUQuota 100%, MemoryMax 1536 MiB, max swap 128 MiB, TasksMax 96,
nice 5, and core limit 0; stops at host MemAvailable below 1 GiB, free
space below 3 GiB, or live work of at least 3 GiB. It additionally applies
the free-space floor to visible Windows volume `/mnt/c` and needs about
4.1 GiB free on each filesystem before copying. This second view helps
catch sparse virtual-disk growth not reflected by the Linux ext4 total;
it is not proof of the backing store's topology. At dispatch preflight,
available memory was approximately 6.45 GiB; ext4 and `/mnt/c` had about
885 GiB and 32 GiB free respectively.

As of 14:41:09 UTC, recovery and continued search are observed, not
exhaustive completion. The clone verified against all 190 SHA-256 entries,
and the five model pins, original argv and 110 tool pins checked. Raw TLC
reported `Recovery completed. 4046706 states examined. 1164243 states on queue.`
The first subsequent search sample was depth 20, 4,046,881 distinct,
1,164,296 queued; this advances beyond the recovered boundary. The exact
recovered numbers are different from the original job's sampled progress
line, as expected.

Files under `capture/` are outside the TLC work directory and are private
and retained. Historic archive and mutable run state are left on disk
independently; a resource stop does not delete either and is not a TLC
verdict. The current mutable state need not be recoverable after a crash
that interrupts a later checkpoint. No claim of exhaustive safety until
terminal readback from this invocation. To verify terminal output, run
`bash read-result.sh <private-run-directory>` from this directory.

## Terminal disposition, 2026-12-06 04:22:56 JST

**Recovered and advanced; not exhausted.** The child exited 134 and the
wrapper exited 1 (`incomplete-or-failed`). The final progress sample,
04:22:19 JST, was 30,034,620 generated in the resumed counter, 9,921,753
distinct, 1,809,111 queued, depth 23. This is not a final state count.
The JVM reported a fatal SIGSEGV on `TLCWorkerThread-000` in a C2-compiled
`tlc2.tool.impl.Tool.evalApplImpl` frame under Temurin 17.0.20.1+1
(linux-aarch64, Parallel GC). This locates the fault; it does not establish
a compiler defect, a particular triggering model state, or a safety violation.
There was no model-check completion or invariant-counterexample verdict,
and the wrapper did not report a time or disk guard stop. The cgroup reached
its memory ceiling, but all three OOM counters were zero. Peak memory
1,610,612,736 bytes; final swap 12,288 bytes. Last sampled work size
1,793,184 KiB, below the 3 GiB guard.

The end-triggered reader matched both raw streams and the exit receipt.
stdout: 53,499 bytes, SHA-256
`fc6e834bdb84f5e1d1f2841cd13bcb3148e833a9b5283db07a910e9a6cd9aa2b`;
stderr: empty. The private crash report is `work/hs_err_pid2.log`, SHA-256
`b3b99b67c7638bf3a24cc2fc52074e2914ce6dfe4b0b69db70f193e7f86269b8`.
No core file was requested. Do not publish the unfiltered crash report.

**Retained restart candidate, not a verified second recovery.** The last
completed checkpoint banner was at 04:21:19 JST; the adjacent progress
sample was 9,902,554 distinct. It is not the final sample above and need
not be exactly the number restored. After the JVM stopped, we found every
required numbered queue segment (987–1206) present and nonempty. The
queue header records 1,808,392 entries; both recorded worker trace offsets
fit in the retained trace. The digest of the sorted GNU sha256sum listing
of all regular files, relative to the stopped state directory, was
`ffe60f47cd43f82eeb7a880f332bf01fbd66de72cb9223ca8c9cc241d819d782`.
These checks do not prove that another JVM will decode the state. The
original 18:03 archive and the newer stopped work directory were retained
separately. No second JVM or fallback search was started.

**Alternate-runtime preparation, not execution.** On December 6 the static
[JDK comparison verifier](../../jdk-compare/verify.sh) produced the same
bytes as the [historical JDK 21 distribution receipt](../../jdk-compare/runs/jdk21-01/static-pins).
It compares the locally installed Temurin 21.0.13.1+2-LTS AArch64 tree to
the pinned archive and checks the same TLC jar. Its five fixture checks
are for Row3, not Peer3. We separately checked all five current Peer3 inputs
against the original Peer3 manifest; all matched. No Java process was
launched by these checks. Neither launcher can be reused as-is: the Row3
comparison targets the wrong model and discards raw streams, while this
Peer3 launcher pins JDK 17 and the older 190-file checkpoint. A further
attempt would require its own authority, a fresh verified copy of the newer
231-file state tree, headroom for that copy plus the disk reserve, durable
raw capture, and a separate actual recovery and search-progress receipt.
