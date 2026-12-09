---
Type: PLAN
Updated: 2026-07-16T08:20:00+09:00
Status: draft
Tags: licium, model, experiment, distributed, idempotency, replication, merge, retraction, frontier
Description: 同じdeliveryの再送と独立associationを区別し、有限fixtureで冪等性、merge順序、targeted retraction、View、replica frontier、unique issuance境界を検証するE19–E24計画。
---

# Cheap Distributed Repository Experiments E19–E24

## Goal

E1–E18と[Distributed Attribute／Relation Repository](../docs/distributed-attribute-repository.ja.md)から得た次の仮説を、SQLiteとPOSIX shellによる破棄可能な模型で検証する。

> Liciumへ投入される主成分は上書きではなく多値associationである。同じdeliveryの再送を冪等に処理しながら、同じbytesを持つ独立投入を必要に応じて保持できれば、replica間mergeの大部分を単純な正規化として扱える。非可換な境界はidentifier issuance等へ限定できる可能性がある。

このbatchはCRDT、leaderless multi-master、Merkle DAG、content addressing、canonical encoding、version vector、consensus、network protocol、production schemaを採用しない。有限fixture上の観測と、一般的なdistributed convergence proofを区別する。

## Why This Batch Comes Next

既存実験は必要な材料を個別に観測した。

```text
E1     same pairのBag/Set/occurrence差
E6     independent assertionをtargetするretraction
E10    byte dedupとassociation non-collapse
E12    same occurrence tagのidempotent reuseとtargeted tombstone
E16    one-root read binding
E17    opaque root selection
E18    complete state publication
```

しかし、次は未検証である。

- delivery再送と独立occurrenceを同じmergeで区別できるか。
- 三replicaの受信順とgroupingがnormalized stateを変えないか。
- retractionがaddより先に届いても対象以外を消さないか。
- 矛盾して見えるValueをrepository lossなしにViewへ渡せるか。
- merge Rootを受信したfrontierがancestor Headsを除けるか。
- unionでは解けないexternal uniqueness境界を隠さず検出できるか。

## Terminology and Layer Boundary

```text
[SC] Semantic association
    (id, value)

[RC] Conditional repository information
    delivery identity
    optional occurrence identity
    targeted retraction
    committed state / root

[Undecided pending E23]
    replica frontier as Repository Contract or implementation detail

[Interpretation]
    Profile / Context / authority / validity
    Relation and Identity View

[PO] Physical object choice
    bytes, hash, chunk, manifest, canonical encoding
```

fixture列が存在することを理由に[RC]列をSemantic Coreへ採用しない。`Identity`はDigital Identityだけを意味し、delivery、occurrence、Rootのidentifierには使用しない。

## Method Classes

各outputを次のいずれかに分類する。

```text
Demonstration
    fixture schemaとqueryから構成的に生じる情報保持または損失

Finite conformance check
    固定した有限caseで候補則が予測と一致するか

Comparison
    複数候補の情報量または振る舞いを並置し、採用は決めない

Falsifiable behavioral test
    実装が事前expectedから外れ得るpass/fail

Negative control
    意図的corruptionが固有marker、inner status 1、output mismatchを生むか
```

ACIの有限caseがgreenでも、全入力に対するassociativity、commutativity、idempotencyを証明したとは書かない。

このharnessはstatic fixtureを一回のin-memory SQLで評価する。`replay`、受信`order`、parenthesization、observation stepは実時間のsequenceではなくfixture列とquery pathとして符号化される。set normalizationによるACIとancestor reductionのGREENは多くがtrue-by-constructionであり、実distributed executionの創発的性質ではない。判定力は、同じ正規化が独立occurrence／retractionを失わないというnon-vacuityと、意図的に壊したevaluatorを検出するnegative controlに置く。

## Tool and Publication Boundary

使用するものは`sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`に限定する。Python、Perl、Ruby、Node、Rust、network、thread、実暗号処理を使用しない。

- `LC_ALL=C`と明示的`ORDER BY`で出力を固定する。
- SQLite `rowid`、挿入順、wall-clock、process schedulingを意味論へ昇格しない。
- replicaはfixture labelと独立state relationで表し、実network partitionをsimulationしたとは呼ばない。
- Root、delivery、occurrence labelはopaque fixture tokenであり、UUID、hash、timestamp、sequenceの採用ではない。
- public repositoryへcopy、commit、pushしない。

## Recording and Review Workflow

PLAN、review、Acceptance、TDD ledger、RESULTS、WORKLOG、Exit Auditはprivate Git historyへ保存する。

