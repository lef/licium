---
Type: REVIEW
Updated: 2026-07-17T19:46:52+09:00
Status: completed
Tags: licium, model, rereview, e61, e66, evaluation-kernel
Description: independent findings反映後のE61–E66 PLANに対するread-only再評価。
---

# E61–E66 Plan Re-review

## Required Checks

### 1. E61 closure外secret sentinelは予測が外れ得るbehavioral testになったか

解消。

fixture shape L130に「Source graphには存在するが選択したDefinition／dependency closureから到達しないsecret sentinel」が追加された。prediction L137に「Definition／dependency closureから到達しないSource factはResultを変えず、secret sentinelを出力しない。この予測はevaluatorがambient Sourceを走査すれば外れる」が追加された。negative identity L154に「closure外Source factをResultへ混入する」が追加された。

これは構成的demonstrationではなく、evaluator実装がambient走査を行えば予測が外れる genuine behavioral predictionである。E55–E60で実績のあるsentinel non-leakage patternに準じており、non-vacuity assertionはShared Acceptance Strategy L389で要求されている。

### 2. E62 fixed handler inventoryはRepository capability descriptionと物理実装能力を分離し、bootstrap消去を主張していないか

解消。

fixture shape L173に「Repository Sourceとは別のharness factとして、SQL evaluatorが実装する固定primitive handler集合を列挙する」が追加された。prediction L180に「capability graphへprimitiveを追加しても、対応するfixed handlerがなければunsupportedのままである」が追加された。negative identity L198に「capability graphの宣言だけでfixed handlerを追加する」が追加された。

candidate output family L190に「fixed handler inventoryとcapability observation evidence」が追加された。

さらにPhysical Boundary Evidence (L200–204) が新設され、「fixed primitive handlersはRepository Source graphではなく、fixture evaluatorのSQLに実装された物理事実である」「この境界はhard-coded bootstrapを除去しない。むしろ、どこにhard-coded behaviorが残るかを観測可能にする」と明記された。bootstrap消去を主張していない。

初回reviewのhigh findingは完全に解消している。

### 3. E63 semantic traversal limitとphysical resource guardは分離されたか

解消。

fixture shape L222が「supported graphだがexplicit evaluation budget内に収まらない」から「Definitionが意味論として明示するbounded traversal limit内に収まらないcomparison case」へ変更された。prediction L227も「budget exhausted」から「semantic traversal limit exhausted」へ変更された。candidate output family L237も「bounded semantic evaluation findings」へ変更された。

Resource Guard Boundary (L246–248) が新設され、「Definitionが指定するsemantic traversal limitだけを本experimentのinputとして扱う。wall time、CPU、memory、executor step count等のphysical resource guardは同じFindingへ混ぜず、本batchの未決事項とする」と明記された。さらに「resource exhaustionが起きた実装はsemantic invalidityを捏造してはならないが、そのproduction error contractは検証しない」というguardrailも追加されている。

semantic inputとresource guardの混同リスクは除去された。

### 4. E64は三role必須を前提にせず、未検証Change-ID型identityを増やさないか

解消。

question L258が「request deliveryの冪等性、同じlogical inputsの再評価、persisted Result参照に必要なidentity roleの最小集合は何か。一つのIDへ潰す案、二role案、三role案を比較し、全roleの採用を前提にしない」へ書き換えられた。

prediction L274に「jj Change-IDに相当する第四の継続identityはfixtureが要求しない限り棄却する」が追加された。negative identity L291に「検証されない継続identityを必須fieldとして追加する」が追加された。

candidate output family L283に「one／two／three-role candidate comparison」が追加された。

KISS Decision Rule (L293–295) が新設され、「三roleの区別を観測できても、三つの永続IDを必須にする結論にはしない。Acceptanceは各roleが必要になる具体的operationを対応付け、operationを持たないroleを採用候補から外す」と明記された。

E64 fixture L266ではexecutor observation metadataが「executor instance identifierとevaluation durationというnon-semantic observation metadata」と具体化されている（初回review low findingの解消）。

### 5. E66はE18／E29との差分をResult／Observation／transition linkageへ限定したか

解消。

E66 question直後のL348に「E18はcomplete state publicationのatomicity、E29はexpected-stateを使うconditional publicationを検証済みである。E66はそれらをpreconditionとし、新たにEvaluation Result、Decision Observation、state transitionのevidence linkageだけを追加判定する」というdelta宣言が追加された。

初回reviewが提案した「Method ClassまたはQuestion直後にdelta宣言を追加する」という最小修正がそのまま適用されている。E18/E29との重複は排除され、E66固有の検証対象が明確になった。

### 6. complete-emptyと他failure statesの境界はAcceptanceで固定可能か

解消。

Shared Acceptance Strategy L391が「missing、explicit empty、complete-empty、unavailable、invalid、incompleteを潰さないcase。complete-emptyの基本shapeはE54から継承し、E61のexplicit-empty Binding graphで再確認する」へ拡張された。

六状態がすべて列挙され、complete-emptyの出自（E54）と再確認場所（E61）が明示されたことで、Acceptance固定時にこれらを区別するcasesを設計できる。

### 7. 修正により新しい矛盾、scope creep、false-greenが生じていないか

