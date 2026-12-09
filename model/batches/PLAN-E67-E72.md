---
Type: PLAN
Updated: 2026-07-18T00:20:00+09:00
Status: draft
Tags: licium, model, end-to-end, sqlite, lifecycle, tdd, e67, e72
Description: Repository KernelとEvaluation Kernelを一個のSQLite file上で接続する最小End-to-End Reference Execution Slice計画。
---

# E67–E72 End-to-End Reference Execution Slice Plan

## 1. Goal

E31–E35は実SQLite fileでRepository Kernelの骨格を動かした。E41–E47はRoot、Publication、HeadSet、Viewを分離した。E48–E60はIdentity／Trust Evaluationのpinned inputsとResult shapeを比較し、E61–E66はpure Evaluation Kernelとoptional Effect境界を得た。

このbatchでは、新しい論理概念を増やさず、既存contractが一個の永続SQLite fileとPOSIX shell process上で次の最小lifecycleとして接続できるかを検証する。

```text
Pair ingest
  -> complete Root
  -> Publication acceptance / HeadSet
  -> pinned input closure
  -> Identity / Trust Evaluation Result
  -> optional Effect + Decision Observation
  -> current View
  -> close process
  -> reopen / replay / explain
```

これはproduction implementation、generic backend framework、Rust API、protocol serverではない。確実に捨てるReference Execution Sliceである。ただし、後続Rust実装で型とtransaction境界を決めるための実行可能な骨格にする。

## 2. Integration Delta

個別batchですでに得た性質を再証明しない。このbatchの新しい判定対象は次だけである。

1. Repository KernelのRoot／Head referencesをEvaluation Kernelが同じDB内で直接pinできる。
2. 各段階の出力を次段階の入力へ手作業で転記せず、永続relationで接続できる。
3. ordinary readはRepository state、Result、Observationを一切writeしない。
4. publishまたはEffectの失敗時に、lifecycle全体として中間公開状態を残さない。
5. processを終了して同じfileをreopenしても、同じpinned inputsから同じsemantic Resultを得る。
6. Decision Observationから、使用したResultとpinned closureとsource Rootへ遡って説明できる。

E18／E29のatomic publication、E31のrestart、E41–E47のHeadSet／View、E53／E60／E61のreplay inputs、E66のResult／Observation linkageはpreconditionsである。統合後に同じ参照が一貫してつながることが新しいdeltaである。

## 3. Tool and Claim Boundaries

Allowed:

- SQLite CLIと一個のSQLite database file。
- POSIX `sh`とstandard tools。
- `sed`、`awk`、`sort`、`diff`。
- TSV、CS-MD。

Forbidden:

- Python、Perl、Ruby、Node、Rust。
- threads、network service、queue、cache、peer executor。
- ORM、generic backend abstraction、wire protocol。
- content-derived IDs、canonical bytes、global normalization。
- physical GC、backup、retention policyの再実装。

SQLiteのtable名、transaction syntax、WAL、foreign keysはreference realizationでありCore schemaではない。finite fixtureの成功からbackend independence、distributed convergence、crash durability、performanceを主張しない。

## 4. Minimal Persistent Shape Candidate

一個のfileに、役割が異なるrelationを明示的に置く。

```text
SourcePair / RepositoryObject / Root / RootMember
Publication / PublicationDecision / Head
EvaluationRequest / EvaluationInput / EvaluationResult / ResultEdge
EffectRequest / StateTransition / DecisionObservation
ViewPublication / ViewRow
```

これは最終Core Tupleではない。roleの違いをtableに分けることは、各objectを特権classにすることも、すべてに新しいIdentityを付けることも意味しない。

opaque refsはfixture tokensである。生成方式、UUIDv7、hash、signature、key bindingは本batch外とする。

## 5. TDD and Evidence Discipline

t-wada式TDDをE67から一件ずつ進める。

