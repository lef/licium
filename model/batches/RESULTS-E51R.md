---
Type: RESULT
Updated: 2026-07-17T20:05:00+09:00
Status: confirmed
Tags: licium, model, e51r, definition-graph, evaluation, conflict
Description: E51Rの六relations、六negative identities、Definition graphとconstraint-relative Conflictの支持境界。
---

# E51R Definition Graph Refinement Results

## Verdict

固定済みAcceptanceに対し六relationsと六negative identitiesがGREENとなった。

```text
E(S, D, G, B) -> R
```

Semantics、Definition、Source、Bindingsをordinary graph refsとしてpinし、Resultを同じedge shapeのDerived graphとして表すfinite candidateが成立した。

## Observations

### Concurrency and Conflict

同じ`heads-grant-retract`を二Definitionで評価した。`constraint-grant-retract-same-lineage`を参照する場合だけ一witnessを持つConflict Observationとなり、`constraint-no-conflict`を参照する場合はcompatible concurrent resultとなった。

したがって、複数HeadsはRepositoryの観測事実だが、それだけではConflictにならない。ConflictはpinされたDefinition／Constraintに相対的なDerived Resultとして表現できる。

### Definition as Source

Conflict Definitionを`definitions-e51r` Source graphの評価対象にし、Definition reference validation resultを生成した。このrequestもdomain evaluationと同じSemantics、Definition、Source、Bindings pinsを持った。

sourceには`meta`またはLevel分類がない。Definition、Constraint、Semantics、Request、domain facts、Bindingsは一つのordinary `edge` transportに置かれた。

### Result Graph

Conflict Observation、compatible concurrent result、Definition validationを同じ四列edge shapeへ出力した。Result kind、Constraint ref、Source Roots、same-lineage witness、evaluated Definitionをresult edgesとして保持できた。

## Negative Evidence

次のmutantsはAccepted relationsと一致しなかった。

- concurrencyを無条件Conflictにする。
- pinされたSemanticsをambient latestへ置換する。
- Definition validationへprivileged Meta levelを要求する。
- Evaluation Recordからpinを欠落させる。
- Definition validationだけspecial envelopeへ変える。
- 異なるlineageのgrant／retractをConflict witnessにする。

## False-green Strengthening

初回GREEN後、Definition validationがvalidator Definition自身のConstraintを十分に消費していない点を検出した。expectedを変更せず、validator Constraint、target dependencies、Result statusをDefinition graphから導出し、全Evaluation pinsの実在assertionを追加した。

## Supported

- IdentityDefinitionだけでなくConstraint、validation等をordinary Definition graphへ一般化できるfinite capacity。
- Definitionを別EvaluationのSourceとして扱う同形Record。
- ConflictをconcurrencyそのものではなくDefinition／Constraint-relative resultとして保持する候補。
- Result種別を専用storage relationへ分けずDerived graphとして表す候補。
- logical modelに特権的Meta classまたは固定Definition Levelを要求しない候補。

## Not Supported

- arbitrary Definitionを実行する汎用interpreter。
- stable primitive predicates、Definition language、surface syntax。
- S式の採用。
- recursion、termination、complexity、totality。
- physical executor bootstrapの除去。
- 同じRecord shapeを超えた単一汎用SQL evaluator、またはSemantics／Bindingsの全operational interpretation。
- `edge(graph_id, subject, predicate, object)`をCore schemaまたはTuple採用とする判断。
- Conflict Observationの必須materialization timing。
- Trust、signature、Definition publication、production scale。

## Design Consequence

論理モデルは特権的な`IdentityDefinition` hierarchyではなく、次のuniform evaluation candidateへ進める。

```text
EvaluationRecord {
    semantics_ref
    definition_ref
    source_graph_refs
    binding_graph_refs
    result_graph_ref
}
```

DefinitionについてのDefinitionは新しいMeta object classではない。何をSourceとしてpinしたかにより生じる通常のEvaluationである。

## References

- [Plan](PLAN-E51R.md)
- [Acceptance](ACCEPTANCE-E51R.md)
- [TDD Ledger](TDD-E51R.md)
- [Original E48–E54 Results](RESULTS-E48-E54.md)
- [Exit Audit](EXIT-AUDIT-E51R.md)
- [Final Self Review](reviews/e51r-final-self-review.md)
