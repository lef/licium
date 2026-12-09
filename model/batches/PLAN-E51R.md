---
Type: PLAN
Updated: 2026-07-17T19:20:00+09:00
Status: active
Tags: licium, model, e51r, definition-graph, evaluation, conflict
Description: E51のmulti-Head観測を、特権的Meta層を持たないDefinition graphとconstraint-relative Conflictへ精緻化するcheap experiment計画。
---

# E51R Definition Graph Refinement Plan

## Goal

完了済みE51のper-Root、typed conflict、explicit projection比較を削除または訂正せず、次の仮説を追加検証する。

```text
E(S, D, G, B) -> R
```

`S` Evaluation Semantics、`D` Definition、`G` Source graph、`B` bindings、`R` Derived graphを同じordinary Repository dataとして参照できる。Definitionを入力にする評価にも特権的`meta` classまたは固定Levelを要求しない。

## Motivation

旧E51の`typed-conflicts`は、`grant-retract`の意味的Conflictと`private-role`の単なるconcurrent Headsを同じrelationへ置いた。後続議論では、concurrencyはRepository state、ConflictはpinされたDefinitionとConstraintに相対的なEvaluation Resultと整理された。

また、IdentityDefinitionだけを特別なobjectにせず、Identity、Constraint、Context、View、Detector、Definition validationをordinary Definition graphへ一般化する方向へ進んだ。これは汎用言語または人間向けS式を採用する判断ではない。

## Method Boundary

- SQLite、POSIX sh、sed、awk、TSVだけを使う。
- source transportは一つの`edge(graph_id, subject_id, predicate, object_value)` relationだけを使う。
- Definition、Constraint、Semantics、Source、Binding、Evaluation Requestを同じedge relationへ格納する。
- expectedをfixture、evaluator、runnerより先に固定する。
- RED、GREEN、negative、REFACTORを別commitにする。
- 旧E51 artifactsと結果は保存する。
- public repositoryは変更しない。

## Evaluation Questions

### Q1 — Constraint-relative Conflict

同じSource HeadSetを異なるDefinition graphで評価し、一方だけがConflict Observationを生成できるか。

### Q2 — Definition as Source

Conflict Definitionを別EvaluationのSourceとしてDefinition validation resultを生成できるか。両Evaluationは同じpin shapeを持てるか。

### Q3 — No Privileged Meta Level

source dataに`meta`、`level-0`、`level-1`、`level-2`などの分類を置かずにQ2を表現できるか。

### Q4 — Pinned Semantics

各結果がSemantics、Definition、Source、Bindingsを明示し、ambient latest semanticsへ依存しない形を保てるか。

### Q5 — Derived Result as Graph

Conflict Observation、compatible concurrent result、Definition validationを同じDerived graph edge shapeへ落とせるか。

## Candidate Fixture

- 同じdelegation lineageについてgrantとretractを持つ二Heads。
- grant／retractをConflictとするConstraintを参照するDefinition。
- 同じmulti-valued factsをConflictとしないDefinition。
- Definition referencesの解決を検査するDefinition。
- graph-to-graph semanticsを指すEvaluation Requests。
- empty Contextを表す明示Binding graph。

## Predictions

- concurrencyだけからConflictは導出されない。
- same HeadsでもDefinition／Constraintが異なればResultは異なり得る。
- Definition validation requestもdomain evaluation requestと同じ四input pinsを持つ。
- Definition graphをSource graphとして扱うための`meta` flagは不要である。
- Result kindが異なってもResult edgesのlogical shapeは同じにできる。

## Non-claims

- 汎用graph interpreter、stable DSL、surface syntaxを実装しない。
- S式を保存形式または人間向け表記として採用しない。
- arbitrary recursion、termination、complexity、totalityを証明しない。
- primitive predicate集合を確定しない。
- executorの物理的な起動点が不要だとは主張しない。
- Definitionを受理するTrust Policy、signature、publicationを確定しない。
- Conflictを検出した全readがRepository writeを行うとは決めない。

## Exit Gate

- Acceptance relationsとnegative identitiesがGREEN。
- 旧E51を含む全回帰がGREEN。
- sourceにprivileged Meta classificationがないことをstatic assertionする。
- same Sourceを異なるDefinitionで評価するnon-vacuous fixtureをassertする。
- CS-MD MUST 0、shell syntax、whitespace、public cleanを確認する。
- 観測、支持される境界、非結論を日英文書へ追記する。

## References

- [E48–E54 Plan](PLAN-E48-E54.md)
- [E48–E54 Acceptance](ACCEPTANCE-E48-E54.md)
- [E48–E54 Results](RESULTS-E48-E54.md)
- [E51 Worklog](worklogs/e51-multi-head-identity.md)
