---
Type: PLAN
Updated: 2026-07-17T12:59:14+09:00
Status: draft
Tags: licium, model, sqlite, publication, headset, view, trust, peer, executor, tdd
Description: Root指定View、trust-filtered HeadSet、offline multi-writer、Local／Peer ExecutorをSQLiteで比較するE41–E47 cheap experiment計画。
---

# E41–E47 Root、Publication、HeadSet、View Experiment Plan

## Goal

[Distributed Identity Authority、Publication、View](../docs/distributed-identity-authority-publication-and-view.ja.md)の合意を、SQLiteとPOSIX shellによる破棄可能な模型で検証する。

このbatchの目的は「分散IdPを実装した」と示すことではない。次の隠れた結合と情報損失を、再現可能なrelationとnegative controlで顕在化する。

```text
Root existence != Head proposal != Head acceptance
ViewAt(root) != PublishedView(HeadSet)
Store(Publication) != Accept(Publication)
Backend choice != Executor choice
Root parents != necessarily Publisher observation
```

真に予測が外れ得る非漏洩、read-your-writes、trust filtering、multi-Head preservation、ancestor reduction、Executor間meaning equivalenceはfalsifiable behavioral testとする。schemaから構成的に導かれる情報差はdemonstrationと明記し、「仮説を反証した」と過大評価しない。

## Scope Boundary

### Included

- ordinary typed Repository ObjectとしてのRoot、Publication、PublicationAttestation、KeyBinding候補。
- Authority DomainごとのPublication acceptance。
- complete Rootに対する`ViewAt`。
- accepted Publicationsから導くHeadSetとPublishedView。
- 同一SQLite Backend上のLocal／Synchronous executionと、独立SQLite files間のPeer／Asynchronous execution。
- offline fork、Publication交換、multi-Head、merge Root、ancestor reduction。
- PublicationにPublisher observationを持たせる場合と持たせない場合の情報差。

### Excluded

- Rust、Cargo、ORM、protobuf、production API。
- Claude／Opusその他外部LLM reviewer。
- public repositoryへのcopy、commit、push。
- real network、thread、priority queue、leader election、consensus、quorum。
- real cryptography、PQC suite選択、certificate path validation。
- DID、OIDC、SAML、VC、mDL、FIDO protocol flow。
- Trust Framework language、AAL mapping、revocation protocolの決定。
- content-derived Root、hash、exact encoding、ambient canonicalization。
- performance、availability、unbounded convergenceの主張。

fixtureのsignature bytesとKey Bindingはopaque tokenである。SQL predicateによるtrust evaluationは実暗号検証ではない。

## Prior Evidence and Non-Repetition

```text
E16  one SQLite reader binds to one snapshot
E17  current、exact Root、receiptをopaque handleへ解決
E18  complete Rootのatomic publication
E19  delivery replayとindependent occurrenceの分離
E20  finite merge orderで情報非欠落
E23  supplied merge Root受信後のancestor frontier reduction
E29  single Current pointerのconditional publication
```

E41–E47はこれらを再証明しない。E23との差分は、単に受信したRootsからfrontierを作るのではなく、Authority DomainとTrust Frameworkにより受理されたPublicationsからHeadSetを導く点である。E29のsingle winnerはLocal profileの比較対象として残し、offline multi-writer一般形にはしない。

## Terminology and Observation Model

```text
Stored Object:
    Repositoryがexact fixture recordを保持する

Complete Root:
    fixture inventoryが欠損なく解決できるRoot

Publication:
    Authority DomainについてRootをHead候補として提示するObject

Accepted Publication:
    explicit Trust Framework fixtureで受理されたevaluation result

HeadSet:
    accepted proposed Rootsからaccepted descendantsのancestorsを除いたView

ViewAt(root):
    complete Rootを明示指定したIdentity View

PublishedView:
    HeadSetを入力にProfileが生成したIdentity Viewまたはdiagnostic
```

`AcceptedPublication`を保存済みObject typeとして先に固定しない。fixtureではPublication、Attestation、Binding、Trust rulesを保存し、acceptance relationをqueryで導出する。

「現在」はglobal wall-clockではなく、各evaluationが読み込む明示的なPeer database snapshotに相対化する。

## Common Fixture Shape

最低限、次のlogical relationsを用いる。列名は実装時にAcceptanceで固定し、ここではphysical schemaを決定しない。

```text
RepositoryObject
Root
RootParent
RootInventory
Publication
PublicationAttestation
KeyBinding
TrustRule
IdentityDefinition/Profile fixture
EvaluationObservation
```

