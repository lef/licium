---
Type: REVIEW
Updated: 2026-09-13T01:48:32+09:00
Status: active
Tags: licium, conformance, implementation, review, checklist
Description: Fresh-context checklist for reviewing the bounded retained-evidence mapper, checker and controls against the accepted model/mapping checkpoint.
---

# Implementation review checklist

Use this only after reading `../MODEL.md`, `../MAPPING.md` and the current
source/run binding. It reviews one retained-S5 adapter; it does not add cases,
change expected meaning or claim a fresh implementation execution.

## Mapper boundary

- [ ] `map-observation.sh CASE_DIRECTORY` receives no expected file, expected
  Root, expected outcome, case verdict or S5 expected/assertion code.
- [ ] Checked, attempted and consumed inputs are read from their distinct raw
  channels. In particular, consumed input is not reconstructed from checked
  input, a Root label, case name, mutation name, selected output or summary.
- [ ] Every input/repository row matches the complete finite dictionary row;
  ID-only, unknown, malformed and duplicate content cannot silently map.
- [ ] Every required file, key, arity, final LF and channel-presence condition
  is validated before output. INVALID emits no partial mapped stdout.
- [ ] Every INVALID retains its exact reason and affected channel, including
  `MISSING_OBSERVATION input.consumed`,
  `MISSING_OBSERVATION raw.stderr` and
  `UNMAPPED_INPUT input.consumed`.
- [ ] Mapper output is the complete declared local relation. Model groups and
  S5-profile groups remain distinguishable; `result.summary`, channel markers,
  hook and raw process captures are not presented as portable Core Result data.

## Checker and partitions

- [ ] The exact interface is
  `check-observation.sh MODEL_EXPECTED PROFILE_EXPECTED ACTUAL`; the mapper
  never reads either expected input.
- [ ] The checker validates expected/actual shape, rejects duplicate or unknown
  groups, verifies the two expected partitions are disjoint, and compares the
  complete union rather than a count, digest or first tuple.
- [ ] All differing relation groups are reported. Profile-only differences are
  labeled as profile differences rather than portable semantic Result changes.
- [ ] `check-continuity.sh ACTUAL` is an independent invariant check; it does
  not replace full expected comparison or supporting-evidence validation.
- [ ] Superseded combined drafts are rejected as runtime expected inputs.

## Six primary mappings and F activation

- [ ] Exactly L, E and F are checked for flatfile and SQLite from the six
  selected final-002 dash directories; no omitted case is implied covered.
- [ ] L and E each match the complete model+profile union and satisfy input
  continuity.
- [ ] F first matches its complete illegal model+profile union. INVALID,
  nonzero, crash, missing trace or a partial R1 observation cannot activate it.
- [ ] After F activation, healthy E comparison reports all expected changed
  groups: `root.attempted`, `input.attempted`, `input.consumed`,
  `result.selected`, `result.provenance` and S5-profile `result.summary`.
- [ ] The independent continuity check rejects F at `INPUT_CONTINUITY`.
  Fault-specific MATCH is never reported as model admissibility.

## Five controls

- [ ] `missing-consumed`: INVALID with consumed channel; no mapped stdout.
- [ ] `wrong-producer`: valid record, same tuple count, only PROVENANCE mismatch.
- [ ] `checked-echo`: the mapped F record alone is altered so consumed facts
  equal checked facts; full F expected rejects only CONSUMED_INPUT.
- [ ] Reporting states explicitly that checked-echo is an output-level observer
  control, not execution of mutated mapper code and not proof that the healthy
  mapper reads the correct source.
- [ ] `missing-stderr`: adapter-profile INVALID with raw.stderr channel; no
  mapped stdout.
- [ ] `id-only-content`: same-ID changed full row is INVALID with
  `UNMAPPED_INPUT input.consumed`; it is not accepted by label.
- [ ] Control artifacts are fresh copies with exact edits recorded; retained S5
  originals and superseded drafts remain unchanged.

## Source, execution and claim boundary

- [ ] A pre-run manifest binds model/profile expected, dictionary, cases,
  mapper/checker/tests and all selected retained inputs. Hashes bind bytes only.
- [ ] Post-run verification rechecks those bindings and records command, raw
  status, guard/resource result, fresh output path and remaining processes.
- [ ] S5 `run-case.sh`, `run-gated.sh`, `verify.sh` and `assert-case.sh` are not
  invoked as the implementation or oracle for this replay.
- [ ] The result is described as mapping/checker execution over retained S5
  evidence, not a fresh S5 run, backend certification, retroactive conformance,
  full J5 discharge, refinement proof or formal proof.
- [ ] Any missing source binding, guard refusal/abort or incomplete artifact is
  reported INVALID/INCOMPLETE and is never converted into MATCH or mutant kill.

## Review disposition

Record source-backed findings for each unchecked or failed item. A clean review
may accept only the declared mapper/checker/control implementation and bounded
replay result. It cannot broaden the accepted MODEL/MAPPING/EXPECTED checkpoint.

## References

- [Model](../MODEL.md)
- [Mapping](../MAPPING.md)
- [Sol model review](SOL-MODEL-REVIEW.md)
