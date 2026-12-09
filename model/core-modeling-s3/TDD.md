---
Type: REPORT
Updated: 2026-09-08T23:27+09:00
Status: active
Tags: licium, modeling, tlc, s3, tdd, evidence
Description: S3のexpected-first履歴、取得、失敗、訂正、実行receiptを加算保存する。
---

# S3 work ledger

## Current closure

S3's five expected observations and the four observer self-tests are complete at
the bounded scope recorded below. This section supersedes the initial Pending
entry, which remains historical. No independent review, full S2 verification,
implementation proof, S4 execution, Rust or public operation occurred.

## Expected-first boundary

- `9e8ce5f1`: PLAN committed before tools, model or executor. Five required observations, fixed scope, resource gate and stop point.
- `36b83fab`: acquisition script committed before downloads. Initial ShellCheck 0.11.0 emitted SC2154 on an assignment inside a trap string. This was not a clean static gate; the command sequence still committed the script. The subsequent correction replaces the trap string body with a named function. No warning suppression.
- `runs/tool-acquisition-001`: JRE and JAR acquired from fixed official asset URLs; published checksums and sizes matched; exact SHA-256 and every extracted runtime file's hash retained. No Java/model execution occurred during acquisition. Private cache is reproducible third-party tooling, not hidden model work.

## Pending

Bounded Java startup, model/runner, all five checker observations, bilingual
results, and final document/static gates remain pending at this entry.

## References

- [Expected-first plan](PLAN.md)
- [S2 fixed model](licium-private:88d3ad6)

## Startup and first model attempt

- `4fcdd4fd` retained exact tool acquisition and bounded Java version evidence. `java-version-001` exited 0 under the original 768 MiB address-space limit. `tlc-help-001` printed TLC 2.19 help and exited 1; help's status is not a model check or a safety failure.
- Before that commit, ShellCheck also caught unquoted empty CDPATH assignments and an unquoted export in preflight.sh. Those were corrected without suppression. The Java version command had already run against that pre-correction draft; it was a startup probe, not model execution. Its actual output remains retained.
- `376c3f66` committed the exact finite model, five configurations, and observer before any model execution. The latest mutant is deliberately confined to the checked R0 branch so the required T1 counterexample is R0→R1, not the opposite early R1→R0 substitution. This choice predates checking.
- `runs/normal-001`: incomplete. The JVM failed during parsing because a native allocation was denied under the 768 MiB address-space ceiling. No model-check result. Guard observed no swap delta or sustained pressure and audited remaining=0. `hs_err_pid251312.log` and `replay_pid251312.log` are preserved alongside the full run logs.
- Next diagnostic changes allocator arena configuration, not the memory/CPU/time ceilings. Do not silently treat normal-001 as a passed run or replace its files.

## Completed bounded checker runs

`c856cac6` changed only the allocator/runner/resource-observation setup, retaining
the model and original resource ceilings. Model blob is
`8c40845182e6cb12828e8700793893b9f5c72198`. All five required runs then completed
their intended observation under the unchanged E140 guard, remaining=0:

| Run directory | Observation | Generated / distinct / queued | JVM elapsed / max RSS KiB |
| --- | --- | --- | --- |
| normal-002 | Safety exploration complete, depth 10 | 3745 / 880 / 0 | 1.74 s / 88616 |
| mutant-latest-001 | PinnedInput violation; R0 request consumed R1/Alicia | 540 / 206 / 119 | 1.65 s / 83284 |
| mutant-checked-001 | UseCondition violation; done with useCap FALSE | 716 / 252 / 135 | 1.55 s / 82028 |
| witness-old-head-001 | Normal model reaches R0/Alice with checkHead R0 and useHead R1 | 710 / 251 / 135 | 1.59 s / 83604 |
| witness-capability-failure-001 | Normal model reaches capability failure after Check; no partial Result | 716 / 252 / 135 | 1.53 s / 81736 |

The four violation runs intentionally stop on a counterexample/probe witness;
their nonempty queues are not full exploration results. Each raw trace has five
states, including Init. TLC safety/probe exits were 12; run.sh classified only
after matching the exact invariant, actual final-state fields, and guard closure.
The first latest counterexample advances Head before Check, not between Check
and Use. Do not silently retell it as the latter: witness-old-head has the actual
Check→Receive→Use ordering. Both raw traces remain authoritative.

## Observer self-test expectations, before implementation

Use retained traces as read-only sources. The unchanged latest trace must be
accepted by observe.awk. Three newly derived controls must be rejected: replace
its actual usedRoot with R0; replace the healthy old-Head trace's View with Alicia;
remove all State headers while retaining the rest of a violation log. Record the
derived inputs and outcomes in a fresh directory. These test the observer, not
new Core properties or additional model explorations.

## Observer execution and documentation

- `bd4b08fc` committed the observer self-test after its expected outcomes. `runs/observer-self-test-001/results.tsv` reports positive 0/0 and wrong-root, wrong-view, no-state 1/1 each. Retained source logs were not changed; derived near-miss inputs are new recorded files.
- Bilingual S3 results distinguish the earliest latest-Root defect trace from the actual healthy Check→Receive→Use interleaving. S1, S2 and DESIGN receive additive progress links; their earlier unstarted statements remain historical.
- The normal model source and five configuration/runner closures have not changed since these successful runs. Later changes are observer self-test and documentation only. No old runtime suites or additional model exploration are claimed.

## Final static and document closure

- ShellCheck 0.11.0 passes all six new shell files. dash, yash and BusyBox sh each pass syntax checks on all six (18 syntax checks, not 18 model runs).
- All seven model/config/runner/observer/guard hashes in each of the five successful run source manifests still match the current tree.
- Initial nine-document cs-lint found one MUST: the English report's Description contained an unquoted colon-space. Quoting it resolved the error; final result is 0 MUST / 225 SHOULD, all CSMD106 link-preference warnings.
- Japanese/English tables have identical five-run counts and resource figures, the same five invariant names, and the same model blob. This is a mechanical correspondence check plus author reading, not translation-equivalence proof or independent review.
- git diff --check passed. Earlier failures, traces, and expected observations were not overwritten. The tool runner's fixed acquisition-manifest path and aarch64-only runtime binding remain explicit portability limits.

## Correction — raw-output whitespace is retained

The preceding unqualified diff-check statement is too broad. Immediately before
`675e3e39`, a working-copy check reported EOF blank lines in three newly tracked
observer state excerpts; the following command in the shell sequence masked its
exit status. A later explicit `git diff --check aa5033ba HEAD` exited 2 for raw
JVM diagnostic whitespace, TLC help whitespace, and seven final-state excerpts.
This is a formatting exception, not a passed full-artifact whitespace gate.

No raw diagnostic or trace bytes were trimmed, and no Git whitespace rule was
disabled. The explicit whole-stage check restricted to authored docs, PLAN/TDD,
shell, AWK, TLA and cfg files exited 0. Retaining raw evidence takes precedence
over normalizing producer formatting; this narrowly qualifies PLAN completion
item 5. The five model observations and their exact source hashes are unchanged.
Final owned-session reinspection found no processes for any of the recorded
Java/TLC sessions. The working tree is committed without a push.
