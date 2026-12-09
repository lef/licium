---
Type: HANDOFF
Updated: 2026-09-13T01:40:00+09:00
Status: active
Tags: licium, conformance, continuity, resume
Description: Current task pointer for the bounded retained-evidence conformance pilot.
---

# Resume: conformance-pilot

Read AGENTS/README/DESIGN and the domain binding, then [PLAN](PLAN.md),
[MODEL](MODEL.md), [MAPPING](MAPPING.md), [WORK-LOG](ops/WORK-LOG.md).
Verify actual Git/jj and raw evidence before acting. This file is an index,
not proof of execution, source identity, permission or absence of live work.

Initial checkpoint: private main `69a9c3c4ae0ac1e81171ed69c1971594f6d66745`.
Current stage: model/mapping preparation and Sol review; no new tests launched.
Expected/code checkpoint and execution record will be appended before launch.

Owners: Astra MODEL/PLAN/expectation meaning; Sol independent review;
Luna only explicitly delegated mapping implementation/commands/evidence.
Allowed task paths: `model/conformance-pilot/`, old draft additive routing,
new bilingual docs and DESIGN entry. User `.codex/config.toml` untouched.
Old source/expected/runs, public sibling, Rust, TLC and live S5/S8 reruns are
outside this packet. No Version or new goal is being enacted.

Next: finish mapping/expected review, commit before implementation. Do not
follow the superseded P1–P5 queue in `experiment-contract`.

For interrupted execution, retain partial artifacts, locate the exact task
and source/run record, and distinguish running/completed/incomplete/unknown.
No stale pane/PID or chat summary authorizes cleanup or rerun. Fresh output is
mandatory; guard abort/refusal is not a semantic result. Commit useful source
and evidence, then private push/readback; do not auto-create another goal.

## Construction RED correction (2026-09-13T02:00:38+09:00 JST)

The first construction run is invalid as a RED claim: the spec asserted the stub
failure and therefore reported 2 examples/0 failures. Astra additionally
identified a wrong retained-case relative path and a checker invocation that
passed a directory instead of a mapped actual file. Sol owns the correction.
The run's source-before/source-after hashes differ because the spec was edited
after that invalidating run; this is not source-stable successful evidence.
Do not rerun until the corrected source is independently reviewed and a fresh
construction-red packet is authorized.

## Construction RED 002 captured (2026-09-13T02:07:10+09:00 JST)

Astra reviewed the raw output, command log and resource metrics and confirmed
this as a valid construction RED, not a Core defect. The mapper layer returned
status 1 with `INVALID<TAB>UNIMPLEMENTED`; ShellSpec's one example failed on
three assertions with that same cause; the outer guard/pipeline status was
101. Source-before/source-after evidence compares equal. Raw evidence is
retained under `runs/construction-red-002/`. No GREEN run is authorized yet.

## Preservation correction (2026-09-13)

The retained `construction-red-001` manifests compare equal (`cmp` exit 0),
and both bind the original bad-spec blob from `893a358…`, not the later
corrected spec. The run remains invalid because it reported 2 examples/0
failures while asserting the stub failure. The prior statement that the
manifests differ is retained as historical narrative only. Exact evidence is
in [`ops/preservation-001/`](preservation-001/) and
[`CONSTRUCTION-001-PRESERVATION.md`](CONSTRUCTION-001-PRESERVATION.md).

## Candidate pilot closure (2026-09-13T02:54:54+09:00 JST)

Candidates 001–005 are retained under `runs/`. 001–004 are separate fresh
diagnostic directories with concrete setup/path failures; this extra sequence
is disclosed as a packet deviation, not an internal retry loop. Candidate005
completed 8 ShellSpec examples with 0 failures: construction 1, pilot 1,
shape controls 6. The semantic inventory was six primary retained observations
and five controls. The 174-entry evidence check passed and source/expected
before-after hashes compare equal. The guard was valid but its first owned-
process sample was 27 and transient; no sustained-limit claim is made. Root
must review `REPORT.md` and raw evidence before final acceptance or push.