1. PLANを外部critical reviewし、Correctionを履歴へ追加する。
2. Acceptanceと全expected relationsをsource、schema、runnerより先にcommitする。
3. Acceptanceも外部critical reviewし、Correction後に再reviewする。
4. 各Eのmissing-runner REDを実行し、command、status、failure reasonをappend-only ledgerへ記録してcommitする。
5. 最小GREEN、negative controls、REFACTORを別commitにする。squashしない。
6. expectedを訂正する場合、旧内容、理由、影響、superseding commitを削除せず追記する。
7. temporary DB fileは成果物にしない。再生成手順、入力、semantic output、failure observationsをGitへ残す。

## 6. Dependency Graph

```text
E67 durable lifecycle schema and ingest
  -> E68 Root publication to pinned evaluation
       -> E69 pure read and current View
            -> E70 atomic observed Effect

E67 + E68 + E69 + E70
  -> E71 process restart and pinned replay
       -> E72 failure recovery and explanation closure
```

## 7. E67 — Durable Lifecycle Schema and Ingest

### Question

Repository Object、Pair、complete Root、Evaluation／Effect artifactsを一個のfileへ保持しつつ、roleを潰さず初期化とingestを完了できるか。

### Fixture

- public valueと非選択secret valueを持つSource Pairs。
- IdentityDefinition、Trust Definition、Semantics、Bindingsをordinary referenced dataとして投入する。
- initial Rootとsuccessor Rootを作る。
- incomplete Root attemptをfailure injectionする。

### Predictions

- init後のempty stateと、complete Root後のstateを区別できる。
- duplicate deliveryは同じoccurrenceを二重投入しないが、異なるoccurrenceの同値Pairは潰さない。
- incomplete Root attemptはRoot／membershipを残さない。
- Evaluation／Effect relationが存在しても、ingestだけではrowsを持たない。

### Claim Boundary

最終schema、ID minting、generic migration、concurrent writerを決めない。

## 8. E68 — Root Publication to Pinned Evaluation

### Question

accepted Publicationから導いたAuthority-scoped Headを、ambient latest lookupなしにEvaluation Requestとresolved dependency closureへpinできるか。

### Fixture

- stored but unpublished Root。
- rejected Publication。
- accepted initial Publication。
- accepted successor Publication。
- exact Root read receipt。

### Predictions

- unpublished／rejected RootはPublished Head-derived evaluationへ混入しない。
- accepted HeadのRoot ref、Definition、Semantics、Bindings、knowledge cutがEvaluation Inputへ保存される。
- write receiptによるExact evaluationとPublished Head evaluationを区別できる。
- closure外secret sentinelはResultへ出ない。

### Claim Boundary

Publication trustの暗号学的妥当性、multi-Head merge policy、network federationを再検証しない。

## 9. E69 — Pure Read and Current View

### Question

同じpinned closureからIdentity／Trust Resultとcurrent Viewを得ながら、ordinary readをwrite-freeにできるか。

### Fixture

- Resultを返すがpersistしないordinary evaluation。
- optional persisted Resultを作るexplicit evaluation occurrence。
- Root-scoped ViewとHead-derived current View。
- process内で複数回のordinary read。

### Predictions

- ordinary read前後で全persistent tableのrow-count fingerprintが同じである。
- ordinary readのsemantic Resultはexplicit persisted Resultと同じである。
- Viewはsource Root／HeadとDefinition refを示す。
- current Viewは完成後だけpointerを切り替え、secretを含まない。

### Claim Boundary

View freshness SLA、cache invalidation、incremental materialization、read replicaを決めない。

## 10. E70 — Atomic Observed Effect

### Question

persisted complete Resultを使うoptional Effectについて、expected state、transition、Decision Observation、View publicationを一transactionで接続できるか。

### Fixture

- accepted complete ResultによるEffect success。
- stale expected state。
- incomplete Result。
- same Effect Request retry。
- transition後、Observation前のfailure injection。
- Observation後、View pointer update前のfailure injection。

### Predictions

