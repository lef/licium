# C Peer3 continuation: Temurin 21 with C2 disabled

The default JDK 21 continuation recovered and advanced but subsequently
exited 134 with SIGSEGV in the same C2-compiled `Tool.evalApplImpl` method
seen on Temurin 17. The default JDK 21 raw output has no new completed
checkpoint banner, so its mutable state is not used here for recovery.
The fault observations motivate the runtime change but do not establish
the underlying cause or a model failure.

The next attempt uses the previously verified stopped 04:21 JST JDK 17
checkpoint, a fresh clone, the same verified Temurin 21 and TLC jar, the
same Peer3 inputs and search/guard settings, and adds only
`-XX:TieredStopAtLevel=1`. This allows HotSpot's tier-1 compiler and
excludes C2. It is not an equal-runtime comparison.

Unit `licium-peer3-jdk21-0421-c1-01.service` uses separate state and raw
streams under
`~/.local/state/licium/tlc-recovery/peer3-resumed/jdk21-0421-c1-01`.
No originals are modified. The service has a fixed unique run ID,
one worker, no time cap and no automatic restart. Bash syntax and
ShellCheck passed before dispatch. A successful recovery must report
1,808,392 queued from the source checkpoint and then visibly advance.

The service used a distinct clone verified against all 231 source manifest
entries. The live Java command line carried `-XX:TieredStopAtLevel=1`;
the full command diff against default JDK 21 contained that single flag
and the two fresh host mount paths. The TLC banner confirmed one worker,
one processor, FP 0 and seed 1. TLC reported
`Recovery completed. 9902545 states examined. 1808392 states on queue.`
At 22:32:26 UTC it advanced to depth 23, 9,902,948 distinct and 1,808,471
queued (9,904,043 reported generated); stderr was empty when read back.

## Terminal result — normal-complete

TLC finished at 13:23:26 UTC on December 6 (22:23:26 JST), after the
reported 14 h 51 min C1 continuation. The wrapper recorded 13:23:29 UTC.
TLC and harness both exited 0. The raw no-error completion banner, final
queue-zero line and complete graph depth agree: **45,723,048 generated,
17,585,261 distinct, zero queued, depth 35**. TLC reported no
`NormalSafety` or `NormalTerminalOutput` invariant violation or deadlock
under the exact configuration. The generated number is TLC's resumed
counter; this is a mixed-JVM checkpoint continuation, not a cold JDK 21
run. TLC's fingerprint collision estimates were `2.7E-5` (calculated) and
`1.4E-5` (based on actual fingerprints). The finite case is not an
arbitrary-peer theorem or a JVM causal diagnosis.

Independent terminal readback with `bash read-result.sh <private-run-directory>`
passed: five model files and all captured files matched their manifests,
and the verifier confirmed both exits, recovery and completion markers,
zero final queue, depth, absence of fatal indicators and zero OOM counters.
The original captures remain at the private path above:

| File | Bytes | SHA-256 |
|---|---:|---|
| `capture/stdout` | 163,905 | `cd52d3264625cf1cbecba9299d9e8f98f331546180bf2104f29804898ba1c573` |
| `capture/stderr` | 0 | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `capture/capture.sha256` | — | `18f2cb9131d6b7ab39a9e0a9c7f7d0ea560d896cfb2c6cf91fcaef5c1e64d7c0` |

No host guard stopped the run. Cgroup peak was 1,610,612,736 bytes with
`max=56240` memory-limit events but `oom=0`, `oom_kill=0` and
`oom_group_kill=0`. Final swap use was 581,632 bytes. The largest sampled
work size was 2,055,292 KiB, below the 3 GiB cap. The known-good input
checkpoint and prior failed captures remain separate; no rerun was used
for acceptance.
