---
Type: REVIEW
Updated: 2026-07-17T19:42:39+09:00
Status: completed
Tags: licium, model, review, e61, e66, evaluation-kernel
Description: E61–E66 Evaluation Kernel Contract PLANに対する独立critical review。
---

# E61–E66 Evaluation Kernel Contract Plan Review

## Findings

```
E61 / medium / pinned closure demonstrationの予測外れ余地が狭い
consequence:
E61のpredictionsは四件あるが、うち三件（direct pinsだけでは不十分、
missingとemptyの同一視は区別を失う、ambient fallbackはreplayを変える）は
closureの定義から論理的に導かれる性質であり、fixtureが反証し得る予測では
ない。四件目（sufficient input setから必要十分性は証明しない）も自明である。
Method Classが「information-loss demonstration」であること自体は正直だが、
E61の全fixtureが構成的demonstrationに終わる場合、E61は必ずGREENになる
tautologyになり得る。
minimal correction:
E61へ一件以上の「予測が外れ得るbehavioral prediction」を追加する。
例：「Semantics refのdependency closureに含まれないが、Source graph内に
存在する事実はEvaluation Resultを変えない」をpredictionにし、これが
実際に変わるfixtureが存在するかを試す。あるいは、closure completeness
判定がfalse positiveを出すcaseをpredictionに含める。
```

```
E62 / high / physical executor bootstrapのdata消去誤認リスクが不十分に防がれている
consequence:
E62のprediction L175「data上のcapability claimだけでphysical implementation
の存在を証明しない」は正しいが、その保証がfixture上どう検証されるかが
不明確である。fixture L169は「capability descriptionはordinary Source graphに
あるが、実装能力そのものを偽装できないcase」を挙げるが、何が「偽装できない」
ことを検出するのかの操作的手順が記述されていない。
Hard Boundary 4.2はgeneric interpreter claimを禁止し、4.3はMeta objectを
禁止するが、E62のexecutor capability descriptionがData graphに存在する以上、
executorの物理実装能力との対応が「fixtureのSQL evaluatorが持つhardcoded
primitiveの集合」に暗黙に依存する。この暗黙依存が明示されないと、
data上の宣言と物理能力の分離を達成したように見えて、実際にはSQL evaluator
のSELECT文にhardcodeされた能力がambient inputになる。
minimal correction:
E62のcompletion evidenceに「SQL evaluatorがhardcodeしたprimitive集合を
明示的に列挙し、capability graphの宣言と一致することを手動確認する。
evaluatorのSQL文を変更しない限りcapability graphの追加だけでは新能力を
得られないことをnegative identityで確認する」を追加する。
```

```
E63 / medium / evaluation budgetがsemantic inputとresource guardを混同する余地
consequence:
E63 fixture L209に「supported graphだがexplicit evaluation budget内に収まらない
comparison case」がある。budgetがDefinitionのsemantic inputである場合、budget
超過はDefinition-relativeな意味論的判断であり、Resultの一部である。budgetが
executor resource guardである場合、budget超過は外的制約であり、Resultの
意味論ではない。E63はこの二面を区別せず「bounded evaluation findings」として
同じResult graphに載せる。
prediction L214で「budget exhaustedは別Findingである」とだけ述べるが、
そのFindingがsemantic input不足（budget以内では解が不完全）なのか、
resource制限（十分な計算資源があれば解ける）なのかを区別しない。
minimal correction:
E63のfixture shapeに、semantic budgetとexecutor resource guardを別fieldsで
提示するcaseを追加する。あるいは、本batchではbudgetをsemantic input候補
としてのみ扱い、executor resource guardは未決事項と明記してscopeを限定する。
```

```
E64 / medium / jj Change-ID analogyが三つのidentity roleを不要に複雑化する危険
consequence:
E64はrequest occurrence、logical input equivalence、persisted Result identityの
三roleを分離する。これ自体は概念的に正しいが、jj Change-ID analogyが
「継続identity」という第四の概念を暗示する（L241「Change-IDに似た継続identity
がEvaluationに必要か」）。E64のfixtureには実際にはChange-IDに対応する
caseがなく、questionで言及されるが検証されない。
さらに、三roleの分離はKISS原則との緊張がある。E51RのEvaluationRecordは
semantics_ref、definition_ref、source_graph_refs、binding_graph_refs、
result_graph_refという五refsで構成され、occurrence IDやlogical equivalence
keyを持たない。E64が三つのidentity roleを追加すると、Record fieldが8以上
になり得る。E64のprediction L256「persisted Result refはrequest occurrence ref
またはlogical input keyのaliasではない」が成立しても、三つとも必要である
ことは証明されない。
minimal correction:
E64のquestionを「三role全てが必要か」から「最小限どのroleが必要か」へ
修正する。Change-ID analogyはreview questions (L399) にあるとおり検証し、
不要と判定された場合に明示的に棄却する手順をprocedureに含める。
```