- successはtransition、Observation、View pointerを一つずつ作り、すべて同じResultへ遡れる。
- stale／incomplete／retryは新transitionと新Observationを作らない。
- injection failureはtransaction全体をrollbackし、中間state／Observation／Viewを残さない。
- failed Effect Requestの入力とfailure observationを残すか否かは、transaction外attempt loggingを密輸せず比較する。

### Claim Boundary

Effect policyの正しさ、authorization、external side effect、exactly-once deliveryを証明しない。

## 11. E71 — Process Restart and Pinned Replay

### Question

writer process終了後に別processが同じSQLite fileをreopenし、保存済みpinned input closureからambient currentへ依存せず同じResultを再構成できるか。

### Fixture

- process Aがingest、Root、Publication、pinned evaluation、Effectを完了して終了する。
- process Bが同じfileをreopenし、historical requestをreplayする。
- replay前にsuccessor Root／Definitionをcurrentへする。
- pinned inputを一項ずつambient currentへ置換するnegative cases。

### Predictions

- historical replayは元Resultとsemantic symmetric difference 0になる。
- current Root／Definitionが変わってもpinned replay結果は変わらない。
- Root、Definition、Semantics、Bindings、time／cutの必要fieldを省略したnegative replayは差またはunavailableを示す。
- executor-local metadata、file path、row orderはsemantic Resultへ入らない。

### Claim Boundary

byte-identical replay、SQLite version差、archival longevity、distributed replayを証明しない。

## 12. E72 — Failure Recovery and Explanation Closure

### Question

全lifecycleの各durable referenceを辿り、current ViewまたはDecision Observationからsource Pairまで説明できるか。failed attempts後のreopenで、最後のcomplete published stateだけを観測できるか。

### Fixture

- success traceと、E67／E68／E70各failpoint trace。
- reopen後のintegrity check。
- View row、Decision Observation、Result、Evaluation Input、Root member、Source Pairのexplanation chain。
- dangling Result／Observation／View pointerを意図的に作るnegative DB mutations。

### Predictions

- success traceのexplanation closureは必要refsを一意に辿れ、secret valueを説明出力へ漏らさない。
- each failpoint後のreopenは直前のcomplete stateへ戻り、partial lifecycle rowsを持たない。
- dangling／cross-linked artifactsはintegrity Findingになり、silent emptyまたはambient repairにならない。
-同じDBから得るlifecycle summaryはprocess restart前後で一致する。

### Claim Boundary

SQLiteの`PRAGMA integrity_check`だけをsemantic integrityの証明にしない。OS／filesystem crash、power loss、Byzantine modification、cryptographic authenticityは扱わない。

## 13. Expected Deliverables

```text
model/ACCEPTANCE-E67-E72.md
model/TDD-E67-E72.md
model/RESULTS-E67-E72.md
model/EXIT-AUDIT-E67-E72.md
model/reviews/e67-e72-*.md
model/reference-slice/
model/tdd/e67-*/ ... model/tdd/e72-*/
model/run-reference-slice-tests.sh
docs/end-to-end-reference-execution-slice-e67-e72.ja.md
docs/end-to-end-reference-execution-slice-e67-e72.en.md
```

`model/reference-slice/`はSQLite／POSIX reference realizationであり、public APIでもfuture Rust source layoutでもない。

## 14. Exit Gates

- PLANとAcceptanceにagy Opus critical review、Correction、再reviewがある。
- Acceptanceとexpected outputsが全source／schema／runnerより先にGit historyへある。
- E67–E72のRED、GREEN、negative、REFACTORがsquashされず到達可能である。
- 一個のSQLite fileでsuccess lifecycle、restart replay、failure recovery、explanation closureがgreenである。
- ordinary readのpersistent write count 0、secret leak count 0である。
- 全negative identitiesがpositive harnessによるoutput mismatchとして検出される。
- 全既存runtime suitesがgreenである。
- new shell syntax clean、forbidden runtimeなし、semantic `rowid`／ambient wall clockなし。
- expected TSVはnon-empty、column-consistent、`LC_ALL=C sort -c`である。
- CS-MD MUST 0、Git whitespace cleanである。
- 日英文書とrequirement-by-requirement Exit Auditがある。
- public repositoryは変更しない。
- private `main`、jj working-copy parent、`origin/main`がfinal commitで一致する。

