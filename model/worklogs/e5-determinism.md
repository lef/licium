---
Type: WORKLOG
Updated: 2026-07-16T01:38:58+09:00
Status: complete
Tags: licium, model, e5, determinism, equality, fixed-snapshot
Description: E5 fixed-snapshot determinismの四source variant、五shape、predicate順、unordered negative controlをappend-onlyで記録する。
---

# E5 Determinism and Equality Worklog

## Recording Rule

このWORKLOGはappend-onlyで運用する。訂正時は元entryを残し、後続の`Correction` entryからtimestampと誤記を参照する。共通規則は[Experiment Harness Worklog](harness.md)に従う。

## 2026-07-16T01:38:58+09:00 — Initial execution

### Method Class and scope

`Falsifiable behavioral test`。対象は、同じlogical contentをそれぞれfreshなin-memory SQLite databaseへ構築したfixed-snapshot相当の条件に限る。

次は対象外である。

- concurrent mutation during evaluation;
- snapshot acquisition and identity;
- transaction freshness or trusted time;
- cross-process and cross-backend equality;
- canonical binary encoding;
- cryptographic content identity.

### Source variants

Four source scripts represented the same Core Bag:

```text
forward
    ordinary insertion order; duplicate service-name rows adjacent

reverse
    Core pairs, selection rows, provenance rows, and reference rows reversed

transactions
    Core pair insertion split across two committed transactions

duplicate-late
    second equal service-name row inserted after the other unique rows
```

The normalized Core output for all four was:

```text
deployment/d1   service/s1              1
service/s1      organization/missing    1
service/s1      service-name:billing    2
workload/run-42 deployment/d1           1
workload/run-42 sentinel:unselected     1
```

All four `e5-*-logical-source` evaluations matched the same expected TSV. This
checks equal Core multiplicity. Equality of upper fixtures is additionally
exercised by the five candidate-shape outputs, but no independent normalized
dump of every upper table was created.

### Sort keys under test

The five E4 evaluators reused by E5 declare:

```text
Values:      value
Pairs:       id, value
Provenance:  id, value, source_ref
Relations:   record_kind, id, value
Complete:    record_kind, id, value
```

Records of different kinds are not merged under an unstated order. Relations
and Complete use an explicit `record_kind` column.

### Main runner result

Command:

```sh
sh model/run-experiments.sh
```

E5 added 28 evaluations:

```text
20 = four source variants × five candidate shapes
 4 = normalized logical Core outputs
 2 = equivalent predicate orders
 2 = unordered forward/reverse controls
```

Observed E5 labels all reported `ok`, followed by:

```text
64 evaluations passed
runner status=0
```

The total includes 36 E1–E4 evaluations.

### Observation 1 — Values as Set

All four source variants produced the same ordered output:

```text
deployment/d1
organization/missing
service-name:billing
service/s1
```

The two equal `service-name:billing` source rows collapsed because the evaluator
uses `DISTINCT`. This tests Set equality for that candidate, not Bag equality.

### Observation 2 — Pairs and multiplicity

All four variants produced:

```text
deployment/d1   service/s1
service/s1      organization/missing
service/s1      service-name:billing
service/s1      service-name:billing
workload/run-42 deployment/d1
```

Both duplicate rows survived and appeared adjacent under the explicit sort
key. Changing the insertion position of the second duplicate did not change
the ordered output.

### Observation 3 — Provenance

All four variants produced the same five rows. The duplicate source pair joined
the same provenance entry twice:

```text
service/s1 service-name:billing source:catalog
service/s1 service-name:billing source:catalog
```

This output is deterministic for the fixture but also exposes an unresolved E1
question: one provenance row was applied to two indistinguishable occurrences.
The experiment does not establish whether that is the desired provenance
semantics.

### Observation 4 — Relations and path-input order

The reverse source inserted `reference_profile` rows in reverse order. All four
variants nevertheless produced the same ordered Pair and Relation records.

The output preserved the duplicate selected Pair and emitted each interpreted
relation once. This tests evaluator output order under reordered relation
inputs. It does not test alternative graph search algorithms or asynchronous
path discovery.

### Observation 5 — Complete candidate

All variants produced the same ordered output beginning with:

```text
diagnostic service/s1 organization/missing
```