```
E65 / low / cache実装がCore primitiveに昇格しないことのguardrailは十分
consequence:
E65はcacheをCore論理contractの外に置くことを明確に意図しており、
Hard Boundary 4.2–4.6がそれを補強する。prediction L297「SQLite一致から
Spannerその他backend equivalenceは証明しない」もoverclaim防止として
適切である。Rejectable Overclaims L389「cache、queue、process、microservice
topologyがCore contractになった」も明確。
ただし、E65のfixture L290「cached executionがunselected private valueを
保持しているcase」はcache実装の内部状態を前提にしており、論理contract外
のmoduleの内部仕様をfixtureに含めることになる。これはcache non-leakage
の検証として有意義だが、cacheの存在をContract layerに仮定するedge caseで
ある。
判定:
現状のguardrailは実質的に十分である。fixture L290は「cache内部にsecret
があるならば」という条件付きであり、cacheがなければ該当caseは空になる
ため、Core primitiveへの昇格にはならない。
minimal correction: 不要。observation as-is。
```

```
E66 / medium / E18／E29との差分が暗黙的
consequence:
E18はatomic publicationを、E29はconditional audited publicationを検証した。
E66のquestion L322–323は「ordinary readをwriteにせず、ResultをRepository
state transitionに使うときだけEffect RequestとDecision Observationをatomicに
残せるか」であり、E18／E29との差分は「ResultとDecision Observation間の
linkage」である。
この差分はreview request Q7が正しく指摘している。E66のfixture shape
L326–331はephemeral read、accepted Result publication、rejected Result
observation、stale precondition、retry、unavailable/incomplete Result transitionの
六casesを持つが、E18/E29との構造的差分（「何が新しいか」）が明示されて
いない。E66がE18/E29の結果を前提にして差分だけを検証するのか、
E66が独立にatomicityを再検証するのかで、fixtureの設計が変わる。
minimal correction:
E66のMethod ClassまたはQuestion直後に「E18はcomplete state atomicity、
E29はconditional CAS publicationを検証済み。E66はそれらを前提とし、
新たにEvaluation Resultとstate transitionの間のDecision Observation linkageを
検証する」というdelta宣言を追加する。E18/E29の結果をE66のprecondition
として明示することで、重複と差分を分離する。
```

```
E61–E66全体 / medium / missing、empty、unavailable、incomplete、invalid、complete-emptyの六区別が実行可能かの保証が弱い
consequence:
review request Q8が問う六状態区別のうち、PLANで明示的にfixtureへ含まれる
のはE61のmissing vs explicit empty (L128, L134)、E63のmissing dependency
(L208)、E66のunavailable/incomplete Result (L331) である。しかし、invalid
はE62のunsupported primitive Finding (L174) として現れるだけであり、
complete-emptyは直接言及されない。
E54 resultsでcomplete-empty、unavailable、incomplete等を区別したことは
前提だが、E61–E66がそれを六casesとして独立にfixtureへ含めるかは不明確。
Shared Acceptance Strategy L365が「missing、empty、unavailable、invalid、
incompleteを潰さないcase」を要求するが、complete-emptyが列挙にない。
minimal correction:
Shared Acceptance Strategy L365にcomplete-emptyを追加する。あるいは
complete-emptyがE61–E66で新たに検証する必要がないなら、E54 resultから
継承する旨を明記する。
```

```
E62 / low / Definition/Semantics/capability descriptionの循環自己正当化リスク
consequence:
review request Q9が問う循環的自己正当化について。E62ではDefinitionが
primitiveを要求し、executorがcapabilityを提示し、resolution resultを出す。
capability descriptionはordinary Source graphに置かれる（L169）。
Definitionもordinary graph dataである（Hard Boundary 4.3）。
Semanticsもordinary graph dataである（E51R）。
これは「data上のgraphだけで、そのgraphを処理する能力を記述する」という
構造であり、自己参照的になる余地がある。しかしE62のprediction L175が
「data上のcapability claimだけでphysical implementationの存在を証明しない」
と明言し、negative identity L190が「Definition dataが能力を宣言すれば
実装済みとする」ことを禁止している。この組み合わせは循環を十分に防ぐ。
minimal correction: 不要。guardrailは十分。ただし上記E62 high findingの
「SQL evaluator hardcoded primitiveの明示列挙」がこの防御を強化する。
```