## 15. Reviewer Questions

1. E67–E72のintegration deltaは既存E31／E41–E66の焼き直しを避けているか。
2. one-file要件がlogical monolithまたは最終schema採用へ過剰一般化されていないか。
3. E69のwrite-free判定はSQLite内部writeではなくLicium persistent relationsを正しく観測しているか。
4. E70のatomicityは外部side effectを暗黙にtransactionalと見なしていないか。
5. E71 replayはrestartとambient substitutionの両方を非自明に判定できるか。
6. E72 explanation closureはsecret非漏洩とdangling referenceを同時に判定できるか。
7. failure injectionがSQL errorの有無だけでなく、reopen後のsemantic stateを検査するか。
8. Rust移行に必要な型境界を観測でき、SQLite table shapeへ拘束していないか。

## References

- [E31–E35 Plan](PLAN-E31-E35.md)
- [E41–E47 Plan](PLAN-E41-E47.md)
- [E48–E54 Plan](PLAN-E48-E54.md)
- [E55–E60 Plan](PLAN-E55-E60.md)
- [E61–E66 Plan](PLAN-E61-E66.md)
- [E61–E66 Exit Audit](EXIT-AUDIT-E61-E66.md)

## Correction 1 — Fixture前Critical Self-Review

[Critical self-review](reviews/e67-e72-plan-self-review.md)はinitial plan commit `80ced75`へ五つの実質修正を要求した。旧記述を削除せず、以後は次でsupersedeする。

1. E69のwrite-freeはrow count fingerprintではなく、全Licium persistent semantic relationsのsorted snapshotをread前後で比較する。SQLite内部metadata／WAL bytesはlogical write判定に使わない。
2. E70のfailed Effectはprocess outputとしてdiagnosticを返し、このbatchでは永続attempt logを書かない。success時のtransition、Decision Observation、View publicationだけを一transactionにする。
3. E72 explanationはunique pathを要求しない。required refsのfinite closure、complete linkage、dangling／cross-link検出を要求する。
4. failpointはSQL error確認だけで終えず、process終了後に別processで同じfileをreopenし、直前のcomplete semantic stateを検査する。
5. 各independent traceはfreshな一SQLite fileを使う。一traceの途中で別DBへexport／copyしない。「一個のfile」は全negative tracesを同じfileへ累積する意味ではない。

agy Opus review attemptはquotaで本文生成前に停止した。[attempt record](reviews/e67-e72-plan-review-attempt.md)を残し、外部approvalが存在するとは扱わない。外部review gateはfinal completionまで未充足のまま保持する。

## Correction 2 — Gemini 3.1 Pro Plan Review

[Independent plan review](reviews/e67-e72-plan-review.md)は「修正後妥当」と判定した。Correction 1のE69 sorted semantic snapshotはHigh findingを先に満たしている。残る指摘を次でsupersedeする。

1. E67 incomplete Root injectionは捕捉可能なnon-zero statusを要求する。reopen後にpartial Rootがないことに加え、同じDBへ別の正常Root transactionをcommitできることを検査し、silent process death／全DB failureだけのfalse-greenを避ける。
2. E70のatomic EffectはRepository内の論理state transition、Decision Observation、View publicationだけを対象にする。外部API、device、message delivery等の物理副作用完了を意味せず、それらをSQLite transactionでrollback可能とは扱わない。
3. E72は`PRAGMA integrity_check`と独立に、Observation→Result、Result→Request／Root、View→Root／Definitionのdangling／cross-linkをSQLで検査する。
4. initial Exit Gateの「agy Opus」は「agy independent model critical review」へsupersedeする。Gemini 3.1 Proのreview identityを文書に明記し、Opus quota failureを隠さない。
