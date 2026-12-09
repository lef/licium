---
Type: WORKLOG
Updated: 2026-07-16T01:35:12+09:00
Status: complete
Tags: licium, model, e4, identity-view, shape, selection-exclusion
Description: E4の五つのIdentity View候補、shared Value情報損失、Selection Exclusionをappend-onlyで記録する。
---

# E4 Identity View Shape Worklog

## Recording Rule

このWORKLOGはappend-onlyで運用する。訂正時は元entryを残し、後続の`Correction` entryからtimestampと誤記を参照する。共通規則は[Experiment Harness Worklog](harness.md)に従う。

## 2026-07-16T01:35:12+09:00 — Initial execution

### Method Classes

```text
Comparison:
    Values only
    (ID, Value) pairs
    pairs with provenance
    pairs with interpreted relations
    pairs, relations, and diagnostics

Falsifiable behavioral test:
    Selection Exclusion under fixed source, selection Profile, and evaluator
```

### Fixture boundary

Human, NHI, and Relation sources all used the same Core table:

```text
pairs(id, value)
```

Each source also created separate upper-layer fixture tables:

```text
selection_profile(id, value, selected)
provenance(id, value, source_ref)
reference_profile(id, value, kind)
```

Those tables make the candidate outputs executable. They are not proposed Core
columns.

### Evaluators and sort keys

```text
Values only
    columns: value
    sort key: value

Pairs
    columns: id, value
    sort key: id, value

Provenance
    columns: id, value, source_ref
    sort key: id, value, source_ref

Relations
    columns: record_kind, id, value
    sort key: record_kind, id, value

Complete candidate
    columns: record_kind, id, value
    sort key: record_kind, id, value
```

These are explicit fixture orders for E4 and E5. They do not define canonical
Licium serialization.

### Main runner result

Command:

```sh
sh model/run-experiments.sh
```

Observed E4 labels:

```text
ok e4-human-values-only
ok e4-human-pairs
ok e4-human-provenance
ok e4-human-relations
ok e4-human-complete
ok e4-nhi-values-only
ok e4-nhi-pairs
ok e4-nhi-provenance
ok e4-nhi-relations
ok e4-nhi-complete
ok e4-relation-values-only
ok e4-relation-pairs
ok e4-relation-provenance
ok e4-relation-relations
ok e4-relation-complete
36 evaluations passed
runner status=0
```

The total includes 21 E1–E3 evaluations. All 15 E4 evaluations matched their
expected TSV.

### Observation 1 — Human candidate shapes

Human selected source pairs were:

```text
human/alice employee:E-1007
human/alice shared-value
human/bob   shared-value
```

Values-only output:

```text
employee:E-1007
shared-value
```

The two `shared-value` associations collapsed to one row because this candidate
uses `DISTINCT`. The output cannot show whether one or multiple IDs supplied
that Value.

Pairs output preserved all three associations. Provenance output added:

```text
human/alice employee:E-1007 source:hr
human/alice shared-value    source:shared-registry
human/bob   shared-value    source:shared-registry
```

Human had no interpreted Refs or diagnostics, so Relations and Complete
candidates contained the same three selected pairs with `record_kind=pair`.
This equality is an observation about the fixture, not evidence that those
candidate shapes are generally equivalent.

### Observation 2 — NHI candidate shapes

NHI selected pairs:

```text
runtime/run-42 image:sha256:1111
runtime/run-42 session:session-88
```

Values-only output retained the two Values but dropped `runtime/run-42`.
Provenance output distinguished their origins:

```text
runtime/run-42 image:sha256:1111 source:build-attestation
runtime/run-42 session:session-88 source:runtime-observation
```

NHI had no interpreted Refs or diagnostics, so Relations and Complete again
added no information beyond tagging selected pairs as `pair`.

No durable User or Directory Entry primitive was introduced to represent the
runtime.

### Observation 3 — Relation candidate shapes

Values-only output:

