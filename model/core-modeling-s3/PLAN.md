---
Type: PLAN
Updated: 2026-09-08T23:27+09:00
Status: draft
Tags: licium, modeling, tla, tlc, s3, input-binding, resource-bound
Description: S3の最小TLC試行。S2のT1／T4を有限モデルへ移し、正常探索・欠陥対照・非空虚な到達例を資源上限付きで記録する。
---

# S3: a bounded check/use model / 小さな検査と利用のモデル

## Purpose / 目的

Implement only a projection of S2's T1 and T4: an old pinned read while a new
Head appears, and capability loss between Check and Use. This is not all of S2,
an implementation proof, or a new Core specification. Stop after presenting S3
results; do not automatically start S4 or Rust.

S2の全体ではなくT1／T4の交差に限定する。モデル検査と実装の正しさは別。
正常探索の完了と、欠陥対照で狙った違反が出ることを両方要求する。

## Finite configuration / 有限範囲

- Two peers A/B, two Roots R0/R1, one attempt, one Definition and Receipt dependency tuple.
- Raw inventory is a set of exact Pair facts. Root membership is an explicit finite table, not an implicit current map.
- R0 selects Alice with one support; R1 selects Alicia with two supports. A nonselected secret stays out of Results.
- Publication p1 is received separately and advances the receiving peer's derived Head from R0 to R1. The initially stored R1 is not initially the Head.
- Peers may have unequal knowledge. Delivery can fill a missing input; no deletion, unbounded object generation, work-slot recycling, symmetry reduction, or search-depth/state constraints.
- Open, Check, Use, delivery, and local capability change are separate actions. Evaluation inside Use remains one abstract step, as in S2. No fairness or liveness claim.
- Receipt issuance, Definition validation, full Evaluation algebra, actual backend reads, accepted Effects, multi-Head merge, foreign Result use, cryptography, protocols, and GC are outside this slice.

The exact constants, memberships, actions, invariants and configs must be
committed before model execution. Preserve every failed run and correction;
do not make expected observations follow a mutant's output.

## Expected observations / 実行前の判定条件

| Run | Required checker observation | Required concrete observation |
| --- | --- | --- |
| normal | Full reachable-state exploration finishes without invariant violation; queue empty | Type / input-binding / use-condition / complete Result relations and provenance invariants checked |
| mutant-latest | PinnedInput invariant violation | done request for R0 actually consumes R1 and returns Alicia, not just a differently labeled Result |
| mutant-checked | UseCondition invariant violation | done despite missing capability at the actual Use point; Check previously succeeded |
| witness-old-head | Deliberate NoOldHeadSuccess probe invariant violation | Normal model reaches done for R0/Alice while that peer's Head is R1 |
| witness-capability-failure | Deliberate NoCapabilityFailure probe invariant violation | Normal model reaches typed capability failure after successful Check |

Probe violations witness reachability, not model defects and not liveness.
The normal safety invariants remain enabled in probes. Generic nonzero exit,
parse errors, interruption, or marker names alone never satisfy these rows.
Require the named invariant, a real state trace, and its concrete final state.

## Tools and resource gate / 道具と資源上限

Preflight found no Java on PATH or in the conventional JVM directories.
Use a private cache for third-party executable tools, not a host-wide package
or PATH change. Preserve exact URLs, published checksums, locally computed
SHA-256, runtime version, and acquisition outcome in tracked records. The cache
is reproducible third-party software, not a place for untracked model work.