1. 本PLANをfixture未実装状態でcommitする。
2. Claude Opusがread-onlyでcritical plan reviewし、専用CS-MD fileへ全文を保存する。
3. 指摘と採否を削除せずRevision Recordへ追加する。
4. Acceptance contractと逐語expected outputをimplementation前に固定し、Opusが再評価する。
5. 各Eをt-wada式RED → GREEN → REFACTORで個別commitする。
6. 各REDはexpected/testのみで意図したmissing implementation failureを確認する。
7. 各negative controlはinner status 1と固有mismatch markerを要求する。E21はtarget granularityとorder sensitivity、E22はstorage LWWとvalue-keyed selectionの各二本を持つため、batch合計は八本とする。
8. 全回帰とfresh reviewer countersign後にExit Auditを作る。

terminal outputだけをauthoritative recordにしない。command、status、actual、失敗、correction、commit IDをGit管理下のledgerへappendする。

## Dependency Order

```text
E19 delivery identity
 ├─> E20 finite merge algebra
 ├─> E21 targeted retraction ordering
 └─> E23 replica frontier normalization

E10 association non-collapse
 └─> E22 contradictory attributes as View inputs

E20 union-friendly merge
 └─> E24 external uniqueness counter-boundary
```

E24は「すべてunionで解ける」という過剰結論をbatch内部で壊すための境界実験である。

## E19: Delivery Replay Is Not Association Equality

### Method Class

Finite conformance check、Comparison、Negative control。

### Question

同じdeliveryの再送を一回へ正規化しつつ、異なるdeliveryが持つ同一`(ID, Value)` occurrenceを必要な場合に二件保持できるか。また同じdelivery IDで異なるpayloadを受け取ったcollisionをsilent dedupせず診断できるか。

### Fixture Shape

- `delivery-a`が`occ-a: x -> y`を持つ。
- replica-aは`delivery-a`を二回受信する。
- replica-bは同じ`delivery-a`を一回受信する。
- `delivery-b`は独立した`occ-b: x -> y`を持つ。
- collision caseは`delivery-a` labelで異なるpayloadを提示する。

delivery IDの生成方法はfixture外とし、偶発collision率を評価しない。

occurrence tagの生成方法もfixture外とする。E19が区別できるのは、delivery identityとoccurrence identityを既に持つ表現が再送と独立投入を別次元として保持できることだけである。この区別をbytesから発見することも、tagがcollision-freeにmintされることも示さない。同じoccurrence tagと同じbytesを持つ二投入がintentional replayか偶発collisionかは、このfixtureでは観測不能である。

### Pre-execution Predictions

- 同じ`delivery-a`の再送回数はnormalized delivery countを増やさない。
- `occ-a`と`occ-b`はbytesが同じでもoccurrence-preserving relationでは二件残る。
- semantic Set Viewは一pairへcollapseできるが、occurrence relationまでcollapseしない。
- 同じdelivery IDに異なるpayloadがあれば`collision` diagnosticになる。
- occurrence-preserving outputは`occ-a`と`occ-b`の二行、semantic Set Viewは一行でなければならない。

### Required Evidence

- normalized deliveries。
- semantic associations。
- occurrence-preserving associations。
- delivery collision diagnostics。
- bytes-only collapseが`occ-b`を失うnegative control。

### Rejectable Overclaims

- 全associationにoccurrence IDが必須である。
- delivery IDをUUID、hash、sequenceのいずれかへ固定する。
- same bytesを常に同じsemantic Valueまたは同じassertionと呼ぶ。
- occurrence tagがcollision-freeにmintされる、またはreplay／independenceをcontentから導出できるとする。

## E20: Finite ACI Merge Cases

### Method Class

Finite conformance check、Negative control。

### Question

三replica A/B/Cの固定stateについて、受信順、重複受信、二通りのparenthesizationを変えても、delivery、occurrence、retractionのnormalized relationが同じになるか。

### Fixture Shape

- A、B、Cは一部重複するdeliveryと独立occurrenceを持つ。
- 少なくとも一つのdeliveryを全replicaが持つ。
- 同じbytesを持つdistinct occurrencesをA/Bへ置く。
- Cは既知occurrenceへのtargeted retractionを持つ。
- 6 permutationsと左右二つのgroupingを明示する。
- retractionはrow deletionではなく、union後も残るadditiveなretract-target／tombstone rowとして表す。
- exact case matrixは6 permutations × 2 parenthesizationsの12 pathsと、A/B/C各stateに対する`merge(S,S)`の3 pathsとする。

