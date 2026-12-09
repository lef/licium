---
Type: WORKLOG
Updated: 2026-07-16T01:28:16+09:00
Status: complete
Tags: licium, model, e1, duplicate, removal, bag, set
Description: E1 Duplicate and Removal Semanticsの実行、観測、論理的帰結、未決定事項をappend-onlyで記録する。
---

# E1 Duplicate and Removal Semantics Worklog

## Recording Rule

このWORKLOGはappend-onlyで運用する。訂正時は元のentryを残し、後続の`Correction` entryからtimestampと誤記を参照する。共通規則は[Experiment Harness Worklog](harness.md)に従う。

## 2026-07-16T01:28:16+09:00 — Initial execution

### Method Class

`Demonstration`。完全に同一な二つのoccurrenceを`id,value`だけから区別できないことは、実行結果によって偽になり得る仮説ではない。SQLは二列schemaで観測できるBag、Set、multiplicity、pair単位DELETEを具体化する。

### Fixtures

Source:

```text
duplicate-set alpha
duplicate-set alpha
duplicate-set beta
```

Manifest contained five evaluations:

```text
e1-bag-output
e1-set-output
e1-multiplicity-output
e1-delete-pair-output
e1-semantic-columns
```

### Runner command

```sh
sh model/run-experiments.sh
```

Observed runner output:

```text
ok e1-bag-output
ok e1-set-output
ok e1-multiplicity-output
ok e1-delete-pair-output
ok e1-semantic-columns
5 evaluations passed
runner status=0
```

This is the first positive manifest with multiple evaluators and expected
outputs executed by the new runner.

### Observation 1 — Bag output

Command composition:

```sh
cat model/schema.sql \
    model/experiments/e1-duplicate-removal/source.sql \
    model/experiments/e1-duplicate-removal/evaluate-bag.sql |
sqlite3 -batch -noheader -tabs :memory:
```

Observed output, status `0`:

```text
duplicate-set alpha
duplicate-set alpha
duplicate-set beta
```

The unconstrained SQLite table preserved both identical input rows. This is an
observation about the fixture table, not a requirement that Licium use Bag
semantics.

### Observation 2 — Set projection

Observed output from `evaluate-set.sql`, status `0`:

```text
duplicate-set alpha
duplicate-set beta
```

`SELECT DISTINCT` collapsed the two `alpha` rows. The query demonstrates that a
set-like View is easy to derive. It does not supply a semantic reason to discard
multiplicity.

### Observation 3 — Multiplicity projection

Observed output from `evaluate-multiplicity.sql`, status `0`:

```text
duplicate-set alpha 2
duplicate-set beta  1
```

`GROUP BY id, value` retained the count while discarding any distinction among
the two `alpha` occurrences. A count is more information than a Set and less
information than separately identifiable occurrences.

### Observation 4 — Pair predicate DELETE

The evaluator executed:

```sql
DELETE FROM pairs
WHERE id = 'duplicate-set'
  AND value = 'alpha';
```

Observed remaining output, status `0`:

```text
duplicate-set beta 1
```

Both matching `alpha` rows were removed. The `beta` row remained. This DELETE
is a current-table demonstration, not a proposed Licium remove operation.

### Observation 5 — Exposed semantic columns

Observed output from `pragma_table_info('pairs')`, status `0`:

```text
semantic-columns id,value
```

The model schema exposes only `id` and `value` as declared columns. SQLite may
maintain a physical `rowid`; the experiment boundary explicitly forbids using
it as semantic occurrence identity.

### Prediction comparison

All four executable predictions in the PLAN matched:

- duplicate rows were preserved by ordinary selection;
- `DISTINCT` removed duplicate rows from the result;
- multiplicity was observable with grouping;
- a predicate matching only the duplicate pair removed every matching row.

The fifth item—whether one identical occurrence can be selected without
additional distinguishing information—is not treated as a prediction tested
by enumerating SQL syntax. It is a logical consequence of the two occurrences
having equal values for every exposed semantic column.

### What the observations establish

- A two-column physical relation can represent repeated equal rows.
- Bag, Set, and multiplicity projections are distinct observable choices.
- Pair-wide removal cannot express “remove this one of two equal occurrences.”
- `DISTINCT` in the existing Human fixture is a semantic choice made by that
  evaluator, not a property forced by the source relation.

### What the observations do not establish

- Whether repeated equal pairs have meaning in Licium.
- Whether Licium removal targets current pairs, operations, provenance, or a
  different object.
- Whether `put(ID, Value)` should be idempotent.
- Whether multiplicity must survive Identity generation.
- Whether occurrence identity belongs in Core, Repository operations, or
  nowhere.

### Remaining decision branches

```text
Set semantics
    plausible when equal pair insertion is semantically idempotent and no
    requirement needs independent retraction or provenance per occurrence.

Multiplicity
    plausible when repeated equal observations have aggregate meaning but
    individual origin and retraction do not.

Occurrence or operation identity
    required when two equal assertions must carry different provenance,
    validity, ownership, or independent removal.
```

No branch is selected by E1. A later operation/provenance experiment must
provide the external requirement if occurrence identity is introduced.

### Completion assessment

- Five planned observations have fixed expected outputs: complete.
- The role of `DISTINCT` is recorded as a choice: complete.
- Conditions requiring additional primitives are recorded: complete.
- E1 does not authorize an implementation decision: explicitly preserved.

## References

- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [Experiment Harness Worklog](harness.md)
- [Cheap Semantic Model](../README.md)