```
E61–E66全体 / low / batchが決めない設計判断の明示性
consequence:
review request Q10が問う「通しても決めない設計判断」は、Rejectable
Overclaims (Section 14) と各Hard Boundary (Section 4) で網羅的に列挙
されている。generic interpreter、canonical bytes、cache topology、
general termination、authorization correctnessの非結論が明示されている。
E51R/E55-E60のNot Supportedとの整合性もある。
minimal correction: 不要。
```

```
E64 / low / executor observation metadataの定義欠如
consequence:
E64 fixture L249に「同じinputsだがexecutor observation metadataだけが異なる
case」がある。しかしexecutor observation metadataが何を含むかの定義が
PLANにない。wall clock、process ID、evaluation duration、memory usage等が
候補だが、Hard Boundary 4.5がwall clockをambient inputにしないと述べるのみ。
metadataの具体的fieldsが未定義のままfixtureを作ると、metadata比較の
negativeが意味を持たなくなる。
minimal correction:
E64のfixture shapeにexecutor observation metadataの最小候補（例：
evaluation duration、executor instance identifier）を列挙する。
あるいは「metadataの内容はAcceptance固定時に最小限定義する」と明記する。
```

---

## Review Questions回答

### Q1: E61のclosureは定義から当然に導かれる実演だけになっていないか

上記findingの通り、予測外れ余地が狭い。Method Classが「information-loss demonstration」であることは正直だが、一件以上のbehavioral predictionを追加すべきである。

### Q2: E62はphysical implementationのhard-coded boundaryを隠していないか

上記high findingの通り、SQL evaluatorのhardcoded primitiveがambient inputになるリスクがある。capability graphの宣言追加だけでは新能力を得られないことのnegative identityが必要。

### Q3: E63のbudgetは意味論とresource limitを不必要に混ぜていないか

上記findingの通り、semantic budgetとexecutor resource guardの区別が不十分。scope限定または別fixture caseで対処可能。

### Q4: E64はChange-ID analogyに引っ張られ、不要なidentityを増やしていないか

三role分離は概念的に正しいが、Change-ID analogyが第四の概念を暗示しておりKISS緊張がある。「最小限どのroleが必要か」へ問いを修正すべき。

### Q5: E65のcache experimentはcache実装をCoreへ持ち込んでいないか

持ち込んでいない。guardrailは十分。cache non-leakage fixtureはcacheが存在する場合の条件付きであり、cacheなしでは空になる。

### Q6: E66のatomicityは既存E18／E29の焼き直しではなく、Result evidence linkageを新たに判定できるか

焼き直しではない。Decision Observation linkageは新しい検証対象である。ただしE18/E29との差分宣言が暗黙的であり、明示すべき。

### Q7: negative identitiesはAccepted outputsと同じschemaでmeaningful mismatchを作れるか

各experimentのNegative Identitiesは対応するCandidate Output Familiesの否定として構成されており、同じrelation schemaでの比較が可能である。E51R/E55-E60で実績のあるpatternに従っている。

### Q8: Definition、Semantics、capability descriptionの循環的自己正当化を見逃していないか

見逃していない。E62 prediction L175とnegative identity L190の組み合わせが循環を防ぐ。SQL evaluator hardcoded primitiveの明示列挙で防御を強化できる。

### Q9: 「何も選ばれなかったcomplete result」と評価不能を区別できるか

E54がcomplete-empty、unavailable、incompleteを区別済み。E61–E66はShared Acceptance Strategy L365でこれらを「潰さない」ことを要求するが、complete-emptyが列挙から漏れている（上記finding参照）。

### Q10: このbatchを通しても決めない設計判断が明示されているか

明示されている。Rejectable Overclaims七件とHard Boundaries六件で十分に網羅されている。

---

## Scope適切性

E61–E66はEvaluation Kernelの最小論理contractを判定する一batchとして適切なscopeを持つ。六experimentは依存グラフ（Section 5）に沿って構成的に進み、各experimentは独立した問いを持つ。E61 (input closure) → E62 (executor capability) → E63 (composition/failure) → E64 (identity) → E65 (equivalence) → E66 (effect separation) という流れは、pure evaluation側面を先に固め、state transition境界を最後に検証する合理的な順序である。

E55–E60 (39 relations/28 negatives) と同等規模のbatchであり、既存方法論に適合する。

---

## 総合判定: 修正後妥当

E62のphysical executor bootstrap誤認リスク（high）を解消し、E61のbehavioral prediction追加、E63のbudget区別、E64のquestion修正、E66のdelta宣言、Shared Acceptance Strategyのcomplete-empty追加を行えば妥当である。いずれも計画の根本設計を変えない最小修正で対処可能である。

---

## 既存ファイルの変更

本reviewはread-only reviewとして実施した。PLAN-E61-E66.md、およびその他の既存ファイルを一切変更していない。