### Pre-execution Predictions

- supplied casesでは`merge(S,S)`とSのnormalized rowsが一致する。
- supplied casesではA/B orderを反転してもnormalized rowsが一致する。
- supplied casesではleft-groupedとright-grouped rowsが一致する。
- occurrenceまたはretractionの独立情報を失わない。
- retractが対象addより先にfoldされるpathでも、pending tombstoneを失わない。

### Required Evidence

- 各evaluation pathのcanonical row relation。
- path間mismatch countが0であること。
- replay countとnormalized countの差。
- order-sensitive concatenationまたはbytes-only groupingのnegative control。
- 15 pathsは一つのevaluator内でfoldし、path別canonical rowsと`mismatch-count = 0`をobservable relationとして出す。pathごとのmanifest rowには分解しない。

### Rejectable Overclaims

- 一般のACI lawを証明した。
- CRDTを採用した。
- arbitrary number of replicasでglobal convergenceを証明した。
- set-SQLのACIそのものを新しい観測と呼ぶ。E20の内容は、order-independent normalizationと独立occurrence／retraction preservationの両立に限定する。

## E21: Retraction Before or After Add

### Method Class

Falsifiable behavioral test、Negative control。

### Question

targeted retractionと対象addのdelivery orderが逆でも、両方受信後のactive Viewは同じになり、別occurrenceを消さないか。

### Fixture Shape

- `occ-old: x -> y`へのretractionをreplica-aが持つ。
- replica-bは`occ-old`のaddと、同じpairの独立`occ-new` addを持つ。
- path 1はadd後にretractionを受信する。
- path 2はretraction後にaddを受信する。
- duplicate retractionを追加したpathを置く。
- replica-aでは対象addが未到着でもretraction rowをpending tombstoneとして保持する。

### Pre-execution Predictions

- 両pathで`occ-old`はinactive、`occ-new`はactiveになる。
- duplicate retractionは結果を変えない。
- retraction-before-addでもtarget informationを失わない。
- pair-wide deletionは`occ-new`まで消すためnegative controlになる。
- addを先に観測しなければretractionを捨てるorder-sensitive evaluatorは、retraction-first pathで`occ-old`を誤ってactiveにするため、第二negative controlになる。

### Required Evidence

- retained occurrences。
- retained retraction targets。
- active occurrence View。
- delivery-order equivalence。
- pair-wide deletion mismatch marker。
- add-must-precede-retract mismatch marker。

### Rejectable Overclaims

- add-winsまたはremove-wins一般則を採用した。
- unknown target、forged target、authorization failureのpolicyを決定した。
- tombstoneを永久保存すると決定した。
- tombstoneを安全にcollectionできる時点またはtombstone GC後のresurrection safetyを検証したとする。

## E22: Contradictory Attributes Are View Inputs

### Method Class

Demonstration、Comparison、Falsifiable selection test。

### Question

異なる投入が同じIDへ意味的に食い違うValueを関連づけた場合、repositoryは両方を保持し、ProfileごとのViewが決定論的に選択またはdiagnostic化できるか。

### Fixture Shape

- `alice -> department:sales`と`alice -> department:engineering`を別delivery／occurrenceとして置く。
- conditional source/authority fixtureを別relationに置く。Profile predicateはopaqueなauthority/source signalだけを読み、Value bytesを選択keyに使わない。
- Profile sales、Profile engineering、Profile require-singleの三候補を置く。
- Relation解釈を必要としないattribute caseに限定する。

### Pre-execution Predictions

- repository relationは二associationを保持する。
- sales Profileとengineering Profileはそれぞれ別の一値を返せる。
- require-singleはsilent LWWせずambiguous diagnosticを返す。
- storage-level LWWは少なくとも一Profileの必要入力を失う。
- require-single diagnosticは宣言行ではなく、選択domain内の`COUNT(DISTINCT value) > 1`から導出する。

### Required Evidence

- repository associations。
- Profile別selected values。
- ambiguity diagnostics。
- LWW-loss negative control。

### Rejectable Overclaims

- departmentのbusiness semanticsをLicium Coreへ採用する。
- authority rankingまたはProfile languageを決定する。
- contradictory valuesは常に安全にserveできるとする。

## E23: Replica Frontier Normalization

### Method Class

Demonstration、Finite conformance check、Negative control。

### Question

replica-aのRoot `ra`とreplica-bのRoot `rb`を含むmerge Root `rm`を両replicaが受信したとき、ancestor Headsをfrontierから除き、同じ`rm` frontierへ収束できるか。`rm`再受信はfrontierを増やさないか。

