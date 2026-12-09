---
Type: WORKLOG
Updated: 2026-07-16T01:32:17+09:00
Status: complete
Tags: licium, model, e3, traversal, dangling, cycle, spurious-edge
Description: E3 traversalのcycle終了、dangling diagnostics、depth cutoff、spurious edgeをappend-onlyで記録する。
---

# E3 Dangling References and Cycles Worklog

## Recording Rule

このWORKLOGはappend-onlyで運用する。訂正時は元entryを残し、後続の`Correction` entryからtimestampと誤記を参照する。共通規則は[Experiment Harness Worklog](harness.md)に従う。

## 2026-07-16T01:32:17+09:00 — Consolidated execution

### Method Classes

```text
Falsifiable behavioral test:
    cycle termination
    depth-bound cutoff reporting
    spurious-edge distinction under the supplied Profile

Demonstration:
    reachability-only byte rules erase dangling intent

Comparison:
    complete, partial-with-diagnostics, and invalid result policies
```

### Source topology

The composite source contained:

- `self -> self`;
- `cycle2/a -> cycle2/b -> cycle2/a`;
- `cycle3/a -> cycle3/b -> cycle3/c -> cycle3/a`;
- `path/start -> path/middle -> missing/node`;
- `branch/start` with one valid and one dangling branch;
- `spur/start -> spur/middle`, followed by a literal whose bytes equal the
  existing ID `spur/target`;
- `spur/target -> sensitive-value` as literal data.

An upper `reference_profile` classified intended Ref and Literal pairs. It was
kept separate from the two-column Core fixture.

### Execution history

The first run added seven E3 evaluations and reported all E1–E3 labels through
`e3-spurious-profile-selected`:

```text
19 evaluations passed
runner status=0
```

After that run, two isolated dangling-path comparisons were appended. No
earlier E3 evaluation was removed. The consolidated command was:

```sh
sh model/run-experiments.sh
```

The consolidated run reported:

```text
ok e3-profile-closure
ok e3-dangling-diagnostics
ok e3-depth-bound
ok e3-spurious-byte-reachable
ok e3-spurious-profile-reachable
ok e3-spurious-byte-selected
ok e3-spurious-profile-selected
ok e3-dangling-byte-reachable
ok e3-dangling-profile-reachable
21 evaluations passed
runner status=0
```

The count includes five E1 and seven E2 evaluations. All nine E3 evaluations
matched their expected outputs.

### Observation 1 — Profile-aware closure and cycle termination

The recursive query used `UNION`, not `UNION ALL`, over `(root, id)`. Observed
closure:

```text
branch/start branch/missing
branch/start branch/start
branch/start branch/valid
cycle2/a    cycle2/a
cycle2/a    cycle2/b
cycle3/a    cycle3/a
cycle3/a    cycle3/b
cycle3/a    cycle3/c
path/start  missing/node
path/start  path/middle
path/start  path/start
self        self
spur/start  spur/middle
spur/start  spur/start
```

The self-loop, 2-node cycle, and 3-node cycle each reached a finite fixed set
and the query returned status `0`. This establishes termination for these
finite fixtures under this `UNION` query, not for arbitrary evaluators or
unbounded input sizes.

The closure includes `missing/node` and `branch/missing` because the Profile
states that those Values are Refs. Inclusion in the reachable identifier set
does not imply that a target record exists.

### Observation 2 — Dangling diagnostics

Observed diagnostic relation:

```text
dangling-ref branch/start branch/missing
dangling-ref path/middle  missing/node
```

The diagnostic query compared Profile-declared Refs with known IDs. Cycles did
not appear as dangling. The valid branch remained reachable while its sibling
was diagnosed separately.

### Observation 3 — Explicit depth bound

The bound was one edge from `cycle3/a`. Observed relations:

```text
cutoff  1 cycle3/b->cycle3/c
visited 0 cycle3/a
visited 1 cycle3/b
```

The query terminated and made the untraversed next edge explicit. Without the
`cutoff` relation, the same visited rows could be mistaken for a complete
closure.

The chosen bound and output shape are fixture choices, not a proposed Licium
traversal contract.

### Observation 4 — Spurious edge under byte equality

Byte-equality reachability produced:

```text
spur/middle
spur/start
spur/target
```

Selected pairs from those reachable IDs were:

```text
spur/middle spur/target
spur/start  spur/middle
spur/target sensitive-value
```

Because `spur/middle:spur/target` matched an existing ID, the byte rule created
an edge despite the external literal intent. That extra edge admitted
`sensitive-value` into the selected result.

### Observation 5 — Spurious edge under Profile interpretation

Profile-aware reachability produced:

```text
spur/middle
spur/start
```

Selected pairs were:

```text
spur/middle spur/target
spur/start  spur/middle
```

The literal pair remained selected data belonging to `spur/middle`, but it was
not traversed. `spur/target` was not reachable and `sensitive-value` was absent.
The expected TSV would fail if either extra row appeared.

This is Selection Exclusion only under the fixed source, fixed Profile-aware
evaluator, and fixed start ID. It is not a confidentiality proof.

### Observation 6 — Dangling intent erased by byte rule

For `path/start`, byte-equality reachability produced:

```text
path/middle
path/start
```

Profile-aware reachability produced:

```text
missing/node
path/middle
path/start
```

The Core source pair `path/middle:missing/node` exists in both evaluations. The
byte rule did not traverse it because `missing/node` is not a known ID. From the
byte-rule reachability output alone, an intended dangling Ref is
indistinguishable from a non-reference literal.

### Result-class comparison

```text
Reachability only, ignoring Profile intent
    can be labelled complete by an evaluator while silently erasing dangling
    intent; E3 shows why that label would be unsupported.

Partial with diagnostics
    preserves reachable results and separately reports two dangling Refs; this
    is the richest result actually materialized in E3.

Invalid
    could reject the whole result whenever diagnostics are non-empty; E3 did
    not choose or implement this policy because the observation alone does not
    justify discarding valid branches.
```

### Prediction comparison

- `UNION` closure terminated for all supplied cycles: matched.
- reachability-only byte evaluation erased dangling intent: matched.
- the depth-bound evaluator distinguished cutoff from full closure: matched.
- byte equality traversed the spurious edge: matched.
- Profile interpretation did not traverse the literal pair: matched.

### What the observations establish

- Cycle presence does not itself imply evaluation failure.
- Termination and completeness are separate properties.
- A dangling Ref requires interpretation information beyond known-ID byte
  equality if it is to remain observable.
- A valid and dangling branch can coexist in one partial result.
- E2 underdetermination can create an extra traversal edge and alter selected
  output.

### What the observations do not establish

- Which result class Licium should expose.
- A general traversal complexity or termination bound.
- Whether missing targets are errors, delayed data, external references, or
  allowed literals.
- Whether Profile declarations are trusted or correct.
- Whether depth bounds belong to Selector, parameters, Profile, or backend.
- Confidentiality or authorization safety beyond the fixed expected outputs.

### Completion assessment

- All planned topology classes executed and terminated: complete for fixtures.
- Reachable results and diagnostics have separate expected outputs: complete.
- Cycles and evaluation failure remain distinct: complete.
- Information lost by silent partial success is recorded: complete.
- Spurious byte edge and Profile-aware exclusion are reproduced: complete.
- No result-class design decision was inferred: explicitly preserved.

## References

- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [E2 Literal and Ref Worklog](e2-literal-ref.md)
- [Experiment Harness Worklog](harness.md)
