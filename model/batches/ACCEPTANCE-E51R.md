---
Type: SPEC
Updated: 2026-07-17T19:20:00+09:00
Status: active
Tags: licium, model, e51r, acceptance, definition-graph, tdd
Description: E51R Definition graph refinementのfixture実装前Acceptance contract。
---

# E51R Definition Graph Refinement Acceptance

## Ordering Contract

本書と`expected-*.tsv`をsource fixture、evaluate SQL、runnerより先にcommitする。期待値修正が必要なら旧内容と理由をappend-only ledgerへ残し、implementation commitと分離する。

## Source Contract

sourceは次の一relationだけをauthoritative transportとして使う。

```text
edge(graph_id, subject_id, predicate, object_value)
```

Semantics、Definition、Constraint、domain facts、Bindings、Evaluation Requestはすべてこのrelationへ格納する。`meta`またはLevel分類column／tableを追加しない。

## Accepted Relations

### A1 Evaluation Records

`expected-evaluation-records.tsv`

```text
request_id semantics_ref definition_ref source_graph_ref binding_graph_ref result_graph_ref
```

domain Conflict評価、同じHeadsのcompatible評価、Definition validation評価が同形のpinsを持つ。

### A2 Constraint-relative Results

`expected-constraint-relative-results.tsv`

```text
request_id source_graph_ref definition_ref status result_kind witness_count
```

同じSource graphについて、grant／retract same-lineage Constraintを参照するDefinitionだけが`conflict`となる。

### A3 Definition Validation

`expected-definition-validation.tsv`

```text
request_id evaluated_definition_ref status unresolved_reference_count privileged_meta_flag_count
```

DefinitionをSourceにする評価は、通常評価と同じrequest shapeを使い、privileged Meta flagなしで完了する。

### A4 Result Graph Edges

`expected-result-graph-edges.tsv`

```text
result_graph_id subject_id predicate object_value
```

Conflict Observation、compatible concurrent result、Definition validation resultを同じedge shapeで出力する。Conflict ObservationはSource Roots、Constraint、same-lineage witnessを参照する。

### A5 Definition Dependencies

`expected-definition-dependencies.tsv`

```text
definition_id dependency_role dependency_ref
```

Definition種別ごとの専用source tableではなくordinary edgesから依存を得る。

### A6 Replay Equivalence

`expected-replay-equivalence.tsv`

```text
request_id local_peer_difference_count
```

同じpinsに対する二executor labelのnormalized Result差は0となる。これは独立実装equivalenceの証明ではない。

## Required Expected Rows

### `expected-evaluation-records.tsv`

```text
eval-compatible sem-graph-transform-v1 def-compatible-heads heads-grant-retract binding-empty result:eval-compatible
eval-conflict sem-graph-transform-v1 def-grant-retract-conflict heads-grant-retract binding-empty result:eval-conflict
eval-validate-definition sem-graph-transform-v1 def-definition-reference-check definitions-e51r binding-empty result:eval-validate-definition
```

### `expected-constraint-relative-results.tsv`

```text
eval-compatible heads-grant-retract def-compatible-heads complete concurrent-identity-result 0
eval-conflict heads-grant-retract def-grant-retract-conflict conflict conflict-observation 1
```

### `expected-definition-validation.tsv`

```text
eval-validate-definition def-grant-retract-conflict complete 0 0
```

### `expected-result-graph-edges.tsv`

```text
result:eval-compatible evaluation:eval-compatible result-kind concurrent-identity-result
result:eval-compatible evaluation:eval-compatible source-root r-grant
result:eval-compatible evaluation:eval-compatible source-root r-retract
result:eval-conflict conflict:delegation-1 constraint-ref constraint-grant-retract-same-lineage
result:eval-conflict conflict:delegation-1 result-kind conflict-observation
result:eval-conflict conflict:delegation-1 source-root r-grant
result:eval-conflict conflict:delegation-1 source-root r-retract
result:eval-conflict conflict:delegation-1 witness-lineage delegation-1
result:eval-validate-definition validation:def-grant-retract-conflict evaluated-definition def-grant-retract-conflict
result:eval-validate-definition validation:def-grant-retract-conflict result-kind definition-validation
result:eval-validate-definition validation:def-grant-retract-conflict status complete
```

### `expected-definition-dependencies.tsv`

```text
def-compatible-heads constraint constraint-no-conflict
def-compatible-heads result-template concurrent-identity-result
def-definition-reference-check constraint constraint-known-reference
def-definition-reference-check result-template definition-validation
def-grant-retract-conflict constraint constraint-grant-retract-same-lineage
def-grant-retract-conflict result-template conflict-observation
```

### `expected-replay-equivalence.tsv`

```text
eval-compatible 0
eval-conflict 0
eval-validate-definition 0
```

## Required Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E51R-N1 | Head数が複数ならDefinitionに関係なくConflictとする | `E51R_CONCURRENCY_IS_CONFLICT` |
| E51R-N2 | pinされたSemanticsをambient latestへ置換する | `E51R_AMBIENT_SEMANTICS` |
| E51R-N3 | Definition validation requestへprivileged Meta flagを要求する | `E51R_PRIVILEGED_META_LEVEL` |
| E51R-N4 | Result recordからSemanticsまたはDefinition pinを欠落させる | `E51R_MISSING_EVALUATION_PIN` |
| E51R-N5 | Definition validationだけ別envelope shapeへする | `E51R_SPECIAL_META_ENVELOPE` |
| E51R-N6 | lineageが異なるgrant／retractをConflict witnessにする | `E51R_CROSS_LINEAGE_CONFLICT` |

## Static Assertions

- `source.sql`には`meta-level`、`level-0`、`level-1`、`level-2`というdata valueがない。
- `heads-grant-retract`を参照するEvaluation Requestが二件以上あり、Definition refsが異なる。
- Conflict witness用grantとretractは同じlineageを持つ。
- Definition validationのSource graphには評価対象Definitionが実在する。

## Claim Boundary

GREENが支持するのはuniform graph representationとfinite fixtureの再現可能性である。generic evaluatorの完成、任意Definitionの実行可能性、bootstrap-free physical implementation、stable Definition languageは支持しない。

## References

- [E51R Plan](PLAN-E51R.md)
- [E48–E54 Acceptance](ACCEPTANCE-E48-E54.md)