```text
deployment/d1
organization/missing
service-name:billing
service/s1
```

This output did not preserve which ID owned each Value or which Values were
interpreted as Refs.

Pairs output:

```text
deployment/d1   service/s1
service/s1      organization/missing
service/s1      service-name:billing
workload/run-42 deployment/d1
```

Relations output retained the selected pairs and added these interpreted
relations:

```text
relation deployment/d1   service/s1
relation service/s1      organization/missing
relation workload/run-42 deployment/d1
```

Complete output additionally contained:

```text
diagnostic service/s1 organization/missing
```

The diagnostic records that a selected and interpreted Ref has no target ID.
The pair and relation rows alone cannot express that completeness condition.

### Observation 4 — Shared Value Across IDs

The Human Values-only candidate collapsed two source associations into one
`shared-value` row. The Pairs candidate preserved:

```text
human/alice shared-value
human/bob   shared-value
```

This reproduces the planned information loss. It does not by itself reject
Values-only: a purpose may intentionally treat the Value set as the Identity
and discard source association.

### Observation 5 — Positive Selection Exclusion

The source fixtures contained these unselected sentinels:

```text
sentinel:human-secret
sentinel:nhi-debug-log
sentinel:relation-internal-log
```

None appeared in any of the 15 expected outputs. Because all evaluator outputs
matched those exact TSV files, an extra sentinel row would have failed the
main runner.

### Observation 6 — Negative Selection Exclusion control

The fixed negative source contained:

```text
selection-test allowed-value
selection-test sentinel:must-not-appear
```

Its evaluator intentionally ignored selection and returned both rows, while
expected output contained only `allowed-value`.

Command:

```sh
sh model/self-test-selection-exclusion.sh
```

Observed diff:

```diff
 selection-test allowed-value
+selection-test sentinel:must-not-appear
```

Observed markers:

```text
not ok e4-intentional-selection-mismatch (output mismatch)
ok selection-exclusion-negative-control
self-test status=0
```

The inner runner returned status `1`; the outer self-test required that status
and marker, then returned `0`.

### Prediction comparison

- Values-only lost source association for shared Values: matched.
- Pairs retained source association: matched.
- Provenance added information not recoverable from pairs alone: matched.
- Relation interpretation added edge classification: matched.
- Diagnostics distinguished a dangling selected Ref: matched.
- Fixed evaluators excluded all three sentinels: matched.
- An evaluator ignoring selection caused a detected mismatch: matched.

### What the observations establish

- The five candidate shapes preserve different information.
- One candidate shape can be applied mechanically to Human, NHI, and Relation
  fixtures without changing the Core pair schema.
- Values-only plus `DISTINCT` can collapse multiple source associations.
- Relation and diagnostic records cannot be reconstructed from selected pairs
  without interpretation and completeness inputs.
- Exact expected outputs detect explicit sentinel inclusion in this harness.

### What the observations do not establish

- Which candidate shape is Digital Identity.
- Whether source ID belongs inside Identity or only its construction evidence.
- Whether provenance belongs in Identity, Repository metadata, or an external
  evidence system.
- Whether every selected Ref must appear as a separate relation record.
- Whether diagnostics are part of a result or an error channel.
- Confidentiality, noninterference, authorization safety, timing behavior, or
  temporary-storage secrecy.
- A canonical encoding for any candidate shape.

### Completion assessment

- Five shapes compared on the same domain fixtures: complete.
- Information loss recorded per candidate: complete.
- Human, NHI, and Relation use the same evaluator shapes: complete.
- Shared Value Across IDs expected outputs are fixed: complete.
- Positive Selection Exclusion passes for all three domains: complete.
- Negative control is detected with runner status `1`: complete.
- Selection Exclusion scope remains fixed and narrow: explicitly recorded.
- No candidate shape selected: explicitly preserved.

## References

- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [E3 Traversal Worklog](e3-traversal.md)
- [Experiment Harness Worklog](harness.md)
