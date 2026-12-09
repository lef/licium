---
Type: WORKLOG
Updated: 2026-07-17T19:20:00+09:00
Status: active
Tags: licium, model, e51r, definition-graph, evaluation
Description: E51R Definition graph refinementの観測と判断を分離するappend-only worklog。
---

# E51R Definition Graph Worklog

## Prediction

同じSource graphに異なるDefinitionをpinするとConflict／compatibleが分かれ、DefinitionをSourceにする評価も同形Recordで表現できる。特権的Meta classificationは不要である。

## RED Observation

Acceptance freeze後、実装runner不在によりtargeted testはstatus 1となった。これはsemantic failureの観測ではなく、期待値より先にfixtureまたはevaluatorが存在しないことのordering evidenceである。

## GREEN Observation

六relationsがGREENとなった。同じ`heads-grant-retract`を参照する二requestは、異なるDefinition／Constraint refsにより`complete concurrent-identity-result`と`conflict conflict-observation`へ分かれた。Definition validationもSemantics、Definition、Source、Bindingsの同じ四pinsを持った。

## Preliminary Judgment

finite fixtureでは、Definitionを入力にするための特権的Meta classificationは不要だった。これは任意Definitionを実行する汎用interpreterの成立を示さない。

## Negative-control Prediction

concurrency、ambient latest、Meta特例、pin欠落、cross-lineageを混ぜる六変更は、Accepted relationと一致してはならない。

## Negative-control Observation

六mutantsはすべてexpected mismatchとして検出された。source assertionは、同じHeadSetに異なるDefinition refsが二件あること、same-lineage witnessが実在すること、Definition Source targetが実在すること、privileged Meta classificationが0件であることを確認した。

## False-green Correction

初回GREENのDefinition validation queryは対象Definition referencesを検査したが、validator Definition自身が指定するConstraintを十分に消費していなかった。expectedを変更せず、`constraint-known-reference`をDefinition graphから解決する処理と全Evaluation pinの実在assertionを追加した。再実行結果は不変だった。

## References

- [Plan](../PLAN-E51R.md)
- [Acceptance](../ACCEPTANCE-E51R.md)
