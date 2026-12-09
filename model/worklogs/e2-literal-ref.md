---
Type: WORKLOG
Updated: 2026-07-16T01:30:07+09:00
Status: complete
Tags: licium, model, e2, literal, ref, relation, profile
Description: E2 Literal and Ref Collisionのunderdeterminationと追加情報の比較をappend-onlyで記録する。
---

# E2 Literal and Ref Collision Worklog

## Recording Rule

このWORKLOGはappend-onlyで運用する。訂正時は元entryを残し、後続の`Correction` entryからtimestampと誤記を参照する。共通規則は[Experiment Harness Worklog](harness.md)に従う。

## 2026-07-16T01:29:50+09:00 — Initial five evaluations

### Method Class

`Demonstration` and `Comparison`。

- Demonstration: identical Core pairs cannot reveal whether `x:y` was intended
  as a relation or a literal.
- Comparison: an upper Profile and a typed encoding each add different
  information that can separate those interpretations.

### Core source

Both intent fixtures inserted the same Core pairs:

```text
x y
y payload
```

They differed only in an upper-layer `intended_interpretation` table:

```text
relation fixture: x y ref
literal fixture:  x y literal
```

The auxiliary table is not a third Core column. It makes the two human intents
executable while leaving the Core pair relation unchanged.

### Initial runner result

The first E2 manifest contained five evaluations. Together with E1, the runner
reported:

```text
ok e1-bag-output
ok e1-set-output
ok e1-multiplicity-output
ok e1-delete-pair-output
ok e1-semantic-columns
ok e2-byte-rule-relation-intent
ok e2-byte-rule-literal-intent
ok e2-profile-relation-intent
ok e2-profile-literal-intent
ok e2-typed-value-encoding
10 evaluations passed
runner status=0
```

### Observation 1 — Byte rule with relation intent

The evaluator ignored `intended_interpretation` and joined `pairs.value` to a
known `pairs.id`.

Observed output, status `0`:

```text
byte-rule-edge x y
```

This agrees with the external relation intent.

### Observation 2 — Byte rule with literal intent

The same evaluator over byte-identical Core pairs produced, status `0`:

```text
byte-rule-edge x y
```

This disagrees with the external literal intent. The byte rule cannot observe
the distinction because the distinguishing information is absent from Core.

### Observation 3 — Profile rule with relation intent

Observed output, status `0`:

```text
profile-edge-count 1
```

The evaluator required the upper fixture to mark the pair as `ref`.

### Observation 4 — Profile rule with literal intent

Observed output, status `0`:

```text
profile-edge-count 0
```

The Core pairs remained unchanged, but the Profile supplied enough information
for the evaluator not to construct the edge.

### Observation 5 — Tagged Value encoding

The disposable fixture used `R:` and `L:` prefixes. Observed output, status
`0`:

```text
x L:y literal y
x R:y ref     y
```

The tags made the distinction available in the Value bytes. They also changed
those bytes. `R:` and `L:` are not proposed as a Licium encoding.

### Prediction comparison

All initial predictions matched:

- byte equality alone produced the same edge for both intentions;
- Profile data separated the intentions without changing the Core pairs;
- tagged Value bytes separated them by adding an encoding-level distinction.

### Observation versus interpretation

“The byte rule emitted an edge” is an observation. “That edge is semantically
valid” is not derivable from the source pairs. The relation intent agrees with
the result; the literal intent contradicts it. This is the planned
underdetermination demonstration, not a search for a more elaborate SQL join.

## 2026-07-16T01:30:07+09:00 — Added explicit Core-pair equality checks

### Reason for addition

After the initial five evaluations passed, the worklog description said the
Core pairs were identical, but no dedicated manifest row fixed that fact as
expected output. Two evaluations were appended to the manifest; none of the
initial evaluations were removed or altered.

Added labels:

```text
e2-core-pairs-relation-intent
e2-core-pairs-literal-intent
```

Both use the same expected output:

```text
x y
y payload
```

### Second runner result

The complete E1+E2 run reported all prior labels plus:

```text
ok e2-core-pairs-relation-intent
ok e2-core-pairs-literal-intent
12 evaluations passed
runner status=0
```

This makes the byte-identical Core relation a checked fixture property rather
than only a prose assertion.

## What the observations establish

- Core pairs alone underdetermine Literal versus Ref intent in this example.
- “Value equals an existing ID” is sufficient for a SQL join, not for semantic
  authorization to traverse that join.
- An upper Profile can add interpretation without changing Core pairs.
- A typed/tagged Value can add interpretation by changing the Value encoding.

## What the observations do not establish

- Whether every relation requires an explicit Profile entry.
- Whether Literal/Ref belongs in Core, a Profile, Selector, schema, or another
  layer.
- How Profile identity, version, provenance, scope, or trust is represented.
- Whether a tagged encoding can be canonical, compact, or safe.
- Whether an ID namespace can be constructed so literal collision is
  impossible.
- Which interpretation strategy Licium should adopt.

## Additional information introduced by each strategy

```text
Byte equality only
    additional information: none
    unresolved cost: cannot distinguish the two intentions

Upper Profile
    additional information: pair classification plus Profile identity,
    version, scope, provenance, and application rules

Typed Value encoding
    additional information: a kind tag and decoding rules embedded in or
    associated with Value bytes
```

## Completion assessment

- Same Core source with distinct external intents: complete.
- Byte-rule underdetermination reproduced: complete.
- Profile and typed alternatives compared: complete.
- Added information for each method recorded: complete.
- SQL joinability separated from semantic meaning: complete.
- No interpretation strategy selected: explicitly preserved.

## References

- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [E1 Duplicate and Removal Worklog](e1-duplicate-removal.md)
- [Experiment Harness Worklog](harness.md)