Root、Publication、Attestation、Key Bindingは異なるtyped objectとして評価するが、physical Kernelでは同じopaque Pair storageへencodeできる。fixture tableをそのままCore schemaまたはRust typeと呼ばない。

Peer executionでは各Peerが独立したSQLite fileを持つ。Object exchangeは明示的export/import stepで行い、同じfileを二Peer labelで読むだけの模型にはしない。processを同時実行する必要はなく、offline phaseとsync phaseを順次driveしてよい。

`EvaluationObservation`はPeer database snapshotだけでなく、評価に使用したTrustRule revisionとProfile revisionを明示する。wall-clock上の「現在trustされるもの」を暗黙に読むqueryは使わない。これによりHeadSetとPublishedViewの再実行可能性をfixed evaluation inputsへ限定する。

## Tool and Determinism Boundary

使用するものは`sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`に限定する。Python、Perl、Ruby、Node、Rustを使わない。

- `LC_ALL=C`、SQLite `-noheader -tabs`、各relation固有の明示的`ORDER BY`を使う。
- SQLite `rowid`、挿入順、wall-clock、PID、scheduler順を意味論へ使わない。
- temporary filesとSQLite databaseは`TMPDIR`下へ置き、trapで解放する。
- 各出力relationのsort keyをAcceptanceで固定する。
- fixed-snapshot下の決定性だけを主張し、network timingまたはsource-snapshot determinismへ拡張しない。

## Recording and t-wada TDD Workflow

このPLANはfixture未実装でcommitする。実装を開始する次Goalでは次を守る。

1. Acceptance、全expected TSV、negative identity、固有mismatch markerをfixtureより先に固定する。
2. 各EをRED → GREEN → REFACTORの独立commitで進め、squashしない。
3. REDはmissing evaluator／fixture等、予測した理由で失敗したことを記録する。
4. negative controlは実sourceと実expectedへ対して実行し、SQL errorやmissing fileではなくinner status 1のoutput mismatchを要求する。
5. command、status、actual output、失敗、訂正、commit IDをTDD ledgerとworklogへappendする。
6. expected変更が必要なら旧値を削除せず、理由、影響、再レビュー結果をCorrectionとして記録する。
7. 全既存suiteを回帰し、Exit Auditで未証明事項を再確認する。

本GoalではPLAN作成までとし、Acceptance、expected TSV、fixture、runnerは作らない。

## Dependency Order

```text
E41 Root-scoped read-your-writes
 └─> E42 unaccepted Root non-leakage

E43 trust-filtered Publication acceptance
 ├─> E44 offline concurrent HeadSet
 │    └─> E45 accepted merge reduction
 └─> E42 PublishedView boundary

E41–E45
 └─> E46 Local/Peer Executor equivalence

E44
 └─> E47 observed Heads information comparison
```

## E41: Complete Root Receipt Enables Immediate ViewAt

### Method Class

Falsifiable behavioral test、Negative control。

### Question

state transitionでcomplete Root `r1`を得た直後、Head Publicationまたはacceptance前でも、receiptの`r1`を明示指定して新状態のIdentity Viewを得られるか。

### Fixture

- accepted PublishedViewは`r0`の`x -> old`を返す。
- writerは`x -> new`を含むcomplete `r1`を構成する。
- `r1`のPublicationはまだ存在しない。
- 同じPeer snapshotで`ViewAt(r1)`とPublishedViewを評価する。
- incomplete `r-broken`も置く。

### Predictions

- `ViewAt(r1)`は`new`を返す。
- PublishedViewは引き続き`r0`の`old`を返す。
- `ViewAt(r-broken)`はtyped unavailable／incomplete diagnosticを返し、partial valueを返さない。
- Root receiptを無視してPublishedViewだけを読むnegative evaluatorはread-your-writes expectedと不一致になる。

### Required Evidence

- Root completion result。
- receipt-to-Root resolution。
- `ViewAt(r1)` result envelope。
- same snapshotのPublishedView。
- incomplete Root diagnostic。
- stale-only negative mismatch。

### Rejectable Overclaims

- Objectを一件保存するたびに新RootまたはViewが生まれる。
- `ViewAt` resultがAuthorityに受理済みである。
- 全Backendが同じlatencyでread-your-writesを提供する。

## E42: Unaccepted Root Does Not Leak into PublishedView

### Method Class

Falsifiable non-leakage test、Negative control。

### Question

