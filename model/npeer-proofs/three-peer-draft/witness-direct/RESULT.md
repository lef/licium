---
Type: EVIDENCE
Updated: 2026-12-05
Status: bounded-witness
Tags: licium, p4, npeer, tlc, nonvacuity
Description: A constructive scheduled reachability witness for three successful executions in a single history.
---

# Three matching completions in one N3 history

One guarded TLC run reached **three different owners with completed, sealed
records**, in order C1 (C), B1 (B), A1 (A). This establishes reachability for
this fixed fixture and history. It is not exhaustion of the unrestricted N3
state space, an independent-history witness, a liveness or general agreement
result, or evidence for three Root writers. It does not change the [earlier
bounded N3 timeout](../run-N3-01/RESULT.ja.md), and does not use or waive the
prior broad `N3Witness` launcher's prerequisite: that launcher was not run.

## Projection and actual trace

[The scheduler](P4N3WitnessDirect.tla) extends the unmodified witness module;
it adds the scheduler index without assigning any candidate variable. Its
initial state is inherited `Init` plus index 0. Each scheduled step invokes
one actual `Next` action: first `Issue`, then for each receiver C, B, A one
remote Root receipt, one remote fact receipt, `DuplicateRoot`, `Open`,
`Apply`, `Resolve`, and `Use`. The projected `ReceiveNew` and `DuplicateRoot`
are allowed `Next` branches at those peers: the selected remote rows are
the inherited `ReceiveRows` and the delivery source initially holds them.
The scheduled slots belong to the original slot domain. At index 22 the
scheduler permits only original `Quiesce`. This suffices for the projection:
dropping the index gives original `Init` and original `Next` or stuttering
at every step, i.e. a behavior of original `Spec`. The reverse inclusion
does not hold. The run stopped at the target before it needed to take
`Quiesce`; no deadlock was reported before the target.

[The config](N3WitnessDirect.cfg) retains healthy `N` constants, both
`NormalSafety` and `NormalTerminalOutput`, and the inherited target
`NoThreeMatchingCompletions`. The only reported invariant violation was
that intentional target, exact TLC and scope exit 12. TLC reported 23
generated, 23 distinct, queue 0, and depth 23 at that stop. Those are
scheduled-trace figures, not an unrestricted completion receipt.

[The read-only consumer](read-trace.py) parsed the raw 23 states, checked
the stepwise deliveries, per-slot phases, distinct request owners, and
unchanged terminal records/seals, and compared the final records with
separately pinned literal fixture and oracle assets. It did not derive
expected values from the candidate or merely read exit 12. Every done
record had the two exact consumed Root rows (`r-d`, `r-e`), the seven
exact consumed member rows, the ten-tuple local inventory, the two exact
result tuples, the same actual 89-byte stdout (SHA-256
`ffb38865f415bbe361a69e8235b78829d04294651f2ac9acda91f71dbdaf4bad`),
zero-byte attempt stderr, status 0, and a full equal seal. The three Use
transitions ended at raw states 9 (C1), 16 (B1), and 23 (A1). A disposable
raw copy with the C request owner changed and a recomputed manifest was
refused on `C1: owner or slot`.

## Execution and custody

- [Source and launcher pin](run.sh): `cecde12651f0f389d272fac5dcede119fff49e54`;
  core inputs `4aaaeb704f3ecc225b82250f54a6cb795af7d385`; inherited N3 and
  witness operators `dc2b7d63f992193b35415c326ec69e09a4aaf59b`; recorder
  `1c98cd5b6fd434ea702f248d8eab236c8f1ddc21`. All eight input digests passed
  readback. All 110 original TLC/JRE tool pins passed before dispatch.
- The no-job E1 reader confirmed the attributed four records (EffectiveCut
  only under the differential `--stretch 2` setting), and the N2 gate
  matched `203441 / 68041 / queue 0 / depth 24`, exit 0 and completion
  banner; neither was rerun here. `sh -n`, ShellCheck, and `git diff --check`
  passed. `cs-query` was not in PATH; the task used the already identified
  source and resolved its input blobs directly by commit and path.
- The [independent custody consumer](read-smoke.sh) refused `smoke-01`:
  the outer shell's `Terminated\n` polluted the child's stderr (11 bytes).
  No Java started on that RED. After the recorder fix, `smoke-02` matched
  all four controls byte-for-byte and exit-for-exit; missing, altered, and
  altered-plus-rehashed replicas were refused. Recorder diagnostics are
  now separate. An intentionally empty file is not treated as missing.
- One sandboxed JVM, one worker/CPU, original heap and seed, no wall limit.
  The checked scope used memory high 640 MiB, max 768 MiB, swap max 0,
  64 tasks, CPU quota 100%. Two quiet checks 30 s apart and the disk gate
  passed. Runner elapsed 4 s after dispatch, peak 146,038,784 bytes,
  all memory event counts zero, swap current zero.
- The owner-private durable receipt is under
  `$HOME/data/licium-fable-second-witness-direct-01`, outside scratch; run
  and raw directories are mode 0700 and raw files mode 0600. No raw bytes
  were taken from disposable scratch or reformatted. Raw stdout is
  2,133,917 bytes, SHA-256
  `09c404f6da793576d471b9a0f7047406dcaba830eaf5483f57bfb11572768991`;
  raw stderr, recorder stderr, and scope stderr are each present and empty.
  The private receipt also contains exit, stream SHA-256 manifest, inputs,
  input and tool manifests, and scope resource readbacks. This note is the
  committed summary, not a substitute for those original streams.

Read back the result without starting any solver, from the repository root:

```sh
python3 model/prepublic-p4-npeer/three-peer-draft/witness-direct/read-trace.py \
  . "$HOME/data/licium-fable-second-witness-direct-01"
```
