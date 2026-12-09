---
Type: REVIEW
Updated: 2026-07-17T07:35:45+09:00
Status: draft
Tags: licium, model, pair, tuple, epoch, gc-free, experiment-plan, rereview
---

# Pair／Tuple and GC-Free Epoch Experiment Plan Re-review

## 総合判定: 妥当

初回reviewのhigh finding四件はすべて計画へ反映され、medium／low findingも妥当な理由で採用または制限付き採用されている。修正によって新たな循環、反証不能gate、canonical deletion別名は導入されていない。以下、解消確認と残存observation を記録する。

---

## High Finding解消確認

```
fixture wording bias / high / 解消
確認:
L127–144にmodel-neutral fixture columnsが追加された。record_kind, subject,
attribute_or_relation, object_or_literal, value_type, source, operation,
effective_intervalの八列でfixtureを記述し、自然言語はsummaryへ降格する旨が
L257で明記された。Pair encodingはこれらをValueへ、Tuple encodingはtop-level
fieldへencodeするが、fixture自体はどちらも前提にしない。
判定: 解消。
```

```
asymmetric Hybrid / high / 解消
確認:
L560–577でPT5選択肢がA, B, C1 (Pair Kernel), C2 (Tuple Kernel), Dの五択へ
対称化された。L579で「どちらをKernelとするかは実験結果が決める。
C1をprimary Hybrid、C2を例外として扱わない」と明記されている。
L811–812のexit gateにも「C1／C2が対称に評価され、Kernel選択を事前固定して
いない」が追加された。
判定: 解消。
```

```
Pair-biased KVS question / high / 解消
確認:
L495のPT4 evaluation questionが「必要なkey設計、index、lookup、write、
validationはどう異なるか。どちらにもKVS portabilityを事前仮定せず、
意味論を変えないmappingが成立するかを対称に比較する」へ書き換えられた。
判定: 解消。
```

```
GC-free boundary / high / 解消
確認:
L156–167に「Object-level GC-free」の操作的定義が新設された。六項目で
object-level reachability sweepの不在、sealed Epochのmanifest-closure単位の
archive化、archiveがauthoritative canonical historyであること、
EpochReplicaReleaseの明示audit、archiveの非削除を定義している。
ER1 candidate records (L624–629) にEpochReplicaRelease recordが追加され、
ER1 procedure step 11 (L644) でreplicaの解放とarchiveのbyte一致確認が
手順化された。ER1 negative controls (L654) にReleaseがarchive objectを
削除するケースが追加された。
判定: 解消。
```

---

## Medium／Low Finding解消確認

```
Tuple-native tx metadata / medium / 解消
確認:
PT2 candidate distinction (L423–434) にTuple-native alternativeが独立
candidateとして追加された。PT2 procedure step 8 (L445) で両案を
同じexpected outputで比較する手順が追加された。
判定: 解消。
```

```
hidden Tuple definition / medium / 解消
確認:
L146–154に操作的定義が新設された。mandatory semantic ID、decode/validate、
mandatory index複製の三条件を満たす場合に「hidden-tuple candidate」と記録し、
PT4でbackend mapping、write amplification、lookup pathに実質的な単純性が
残るかを判定すると明記されている。PT1 completion evidence (L395–397) にも
mandatory semantic field count、decode/validation count、判定と根拠が追加された。
判定: 解消。
```

```
checkpoint comparison cycle / medium / 解消
確認:
ER1 procedure step 6 (L639) でCut Root ViewをTSVへ出力しexpected evidenceとして
固定する手順が追加された。step 8 (L641) でEpoch 1 pathをactive resolverから
外し、step 9 (L642) でgenesis Viewをstep 6のTSVとbyte比較し「比較中にEpoch 1へ
accessしてはならない」と明記された。negative controls (L653) にdetach後の比較が
旧Epoch pathを暗黙にopenするケースも追加された。
判定: 解消。
```

```
Spanner document-only / medium / limitation付きで解消
確認:
L525でSpanner mappingの結果を「unverified candidate mapping」とlabelし
「PT5のsemantic decisionを単独では変えない」と明記された。
limitation: Spanner-like制約のSQLite模擬は追加されなかった。しかし、
unverified labelとPT5 weight制限の組み合わせは、document-only結果が
semantic decisionを支配するリスクを十分に軽減する。
判定: limitation付きで解消。追加模擬は任意改善であり必須ではない。
```

```
Delegation wording bias / medium / 解消
確認:
F9 (L335) に「canonical requirementは、actor、principal、action、scope、
caveat、effective interval、redelegation constraintを独立にquery、retract、
auditできることである。Grant objectへのreificationはPair／Tuple双方の
candidate encodingであり、fixture要件ではない」と追記された。
判定: 解消。
```

```
jj conflict ambiguity / medium / 解消
確認:
ER2 (L668) にoperation conflictの明示的定義が新設された。PT2の
contradictionとの関係（operation conflictの結果として生じる場合も独立投入
される場合もある）、jjから借りる性質（unresolvedでもvalidに保つ）と
借りない性質（tree conflictのdata shape）が区別されている。
判定: 解消。
```