Repositoryに保存済みで`ViewAt`可能だが、受理済みPublicationから到達しないRootのValueがPublishedViewへ混入しないか。

### Fixture

- `r0`にはpublic fixture Valueだけを置く。
- complete `r-private`には固有のsecret bytesを置く。
- `r-private`は未Publicationまたはunaccepted Publicationの二caseを持つ。
- `ViewAt(r-private)`はexplicit caller向け比較としてsecretを返せる。
- PublishedViewはaccepted `r0`だけを入力にする。

### Predictions

- PublishedView output全体にsecret bytesが一行も現れない。
- HeadSetにも`r-private`が現れない。
- `ViewAt(r-private)`はRootを明示した場合だけsecretを返す。
- stored Rootsを無条件unionするnegative evaluatorはsecretを漏らしexpectedと不一致になる。

### Required Evidence

- stored Root relation。
- accepted Publication relation。
- HeadSet。
- `ViewAt(r-private)`。
- PublishedView。
- secret-leak negative mismatch。

### Rejectable Overclaims

- unaccepted Rootへのアクセス制御を決定した。
- repository storageそのものがsecretを保持しない。
- 明示Root readを全callerへ許可する。

## E43: Stored Publication Is Not Trusted Publication

### Method Class

Falsifiable trust-filtering test、Comparison、Negative controls。

### Question

Publicationを保存・relayできることと、Authority DomainのHead候補として受理することを分けられるか。PublicationとAttestationを別Objectとして扱えるか。

### Fixture

- 同一Authority Domainに対し、valid bindingでattestされた`p-valid -> r1`。
- Attestationなしの`p-unsigned -> r2`。
- unknown／unauthorized bindingの`p-untrusted -> r3`。
- PublicationとAttestationは別delivery順を持ち、Attestation-first caseも置く。
- TrustRuleはopaque bindingとAuthority Domainの対応だけをfixture評価する。

### Predictions

- 三PublicationすべてをRepositoryへ保存できる。
- accepted relationには`p-valid`だけが現れる。
- Attestation arrival orderは最終accepted relationを変えない。
- `r2`、`r3`はHeadSetとPublishedViewへ入らない。
- stored Publicationをすべてacceptedとみなすnegative evaluatorは不一致になる。
- Publication rowへsignature列を必須化しunsigned Publication自体を保存不能にする比較案は、relay／pending evaluation情報を失う。

### Required Evidence

- stored Publications。
- stored Attestations。
- trust diagnostics。
- accepted Publications。
- arrival-order equivalence。
- store-equals-trust negative mismatch。

### Rejectable Overclaims

- real signature verificationを行った。
- certificate path、revocation、key rotationを決定した。
- untrusted Publicationを永久保持すべきと決定した。

## E44: Offline Authorized Publishers Produce Multiple Heads

### Method Class

Falsifiable behavioral test、Negative control。

### Question

同じAuthority Domainの二authorized Publishersが`r0`からofflineで独立Rootを提示したとき、同期後のHeadSetが両方を保持し、arbitrary winnerを選ばないか。

### Fixture

- Peer AとPeer Bは独立SQLite filesを持ち、最初はaccepted `r0`を共有する。
- offlineでAは`r1`、Bは`r2`をcompleteにし、それぞれauthorized Publication／Attestationを作る。
- offline中の各Peer HeadSetと、相互exchange後の各Peer HeadSetを評価する。
- `r1`、`r2`はともに`r0`をparentとし、互いをancestorに持たない。

### Predictions

- offline中、Aは`{r1}`、Bは`{r2}`を各local observationとして持てる。
- 全必要Objects交換後、AとBはともに`{r1, r2}`を返す。
- `r1`と`r2`のRoot指定Viewは両方再現できる。
- multi-Head fixture用の`require-single-head` Profileはarbitrary mergeを行わず、`concurrent-heads(r1,r2)` diagnosticを返す。
- timestamp、lexical ID、delivery順によるLWW negative evaluatorは一Rootを失い不一致になる。

### Required Evidence

- Peer別pre-sync stored／accepted relations。
- exchange manifest。
- Peer別post-sync accepted relationsとHeadSet。
- `ViewAt(r1)`と`ViewAt(r2)`。
- fixed `require-single-head` Profileのdiagnostic。
- arbitrary-winner negative mismatch。

### Rejectable Overclaims

- arbitrary partitionでavailabilityを証明した。
- Byzantine Peerまたはkey compromiseに耐える。
- HeadSetが常に速やかに一要素へ収束する。
- multi-Head Identity Viewの一般的merge ruleを決定した。

