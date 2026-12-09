---
Type: ACCEPTANCE
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, acceptance, evaluation-algebra, validator, list, e125, e131
Description: E125–E131のfixture前Acceptance、negative identities、claim boundary。
---

# E125–E131 Acceptance

## Required Evidence

1. operation registryの全semantic candidateはexperiment ID、repository-root相対artifact path、specific
   observed operationを持ち、E48–E124のtracked artifactへ遡る。
2. SQL keyword、Shell command、protocol term、storage actionをsemantic primitiveとして登録しない。
3. primitive deletion mutantは対応する既存frozen witnessを一件以上失敗させる。primitiveごとのwitness
   countをregistryへ記録し、single-witness候補をExit Auditで明示する。
4. cycleとdiamondを含むpositive closureは有限停止し、逆順入力と二fresh runsで同じcanonical relationを返す。
5. positive closureはinput active domain外のdomain valueを生成しない。
6. closure relationは各derived pairにfinite source-edge witnessを持つ。
7. explicit `false`、complete-set absence、incomplete inputによる`Unavailable`を別のoutput identityにする。
8. stratified negative dependencyを受理し、negative edgeを含むdependency cycleをEvaluation前に拒否する。
9. malformed、missing reference、unknown Semantics、unsupported capability、negative cycle、resource excessを
   validation stageとopaque reason tokenへ写す。tokenはcategoryごとに固定し、fresh replayと
   SQLite／POSIX間でbyte-identicalである。
10. unknown schema objectはStored inventoryへ残るがPrepared／Resultを生成しない。
11. rejected Definitionはpartial Resultを残さない。
12. SQLiteとPOSIX implementationはaccepted／rejected set、reason identities、positive closureで一致する。
13. implementation固有Prepared formを比較対象またはRepository authorityにしない。
14. List pressure reportは各representationについてorder、duplicate occurrence、element provenance、concurrent
    editで失う情報と追加義務を列挙する。
15. E131はList representationを採用、拒否、順位付けしない。
16. E1–E124のtargeted semantic regressionsとCS-MD／Shell static gatesがGREENである。

## Negative Identities

| ID | Mutant | Required detection |
|---|---|---|
| EA1 | SQL `JOIN`をそのままCore primitive名にする | registry classification failure |
| EA2 | evidenceのないconvenience operationをrequired primitiveにする | missing witness failure |
| EA3 | closureで新しいdomain IDを生成する | active-domain failure |
| EA4 | `UNION ALL`だけでcycleを評価する | bound／duplicate failure |
| EA5 | explicit falseとabsenceをcollapseする | truth-status mismatch |
| EA6 | incomplete closureのabsenceをfalseにする | expected `Unavailable` mismatch |
| EA7 | mutual negationを実行可能として受理する | validation verdict mismatch |
| EA8 | current Semanticsをpinned revisionへ代入する | reason／replay mismatch |
| EA9 | unknown schemaをPreparedへ昇格する | stage mismatch |
| EA10 | rejected DefinitionのResult rowを残す | partial-result detection |
| EA11 | SQLiteだけnegative cycleを拒否する | cross-executor mismatch |
| EA12 | unordered multivalueがorderを保存すると報告する | List capability mismatch |
| EA13 | typed sequenceがconcurrent mergeを自動解決すると報告する | unsupported-obligation mismatch |
| EA14 | sequence graphのoccurrence identity costを隠す | missing-obligation mismatch |
| EA15 | pressure reportへrecommended／selected／rejected／ranking verdictを混入する | decision-leak gate |

## Claim Boundary

GREENは、有限な既存corpusに必要なoperation候補、finite positive closure、stratified negationの
validation boundary、二つのcheap executorの一致、List候補間の情報差を支持するだけである。
stable language、complete Identity algebra、formal verification、production validator、List採否は支持しない。