### Fixture Shape

- base Root `r0`。
- `ra`と`rb`は`r0`をparentとするopaque fixture Roots。
- `rm`は`ra`と`rb`をparentとしてfixtureで与える。
- replicaごとに異なるRoot受信順を置く。
- Root contentはE20 normalized relationを参照するが、Root IDをcontentから生成しない。
- 両replicaは同じfixture deliveryによって同一opaque handle `rm`を受け取る。各replicaが独立にmerge Rootを生成するcaseは扱わない。

### Pre-execution Predictions

- `ra`だけを知るreplica-a frontierは`ra`。
- `rb`だけを知るreplica-b frontierは`rb`。
- `rm`受信後は既知ancestor `ra`/`rb`がfrontierから外れ、両方`rm`になる。
- `rm`再受信でfrontier countは増えない。
- naive append-only head listは三Headを残しnegative controlになる。
- ancestor reductionとshared `rm`再受信の冪等性はgraph／set定義から構成的に生じ、判定力はnaive-head negative controlに置く。

### Required Evidence

- observation stepごとのreplica frontier。
- ancestor reduction relation。
- repeated Root normalization。
- naive head accumulation mismatch marker。

### Rejectable Overclaims

- Root parent DAGを最終仕様として採用する。
- merge Rootを自動生成するcanonical algorithmを決定する。
- 非content-derivedなopaque merge Rootを複数replicaがcoordinationなしに同一handleとして独立生成できるとする。shared handleにはcontent-derived identityまたはdelivery／agreement stepのどれかが必要だが、本batchは選ばない。
- network partition、failure detector、consensusをsimulationしたと呼ぶ。

## E24: Single-owner Enrollment Is Not Union-derived

### Method Class

Counterexample、Falsifiable diagnostic test、Negative control。

### Question

同じexternal unique identifierを異なるIDへ同時に関連づける投入はunionで保持できても、有効なsingle-owner Viewとしてsilentにserveできないことを検出できるか。

### Fixture Shape

- replica-aは`id-a -> login:shared@example.test`を投入する。
- replica-bは`id-b -> login:shared@example.test`を投入する。
- repository mergeは両associationを保持する。
- enrollment uniqueness ViewはValueからowner候補を逆引きする。
- このValueにsingle-owner invariantを要求することは、`login:`文字列の認識ではなく別relationのopaque `unique_scope` markerで与える。

### Pre-execution Predictions

- repository merge自体は二associationを失わない。
- uniqueness Viewはowner count 2とdiagnosticを返す。
- safe single-owner resultは生成されない。
- LWWまたは`MIN(id)`で一ownerを返すbroken evaluatorはdiagnosticを隠す。
- repository unionは正しいままであり、安全にserveできないのはsingle-owner enrollment／issuance Viewである。

### Required Evidence

- merged associations。
- identifier-to-owner candidates。
- uniqueness diagnostic。
- unsafe arbitrary-owner negative control。

### Rejectable Overclaims

- email addressをLicium identifier形式として採用する。
- uniqueness conflictの自動resolution policyを決める。
- multi-writer operationは常にcoordination-freeである。
- repository merge algebra自体がこのcaseで失敗したとする。必要なのはmerge外のenrollment／trust gateである。

## Cross-experiment Questions

1. Idempotency domainはdelivery、Root、object、occurrenceのどこに必要か。
2. same-tag reuseをintentional replayとcollisionから区別する追加情報が必要か。
3. targeted retraction stateをいつcollectionできるか。
4. Root content equalityとRoot handle equalityを分離できているか。
5. replica frontierはRepository Contractか交換可能なimplementation detailか。
6. Profile contradictionとexternal uniqueness violationを別failure classとして保てるか。
7. maliciousまたはunauthorized inputをmerge algebraの外へ置くtrust gateが必要か。
8. shared opaque merge Rootへ合意するdelivery／identity mechanismを、content-derived identityなしにどう実装できるか。

## Harness and Acceptance Handoff

- multi-path caseはstatic fixture内のpath labelとして表し、一つのevaluatorがpath別resultと比較relationを出す。実sequenceを再現したとは呼ばない。
- E19–E24のsourceは共通`schema.sql`が作る`pairs` tableを再定義しない。
- Acceptanceは全relationのcolumn、sort key、逐語expected rows、manifest rowを列挙する。
- AcceptanceはE19–E24のper-E evaluation countとsubtotalを固定し、独立recountをExit Gateに置く。
- E22/E24のpayloadは意図的にoutputへ現れる。Selection Exclusionを適用するなら別のmust-not-leak sentinelを事前定義し、通常payloadを漏洩扱いしない。
- fixture作成前に、全merge path、active View、frontier、owner-countを手でfoldしたindependent expected-output reviewを保存する。