## E45: Accepted Merge Root Reduces Ancestor Heads

### Method Class

Falsifiable behavioral test、Negative controls。

### Question

`r1`と`r2`をparentsに持つcomplete merge Root `r3`が提示・受理された後、HeadSetからancestorsだけを除き、Root historyとexact Viewsを失わないか。

### Fixture

- E44 post-sync stateをbaseにする。
- authorized Publisherが`parents={r1,r2}`の`r3`を構成する。
- `r3`のunaccepted段階とaccepted段階を別snapshotとして評価する。
- unrelated Authority DomainのRootも置き、cross-domain ancestryを除外する。

### Predictions

- `r3`保存またはPublication保存だけではHeadSetは`{r1,r2}`のまま。
- `r3` Publication受理後は対象Authority DomainのHeadSetが`{r3}`になる。
- `r1`、`r2`はstored Rootsと`ViewAt`から消えない。
- ancestorを蓄積するnegative evaluatorは`{r1,r2,r3}`となり不一致になる。
- Authority Domainを無視するnegative evaluatorはunrelated Rootを誤って除外または混入させる。

### Required Evidence

- before／after acceptance HeadSet。
- Root ancestry closure。
- Authority Domain isolation。
- historical `ViewAt` results。
- two negative mismatch markers。

### Rejectable Overclaims

- merge Rootのcontentsが自動的に正しい。
- semantic conflictがすべて解消済みである。
- old Rootsを物理削除してよい。
- E23を越えてindependent merge Root identity agreementを証明した。

## E46: Local and Peer Executors Preserve Final Meaning

### Method Class

Finite conformance test、Negative control。

### Question

同じlogical inputsをLocal／Synchronous Executorで一requestに合成した場合と、Peer／Asynchronous Executorで段階的に交換した場合に、最終的なaccepted Publications、HeadSet、Root指定Views、PublishedView／diagnosticsが一致するか。

### Fixture

- E41–E45の一つの固定operation traceをlogical input manifestとして与える。
- Local pathは一SQLite file内で各transitionを同期実行する。
- Peer pathは二SQLite filesへ分け、Publication／Attestationを別stepでexchangeする。
- intermediate observationsは別relationとして保持し、最終result比較へ混ぜない。

### Predictions

- 全必要Objects受信後のsemantic relationsはExecutor間で一致する。
- intermediate HeadSetは異なってよいが、各resultはそのsource snapshotを明示する。
- physical row IDs、insertion order、database file pathsは比較対象に現れない。
- Local pathだけPublication acceptanceを暗黙化しuntrusted inputを混ぜるnegative evaluatorは不一致になる。
- multi-Head時のPublishedView比較はE44で固定した`require-single-head` diagnosticに限定し、未決の一般merge ruleを仮定しない。

### Required Evidence

- shared logical input manifest。
- Executor別transition ledger。
- final semantic relation comparisonとmismatch count 0。
- permitted intermediate observation differences。
- fused-store-and-accept negative mismatch。

### Rejectable Overclaims

- 任意implementationまたはBackendのbehavioral equivalenceを証明した。
- asynchronous executionのperformanceまたはlivenessを検証した。
- thread safety、lock freedom、network retryを検証した。

## E47: Root Parents and Observed Heads Carry Different Information

### Method Class

Demonstration、Comparison。これはschemaで保持しない情報をqueryが復元できないことの実演であり、distributed hypothesisのfalsificationとは呼ばない。

### Question

Publication時にPublisherが観測したHeadSetを、Root parentsだけから十分に導出できるか。導出できない場合、その差をCore audit contractへ保持する価値があるか。

### Fixture

- 二Publicationが同じ`proposed_root_id`と同じRoot parentsを持つ。
- case AのPublisher observationは`{r1}`。
- case BのPublisher observationは`{r1,r2}`だが、Rootは`r2`をparentに含めない。
- observation付きshapeと、observationをdropしたshapeを並置する。
- inconsistent claim（observed Headがfixture snapshotに存在しない）もdiagnostic候補として置く。

### Predictions

- observation付きshapeはstale／unaware候補とdeliberate non-merge候補を区別できる。
- observationをdropすると二caseは同じRoot／Publication projectionへcollapseする。
- Root parentsだけではPublisher knowledgeを復元できない。
- ただし、この情報差だけでは`observed_head_ids`を必須採用する理由にならない。

### Required Evidence

- observation-preserving Publications。
- parents-only projection。
- collapse comparison。
- impossible observation diagnostic候補。
- 採用判断に必要な外部requirements一覧：audit、stale-write diagnosis、offline intent、privacy／metadata cost。