```
single document size / medium / partially adopted、妥当
確認:
計画本体はcombined indexとして維持される（L774）。Acceptance、TDD worklog、
Results、Exit AuditがPT系列とER系列に分離されるartifact構造が
Required Artifacts (L776–799) に明記された。L872で分割しなかった理由
（ER1のPT1/PT2依存、Pair/Tupleの結果がcheckpoint object shapeへ影響）と、
実行後に再評価可能であることが記録されている。
判定: partially adoptedの理由は妥当。execution artifactsの系列分離で
実務的reviewabilityは確保される。
```

```
Context false negative / medium / 解消
確認:
PT3 negative controls (L485) に「Context selectorから必要なRelationを一件だけ
除外し、過剰isolationによるfalse negativeを検出する」が追加された。
判定: 解消。
```

```
write amplification / medium / 解消
確認:
Comparison discipline (L247–248) に「logical operation count」と
「write amplification = total physical writes / logical operation count」が
追加された。PT4 measurements (L538) にも「logical operation countと
write amplification」が追加された。
判定: 解消。
```

```
duplication threshold / low / limitation付きで解消
確認:
ER4 completion evidence (L741) に「このcheap fixtureではacceptance thresholdを
決めず、観測値だけからproduction容量の適否を結論しないという明示的判定」が
追加された。
判定: 解消。cheap fixtureの制約は正直であり、偽の閾値を置くより妥当である。
```

```
GC-free naming / low / 解消
確認:
L158で「本文書のGC-freeは、厳密にはobject-level reachability-sweep freeを
意味する」と明記された。
判定: 解消。
```

```
Neither follow-up / low / 解消
確認:
L579で「Dの場合は、surviving requirements、追加primitiveの最小候補、
次に必要なcheap experimentのskeletonまで記録する」と追加された。
判定: 解消。
```

---

## Re-review指定事項への個別判定

### 1. high finding四件がすべて解消したか

解消した。四件とも計画本文への実質的修正で対応されている。

### 2. medium／low findingのadopt、partial adopt、limitationの理由が妥当か

妥当である。Spanner document-onlyのlimitation（unverified labelで十分）、single document sizeのpartially adopted（execution artifacts分離で補完）、duplication thresholdのlimitation（cheap fixtureの誠実な制約宣言）はいずれも合理的理由を持つ。

### 3. model-neutral fixture columns自体がTupleのfield vocabularyへ偏っていないか

```
fixture columns / low / model-neutral columnsのTuple寄り残留リスク
問題:
L133–141のmodel-neutral columnsは subject, attribute_or_relation,
object_or_literal という名前を使う。attribute_or_relation はTupleの
top-level attribute_id と直接対応するが、Pairにとっては Value 内部の
fieldであり、fixtureの列名がTupleの構造を反映している可能性がある。
反証例または根拠:
列名は便宜的なものであり、Pair encodingではこれらがValueへpackされる
ことがL144で明記されている。「列が空であることと、列がmodelに存在
しないことを区別する」というguardrailもある。列名がTupleに寄っている
としても、Pair側の情報を欠落させる方向ではなく、Pair Valueの内部構造を
明示化する方向であり、Pairに不利なバイアスは生じない。Tupleに追加情報を
求める列（例：reification_target）が欠けているという方がバイアスに
なり得るが、reificationはmodel encoding段階で出現するため、fixture列に
置くべきではない。
判定:
実質的なバイアスなし。列名の便宜的対称性はこの実験規模で十分である。
最小修正: 不要。
```

### 4. C1／C2が真に対称で、Pair／TupleのどちらもKernelになれるか

対称である。L567–573でC1 (Pair Kernel) とC2 (Tuple Kernel) が同じ記述粒度で定義されている。L579の「C1をprimary Hybrid、C2を例外として扱わない」は明示的である。Exit gate L812にも対称評価のcheckがある。

### 5. Object-level GC-free、authoritative archive、EpochReplicaReleaseの境界がcanonical deletionを別名で許していないか

許していない。L160–165で三つの層が明確に分離されている：
- canonical objectの個別操作なし
- archiveはauthoritative canonical historyであり、backupではない
- EpochReplicaReleaseはactive側のreplicaだけを解放し、canonical archiveを削除しない

L165の「EpochReplicaReleaseはcanonical archiveを削除せず、archive内objectの選別も行わない」はcanonical deletionの別名でないことの直接的guard。ER1 negative control L654がReleaseによるarchive object削除を検出対象にしている。

### 6. detach前expected TSVによってcheckpoint比較の循環とhidden old accessを防げるか

防げる。ER1のprocedure step 6 (L639) → step 8 (L641) → step 9 (L642) の順序は、detach前にexpected TSVを固定し、detach後の比較でEpoch 1にaccessしないことを明記している。step 9の「比較中にEpoch 1へaccessしてはならない」はnegative constraintとして十分であり、negative control L653がこのviolationを検出対象にしている。