- TLC: official `tla2tools.jar` v1.7.4, 2,274,532 bytes; upstream SHA-1 `bee4a54f3ee3d4afc347c3240ec2d9e93b075104`. Record SHA-256 after acquisition; SHA-1 alone is not a cryptographic authenticity proof.
- JRE: Eclipse Temurin `17.0.20.1+1`, Linux aarch64 JRE, 45,989,435-byte archive; upstream SHA-256 `b8efcd5acc9109fe8d35bed132499643048a257b4f6042906ece37d03c839d77`.
- Downloads: HTTPS, fixed asset URLs, 60-second timeout per request, 52 MiB per archive cap. No remote install script.
- One JVM / one TLC worker at a time; serial GC, 96 MiB Java heap, 32 MiB code cache, 64 MiB metaspace, 256 KiB Java thread stack, at most one active processor advertised to Java.
- `prlimit`: 768 MiB virtual-address-space ceiling for the single JVM, 30-second CPU time, 8 MiB individual-file ceiling, core dump disabled. Allocation denial / JVM failure is incomplete, never a successful model check.
- Existing E140 resource guard, unchanged: interval 1 second, 45-second wall limit, three sustained pressure samples, load ceiling 2.00, MemAvailable at least 50%, no observed swap activity, at most 8 owned processes, 16 MiB temporary-directory limit. Keep existing PSI checks and owned-session termination / remaining=0 audit.
- JVM runs at nice 15 and idle I/O. No cgroup OOM or host OOM killer as normal control. No simultaneous model runs, automatic limit increase, automatic retry loop, or historical heavy suite.
- All command logs, metrics, statuses, exact model/config hashes and counterexample traces remain in tracked run directories. TLC's visited-state files are disposable checker scratch, not evidence; the existing guard clears only its owned TMPDIR. Keep traces outside it.

The address-space ceiling bounds this single JVM beyond its heap; the guard
also observes the owned session and host pressure. It is not a production
resource-safety proof. If JVM startup cannot fit, stop and document the failure
before changing any bound. Failed/refused/incomplete runs retain their evidence.

## Completion / 終了条件

1. Commit this expected-first plan, then the exact model/configuration and runner before executing them.
2. Preserve tool provenance and pass bounded Java/TLC startup preflight.
3. Complete all five rows above, or explicitly report incomplete rows without claiming S3 complete.
4. Record source mapping to S2, omitted dimensions, healthy and faulty traces, exact commands, counts, elapsed/resource observations and residual proof gaps in Japanese and English.
5. Check new shell glue with ShellCheck and syntax checks, CS-MD with 0 MUST, and `git diff --check`. Do not claim full dev-sh or independent-review acceptance from those checks alone.
6. Commit locally with jj. No public operation, Version assignment/freezing, or push. No next stage automatically.

## Diagnostic addendum — same ceilings

The first model run hit address-space allocation denial during JVM parsing,
with approximately 80% host memory available and no swap activity. Its failure
logs are retained. Subsequent runs set `MALLOC_ARENA_MAX=2` to bound glibc arena
proliferation; the 768 MiB virtual-address, 96 MiB heap, 30-second CPU and
45-second wall ceilings do not change. This is a diagnostic hypothesis, not
a proven diagnosis of every byte of native reservation.

GNU time adds a small supervisor to record the JVM's maximum RSS, CPU time and
file-system output counters. It is not another evaluator. The owned-session
process limit still applies. JVM diagnostic files use the retained run directory;
TLC visited-state scratch remains under the guard's TMPDIR. Pin the TLC seed to 1
as well as fingerprint polynomial 0; no state-space constraint is added.

## References

- [S2 fixed paper model](licium-private:88d3ad6)
- [Existing resource guard contract](licium-private:0266afe)
- [TLC v1.7.4 official release](https://github.com/tlaplus/tlaplus/releases/tag/v1.7.4)
- [TLC checking and error traces](https://tla.msr-inria.inria.fr/tlatoolbox/doc/model/executing-tlc.html)
- [Temurin archive installation](https://adoptium.net/installation/archives)
- [glibc allocation tunables](https://sourceware.org/glibc/manual/latest/html_node/Memory-Allocation-Tunables.html)

The official release and Adoptium API were read before tool selection. Versions
are pinned for this experiment, not recommendations about a universal latest toolchain.

## Execution continuation

The five expected observations completed in normal-002 and the four named
mutant/probe directories. normal-001 remains a separate incomplete allocation
failure. See [the work ledger](TDD.md), [日本語](../../docs/core-modeling-tlc-s3.ja.md)
and [English](../../docs/core-modeling-tlc-s3.en.md) for exact scope and resources.
Document/static closure is recorded subsequently in TDD; no independent review
or S4 execution is implied.

### Raw-evidence formatting exception

The final whole-stage Git whitespace check reports producer whitespace in raw
JVM/TLC diagnostics and trace excerpts. Those bytes are retained unchanged.
Completion item 5's whitespace gate passes for authored source/config/docs;
it does not pass unqualified over the raw artifacts. See TDD's correction.
No global checking rule or semantic expected observation was weakened.