Pair and Relation records followed under `record_kind, id, value`. This shows
that the declared heterogeneous-record sort key is executable for this shape.
It does not show that diagnostic-before-pair is the correct canonical order.

### Observation 6 — Predicate order

Two evaluators exchanged the textual order of these conditions:

```text
selection_profile.selected = 1
pairs.value <> 'sentinel:unselected'
```

Both produced the same ordered Values output. The result supports equivalence
for these pure SQL predicates and fixed input. It does not generalize to
stateful, non-deterministic, or error-producing Selector predicates.

### Observation 7 — Unordered controls

The evaluator with no `ORDER BY` produced different row sequences for forward
and reverse insertion.

Forward observation began:

```text
workload/run-42 deployment/d1
workload/run-42 sentinel:unselected
deployment/d1   service/s1
```

Reverse observation began:

```text
service/s1      organization/missing
service/s1      service-name:billing
service/s1      service-name:billing
```

Both complete unordered outputs have fixed expected TSV files so this SQLite
observation is reproducible. The SQL standard does not promise either order;
the observation is a negative control, not a portable rule that unordered rows
must follow insertion order.

### Observation 8 — Intentional unordered mismatch

The negative self-test evaluated the reverse source without `ORDER BY` but
compared it to the forward unordered expected output.

Command:

```sh
sh model/self-test-determinism.sh
```

Observed diff included removal of the two leading workload rows and addition
of the reverse-leading service rows. Observed markers:

```text
not ok e5-intentional-unordered-mismatch (output mismatch)
ok determinism-negative-control
self-test status=0
```

The inner runner returned status `1`; the outer self-test required the mismatch
and returned `0`.

### Equality levels

```text
Level 1 — semantic Set or Bag equality
    Values candidate: Set equality demonstrated for four variants.
    Other candidates: Bag equality demonstrated, including multiplicity two.
    This does not choose Set versus Bag as the Licium contract.

Level 2 — canonical row order within the fixture
    All five candidates matched one explicitly ordered expected TSV for all
    four variants. The order is fixture-canonical, not yet Licium-canonical.

Level 3 — serialized bytes within the fixture
    runner diff compared exact sqlite3 tab-separated bytes and all ordered
    outputs matched. TSV, SQLite text rendering, and this locale are not a
    canonical Licium encoding.
```

### Prediction comparison

- Explicitly ordered output was independent of insertion order: matched.
- Explicitly ordered output was independent of transaction grouping: matched.
- Duplicate position did not affect ordered Bag output: matched.
- Reordered reference inputs did not affect ordered relation records: matched.
- Reordered pure predicates did not affect Values output: matched.
- Unordered output was not usable as canonical evidence: demonstrated by the
  differing forward and reverse observations and fixed negative control.
- Byte equality required a fixed encoding: matched only for sqlite3 TSV.

### What the observations establish

- The declared sort keys produce repeatable TSV for the supplied fixed logical
  content and four construction variants.
- Set-like and Bag-like candidate outputs can both be tested without silently
  conflating their equality rules.
- Transaction grouping used during fixture construction did not affect these
  post-construction query results.
- Exact TSV comparison can detect missing ordering in this fixture.

### What the observations do not establish

- Source snapshot determinism or snapshot identity.
- Behavior under concurrent writes or different transaction isolation.
- Cross-version SQLite stability.
- Cross-backend semantic or byte equality.
- A canonical relation ordering, encoding, or hash.
- That predicate reordering is safe for a future Selector language.
- Whether duplicate provenance should be duplicated, shared, or separately
  identified.

### Completion assessment

- Insertion, transaction, duplicate, reference-input, and predicate variants:
  complete for fixed fixtures.
- Per-output sort keys explicit and executable: complete.
- Set and Bag results reported separately: complete.
- Semantic, ordered-row, and fixture-byte equality separated: complete.
- Unordered negative control detected: complete.
- Canonical bytes remain undecided: explicitly carried forward.
- Source snapshot determinism remains out of scope: explicitly carried forward.

## References

- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [E4 Identity View Shape Worklog](e4-view-shape.md)
- [Acceptance / Red-team Contract](../ACCEPTANCE.md)
- [Experiment Harness Worklog](harness.md)