### 7. PT2のTuple-native案、PT3のfalse-negative control、ER2 conflict定義、write amplification式が実行可能か

```
PT2 Tuple-native案 / low / 実行可能性のobservation
問題:
L426–432のTuple-native案は (entity, attribute, value, transaction-or-source,
added-or-retracted) という五列を定義する。POSIX sh + SQLite boundaryで
これをF5–F7に対して実装することは可能であり、reified Attestation案と
同じexpected TSVで比較するprocedure (L445) も実行可能である。
ただし、L434の「Tuple-native案がreified Attestationなしでsource-specific
occurrenceを保持できる場合、そのobject削減とmetadata増加を両方数える」は
片方の結果しか想定していない。保持できない場合の記録手順が暗黙に
"procedure step 7の既存matrix" へ吸収されるが、明示的ではない。
判定:
実行可能だが、保持できなかった場合の記録手順を明示するとより堅牢になる。
計画の妥当性を変える欠陥ではない。
最小修正: 任意改善。保持できない場合も「Tuple-native案はF5/F6/F7のどれで
source provenance情報を失ったか」をcompletion evidenceへ追加する。
```

PT3のfalse-negative control (L485) はContext selectorからRelationを一件除外するという明確な手順であり、POSIX sh + SQLite上で実行可能である。

ER2のconflict定義 (L668) は操作的であり、二processとconditional publicationで検証可能である。jjとの差異も明確に記述されている。

Write amplification式 (L248) は `total physical writes / logical operation count` として定義され、PT4 measurements (L538) に組み込まれている。各fixture操作でINSERT countを数えれば計算可能であり、実行可能である。

### 8. PT／ER execution artifactsだけを分割しcombined planを残す判断がreviewabilityを十分回復するか

十分に回復する。L774の理由（ER1のPT1/PT2依存、checkpoint object shapeへの影響）は実質的であり、combined indexの維持を正当化する。Acceptance、TDD worklog、Results、Exit Auditが `ACCEPTANCE-PAIR-TUPLE.md` / `ACCEPTANCE-EPOCH-ROTATION.md` 等のPT/ER系列ごとに分かれるため（L778–798）、実行中のreviewerは系列ごとに独立判定できる。combined planは設計根拠の参照元として機能し、実行記録は分離される。

L872で「この判断もPT／ER実行後に再評価可能であり、文書分割を永久に禁止しない」と記録されていることも妥当である。

### 9. 修正によって新しい矛盾、循環、反証不能なgateが生じていないか

```
新規チェック / 確認済み / 新たな矛盾・循環・反証不能gateなし
確認:
(a) model-neutral fixtureとPair/Tuple encodingの間に循環はない。
    fixtureは八列で固定され、encodingは別artifactとして同時に作る (L211)。
(b) C1/C2の対称化はPT5の判定条件と整合する。Exit gate L811-812と
    PT5本文L579が同じ対称性を要求している。
(c) Object-level GC-freeの定義 (L156-167) とER1-ER4の手順は整合する。
    ER1がEpochReplicaReleaseを最後に行い (step 11, L644)、
    archive receiptの後にのみ許されることがnegative controlで守られる。
(d) hidden-tuple candidateの三条件 (L148-153) はPT1で記録し
    PT4で判定するという二段階評価であり、PT1でPairを棄却も採用も
    しないことが明記されている (L154)。判定の先送りは循環ではなく、
    情報蓄積後の遅延判断である。
(e) Exit gates (L801-834) の各項目は、計画本文の対応するprocedureまたは
    negative controlから到達可能であり、反証不能な項目はない。
判定: 新たな欠陥なし。
```

---

## 残存observation（計画変更を要求しない）

```
Expected Conclusions / low / L843がC1のみ言及
問題:
L843の「Repository KernelはPair、Identity assertion contractはTuple
というlayered hybridが最小である」はC1のみに対応する記述であり、
C2に対応する結論文がExpected Conclusionsに含まれていない。
反証例または根拠:
PT5選択肢とexit gateではC1/C2が対称に扱われているため、
Expected Conclusionsだけが非対称であっても実験結果を歪める
リスクは低い。Expected ConclusionsはNon-Presupposed Resultsと
銘打たれており、網羅的ではないことが前提である。
判定:
計画の妥当性を損なわない。結果記述時にC2の可能性を想起できれば
十分であり、PT5のC2定義がその役割を果たす。
最小修正: 任意改善。C2対応の一文をExpected Conclusionsへ追加するか、
既存の一文を「Pair-kernelまたはTuple-kernelのlayered hybrid」へ
一般化する。
```

---

## 既存ファイルの変更

本re-reviewはread-only reviewとして実施した。`model/PLAN-PAIR-TUPLE-EPOCH.md`、`model/PLAN-E36-E40.md`、`model/reviews/pair-tuple-epoch-plan-review.md`、およびその他の既存ファイルを一切変更していない。