### Decision Gate

次のいずれかを理由付きで選ぶ。

1. Publicationの必須fieldにする。
2. optional audit extensionにする。
3. 別のoperation／receipt objectへ置く。
4. contract外として保存しない。

fixtureが区別可能性を示しただけで1を自動採用しない。Root parentsとの不整合policyを定義できない場合も必須化しない。

## Expected Output Families

Acceptance作成時、最低限次のrelation familiesへ個別expected TSVとsort keyを持たせる。

```text
root-completion
view-at-root
stored-publications
stored-attestations
trust-diagnostics
accepted-publications
headset-by-observation
published-view-or-diagnostic
peer-exchange-manifest
executor-final-comparison
publication-observation-comparison
evaluation-input-revisions
```

複数relationを一つのuntyped TSVへ混ぜない。空outputもzero-byte expectedとして固定する。

## Exit Gate for This Plan

- 各Eがmethod class、question、fixture、prediction、evidence、overclaimを持つ。
- E41／E42がread-your-writesとunaccepted-data非漏洩を同時に表す。
- E43がstorage、attestation、trust acceptanceを分ける。
- E44／E45がmulti-Headをvalid stateとして保持し、受理後だけancestor reductionする。
- E46がBackendとExecutorを直交させ、intermediate differenceをfalse failureにしない。
- E47がdemonstrationであり、必須field採用を循環的に正当化しない。
- E23／E29の再実験と新規差分が明示される。
- 全実験がSQLite、POSIX sh、sed、awkの範囲で実装可能である。
- Rust、real crypto、network、thread、public publicationへscope creepしない。

## Completion Evidence for a Future Execution Goal

このPLAN完了は実験GREENを意味しない。将来のexecution Goalは次を別途必要とする。

- review findingsを反映したAcceptance contract。
- implementation前に固定されたexpected TSV。
- experiments構造へ対応するrunner。
- t-wada RED／GREEN／REFACTOR commit history。
- 固有markerとinner status 1を持つ全negative controls。
- append-only TDD ledger、worklogs、RESULTS、Exit Audit。
- existing suitesのregression evidence。
- public repository未変更の確認。

## References

- [Distributed Identity Authority、Publication、View](../docs/distributed-identity-authority-publication-and-view.ja.md)
- [E16–E18 Results](RESULTS-E16-E18.md)
- [E19–E24 Results](RESULTS-E19-E24.md)
- [E25–E30 Results](RESULTS-E25-E30.md)
- [E31–E35 Results](RESULTS-E31-E35.md)
- [Pair／Tuple Decision](DECISION-PAIR-TUPLE.md)
- [Epoch Rotation Results](RESULTS-EPOCH-ROTATION.md)

## Correction 1 — 2026-07-17T13:14:00+09:00 — Acceptance boundary decisions

[E41–E47 Acceptance](ACCEPTANCE-E41-E47.md)作成前の境界精査により、次をauthoritative correctionとする。旧記述は計画時の候補として残す。

### C1.1 Root ancestryはAuthority ownershipを意味しない

Rootはordinary Repository Objectであり、Authority Domainとの結び付きはPublicationが作る。別Authorityがdescendant Rootを受理しても、元AuthorityのHeadSetを縮めない。HeadSetのancestor reductionは同じAuthority Domainで受理されたproposed Rootsの集合内で行う。

E45の「Authority Domainを跨ぐRoot parentをinvalidとするか」という問いはcategory errorとして棄却する。保存可能性とHead acceptanceを分け、cross-domain global reductionをnegative controlにする。

### C1.2 Unknown observed Headはsnapshot-relative warningである

E47初版の`impossible observation diagnostic候補`は過剰である。Publisherが観測したと主張するRootをlocal evaluation snapshotで解決できなくても、虚偽、存在不能、malformedとは限らない。expected codeは`unverifiable-observed-head`、detailは`snapshot-relative-warning`とする。

### C1.3 Multi-Head PublishedViewをfixture Profileへ限定する

E44／E46は一般merge ruleを採用せず、`profile-require-single-head-v1`がmulti-Headで`concurrent-heads` diagnosticとmember Rootsを返すcaseだけを固定する。

### C1.4 Main manifestへ混在させない

E44／E46は独立SQLite filesを必要とする。全Eを一つの`:memory:` manifest shapeへ押し込まず、将来の専用suiteが35 expected relationsを検査する。既存main runnerは178 evaluationsを維持する。