## Regression and Exit Gates

fixture implementation前にAcceptanceで逐語outputとnegative markerを固定する。最終batchは少なくとも次を満たす。

```text
E19–E24 targeted tests: green
eight specific negative controls: inner status 1 + fixed mismatch marker
E1–E15 main runner: 132 evaluations retained
legacy verify: 3 cases retained
existing E1–E18 self-tests and state-contract suite: retained
all evaluators: explicit ORDER BY
semantic rowid use: absent
forbidden interpreters: absent
CS-MD: 0 MUST errors
git diff --check: clean
```

Exit Auditは次を分けて記録する。

- supplied fixtureで観測したもの。
- candidate merge contractとして支持されたもの。
- finite casesから一般化できないもの。
- E24が示したcoordinationまたはdiagnostic境界。
- Semantic Core、Repository Contract、Physical Objectの未決定事項。

## Completion Criterion

E19–E24を通しても、次を採用したとは書かない。

- 全entryへのID。
- CRDTまたは特定のSet variant。
- masterless deployment requirement。
- content-addressed Root。
- canonical serialization。
- permanent tombstoneまたはoperation history。
- automatic conflict resolution。
- global uniqueness implementation。

batchの成功条件はより狭い。

> 同じdeliveryを冪等に扱い、独立投入を保持し、有限caseでmerge順序とtargeted retractionを正規化できる候補表現を得る。同時に、external uniquenessが単純unionでは安全にserveできない境界として残ることを再現する。

## Review-driven Revision Record

### 2026-07-16T09:20:00+09:00 — Independent plan review adopted

Authoritative review: [E19–E24 Independent Plan Review](reviews/e19-e24-plan-review.md)、commit `06780fef`。Verdictは`VALID AFTER CHANGES`。

全findingを採用した。

1. F-E19a/b: delivery／occurrence identityはrepresentation-givenでありcontent-derivedではないと明記し、occurrence-tag collisionの観測不能性、2 occurrence対1 Set rowのnon-vacuityを追加した。
2. F-E20a/b/c: set-SQL ACIのtrue-by-construction性、additive tombstone、retract-before-add path、12 grouped/permuted paths＋3 idempotency paths、internal comparison relationを固定した。
3. F-E21a/b/c: pending tombstoneを必須にし、pair-wide controlに加えてadd-must-precede-retractのorder-axis negative controlを追加し、tombstone GCを非結論にした。
4. F-E22a/b: Profileはopaque authority signalだけで選択し、ambiguityはValue countから導出するよう固定した。
5. F-E23a/b: ancestor reductionをDemonstrationへ限定し、同一`rm` handleがfixture deliveryで共有済みという前提、independent merge-root creationの非対象、opaque handle agreementの未決性を明記した。
6. F-E24a/b: repository union failureではなくsingle-owner enrollment／issuance invariantの境界へ改題し、opaque `unique_scope` markerを要求した。
7. F-X1–X5: batch全体のstatic-harness限界、manifest granularity、evaluation count、Selection Exclusion scope、frontier layer未決定を追加した。
8. Required Gate 9: fixture前のindependent expected-output derivationをHandoffへ固定した。

このrevisionはfixture、Acceptance、expected outputを作らない。次のgateは、この修正版PLANからAcceptance contractを導出し、implementation前にOpusの再評価を受けることである。

### 2026-07-16T10:30:00+09:00 — Acceptance review strengthened E22

Acceptance review F-2を弱いcode-inspection constraintへ格下げせず、Profile labelをValue bytesから独立させ、意図的value-keyed evaluatorを検出する第二E22 negative identityを追加した。batch negative identity countは7から8へ訂正する。旧countと理由はGit history、Acceptance review、上記Revision entryに残る。

## References

- [Distributed Attribute／Relation Repository](../docs/distributed-attribute-repository.ja.md)
- [E1–E15 Consolidated Results](../docs/semantic-experiments-e1-e15.ja.md)
- [E16–E18 State Contract Results](RESULTS-E16-E18.md)
- [E10–E15 Exit Audit](EXIT-AUDIT-E10-E15.md)
- [E16–E18 Exit Audit](EXIT-AUDIT-E16-E18.md)