新たな矛盾、scope creep、false-greenは検出されない。

以下を個別に確認した。

```
E61 secret sentinel / 確認済み / scope creepなし
確認:
secret sentinelの追加はE55–E60で確立された手法の再適用であり、
E61のMethod Class（information-loss demonstration + replay comparison）を
変えていない。新しいtool、external dependency、Core primitive概念は
追加されていない。sentinel fixtureは既存Source graphへsecret factを
追加するだけであり、fixture構造の拡大は最小限である。
判定: scope creepなし。
```

```
E62 Physical Boundary Evidence / 確認済み / 矛盾なし
確認:
Physical Boundary Evidence (L200–204) は「hard-coded bootstrapを除去しない。
どこにhard-coded behaviorが残るかを観測可能にする」と明記している。
これはHard Boundary 4.2 (No Generic Interpreter Claim) およびRejectable
Overclaims「bootstrap codeを完全にdataへ置換した」(L413) と整合する。
fixed handler inventoryをRepository Sourceとは別のharness factとした点も
Hard Boundary 4.5 (No Ambient Inputs) を遵守している。evaluatorの
hardcoded集合はambient inputではなく、明示されたharness fact（試験装置
としての前提条件）になるためである。
判定: 矛盾なし。
```

```
E63 Resource Guard Boundary / 確認済み / false-greenリスクなし
確認:
semantic traversal limitだけを扱い、physical resource guardをscope外とした
ことで、E63は「Definitionが制限を指定→制限に達した→Finding」という
完結した論理を持つ。resource exhaustionに起因する偽のsemantic Finding
（false-green）はguardrail L248で禁止されている。E63のpredictionが
外れる余地は、cycle detection (L220) やmissing dependency (L221) の
handling shapeが予測と一致しない場合に残っており、全caseが
tautologyにはなっていない。
判定: false-greenリスクなし。
```

```
E64 KISS Decision Rule / 確認済み / 矛盾なし
確認:
KISS Decision Ruleは「operationを持たないroleを採用候補から外す」と述べ、
一方でfixture shapeはone/two/three-role comparisonを含む。三roleの
区別を「観測する」ことと「必須にする」ことを分離しており、
observation結果からの過剰採用を防ぐ構造になっている。
Candidate Logical Shape (Section 3) のrequest_occurrence_refと
result_graph_ref?はE64の比較対象として残っており、三role全てが
candidate shapeに含まれる点はfixture設計と整合する。
判定: 矛盾なし。
```

```
E66 delta宣言 / 確認済み / E18/E29との重複なし
確認:
E66のdelta宣言はE18/E29を前提とし差分だけを検証すると明記している。
E66のfixture shape六casesのうち、「ephemeral ordinary read」と
「accepted Resultを使うHead publication」はE18/E29の上位概念を含むが、
E66が検証するのはResult→Decision Observation→state transitionの
evidence linkageであり、atomicityの再検証ではない。negative identity
L378「transitionとObservationを別々にcommitする」はE18/E29になかった
新しい検証である。
判定: 重複なし。delta宣言により境界が明確。
```

---

## 初回finding disposition整合確認

| Finding | Severity | Disposition | 本文一致 |
| --- | --- | --- | --- |
| E61 behavioral prediction | medium | adopted | ✓ L130, L137, L154 |
| E62 bootstrap誤認 | high | adopted | ✓ L173, L180, L198, L200–204 |
| E63 budget混同 | medium | adopted | ✓ L222, L227, L246–248 |
| E64 Change-ID過剰 | medium | adopted | ✓ L258, L274, L283, L291, L293–295 |
| E65 cache guardrail | low | 変更不要 | ✓ 本文変更なし |
| E66 E18/E29差分 | medium | adopted | ✓ L348 |
| 六状態区別 | medium | adopted | ✓ L391 |
| 循環自己正当化 | low | 変更不要 | ✓ E62強化で間接対応 |
| 非結論明示性 | low | 変更不要 | ✓ 本文変更なし |
| metadata定義 | low | adopted | ✓ L266 |

全十件のfindingについて、disposition記述 (Section 16) と実際の本文修正が一致する。

---

## 残存observation（計画変更を要求しない）

```
E66 / low / Expected Conclusions相当のsectionがない
observation:
E55–E60やPT1–PT5の計画にはExpected Conclusionsまたは類似のsectionがあるが、
E61–E66にはない。Rejectable Overclaims (Section 14) が「何を主張しないか」を
列挙するが、「何を主張し得るか」の事前列挙がない。
judgment:
Rejectable Overclaimsが十分に具体的であるため、Expected Conclusionsの
不在は実験結果を歪めるリスクにならない。各experimentのPredictionsが
事実上の期待結論として機能する。
minimal correction: 不要。
```

---

## 総合判定: 妥当

初回reviewのhigh finding一件および全medium findingが計画本文に反映され、dispositionと本文が一致している。修正により新たな矛盾、scope creep、false-greenは生じていない。計画はAcceptance固定へ進められる。

---

## 既存ファイルの変更

本re-reviewはread-only reviewとして実施した。PLAN-E61-E66.md、e61-e66-plan-review.md、およびその他の既存ファイルを一切変更していない。
