---
Type: RESULTS
Updated: 2026-07-17T13:51:02+09:00
Status: active
Tags: licium, model, results, e41, e42, e43, e44, e45, e46, e47, publication, headset, view
Description: E41–E47の35 relations、10 negative identities、Local／Peer SQLite実行、設計帰結、未証明事項を統合した結果記録。
---

# E41–E47 Root、Publication、HeadSet、View Results

## Outcome

fixture実装前にcommit `9fd40af4`で固定した35 expected TSVを変更せず、E41–E47の全relationsがGREENになった。十negative identitiesは、実sourceとfixed expectedに対する固有output mismatchとして全て検出された。

```text
positive targeted tests: 7
positive relations:      35
negative identities:     10
SQLite files in E44:      2 per run
SQLite files in E46:      3 per run
```

このbatchの結論は、Liciumの全分散protocolを実装したことではない。Root、Publication、Attestation、Trust evaluation、HeadSet、Root指定Viewを分けた論理contractが、同じSQLite Backend上の同期Local executionと段階的Peer executionへ写像でき、固定反例を検出できたという限定的結果である。

## Per-Experiment Results

### E41 — Root receipt and ViewAt

complete `r1`へのwrite receiptから、Publication前でも`ViewAt(r1)`が`new`を返した。同じobservationのPublishedViewはaccepted `r0`から`old`を返した。不完全Rootはmissing association diagnosticになり、partial Identityを返さなかった。

stale-only mutantとpartial-root mutantを別々に検出した。

### E42 — Unaccepted Root non-leakage

unpublished Rootとunaccepted RootをRepositoryに保存し、explicit Root readでは二sentinelsを返した。一方、PublishedViewはaccepted Publicationだけを入力にし、zero-byte secret-leak relationを維持した。

stored complete Rootsを全unionするmutantは、両sentinel bytesをactual diffへ漏らした場合だけnegative controlを通過した。

### E43 — Publication、Attestation、Trust

PublicationとAttestationを別Objectsとしてdeliveryし、Attestation-firstとPublication-firstの最終accepted setが一致した。unsigned Publicationとunknown bindingを別diagnosticsにし、`trust-v1`が許可する一Publicationだけをacceptedにした。

`stored = trusted` mutantと、Attestation-firstを捨てるorder-sensitive mutantを検出した。

### E44 — Offline multi-Head

`peer-a.sqlite`と`peer-b.sqlite`を別々に作り、共通baseから`r1`と`r2`をofflineで進めた。Root、RootParent、State Object、RootMember、Publication、AttestationをSQL export/importした後、両PeerがHeadSet `{r1,r2}`、二Root Views、`concurrent-heads` diagnosticを独立に再導出した。

Root IDの`MIN`を選ぶmutantはoffline single-Headでは一致し、post-syncだけで一branchを失った。

### E45 — Accepted merge and Authority-scoped reduction

merge Rootの保存、Publication保存、Attestation受理を別observationsにした。Rootまたはunattested Publicationの保存だけではHeadSetは`{r1,r2}`のままで、受理後だけ`{r3}`になった。`r1/r2`はcomplete historical Rootsとして読み続けられた。

別Authorityが`r3`のdescendantをHeadとして受理しても、main Authorityの`r3`は消えなかった。Root DAGはglobalに保存できるが、HeadSet reduction domainは同じAuthorityでacceptedなproposed Rootsである。

ancestor accumulationとcross-Authority global reductionを別mutantsとして検出した。

### E46 — Local／Peer Executor equivalence

Local pathは一SQLite fileでPublisher actionsを同期合成した。Peer pathは二SQLite filesでbranches、untrusted proposal、mergeを段階交換した。両pathはconcurrent Headsとfinal merge Headを同じTrust／Profile revisionsで観測した。

attached databases間で次のsymmetric differencesを計算し、全て0だった。

```text
accepted Publications
final HeadSet
intermediate concurrent Heads
final Published root/id/value
Roots, RootParents, State Objects, RootMembers, Publications, Attestations
trust diagnostics
Root-scoped state Views
```

Local pathだけstorageとtrust acceptanceを融合するmutantは、non-vacuous untrusted `px/rx`をaccepted結果へ混入した。

### E47 — Publisher observation information

同じproposed RootとRoot parentsを持つ二Publicationsは、observed Headsを保持すればaware／unawareを区別できた。observationを落としたparents-only projectionは一shapeへcollapseした。exact set differenceはmember countでなく双方向`EXCEPT`で確認した。

local snapshotにないobserved Headは、虚偽と断定せず`snapshot-relative-warning`になった。Root parentsをobserved Headsとして代用するmutantはaware／unaware差とunknown observationを失った。

E47はschema capacityのDemonstrationであり、`observed_head_ids`必須化のfalsifiable proofではない。

## Design Consequences

### 1. HeadSet is a derived View

HeadSetをmutable pointerとして保存する必要はない。explicit Repository snapshot、Authority Domain、Trust revisionからaccepted Publicationsを導き、同じAuthority内のaccepted descendantsが持つancestorsを除ける。

```text
StoredRoot != ProposedHead != AcceptedHead
```

### 2. ViewAt and PublishedView are distinct selectors

complete RootはHead acceptance前でも明示指定して評価できる。その能力は、unaccepted RootをPublishedViewへ混入する権限ではない。read-your-writesとtrust-filtered public stateを別contractにできる。

### 3. The reference path should expose asynchronous boundaries

SQLite BackendだけでLocal／SynchronousとPeer／Asynchronousの両execution pathsを表現できた。reference implementationの主conformance pathは、Root生成、Publication、Attestation、Trust evaluation、HeadSet derivationを別段階として観測可能にする。Local executorは同じtransitionsを同期合成できる。

### 4. Root ancestry is not Authority ownership

Rootはordinary Repository Objectである。Authority bindingはPublication acceptanceが作る。Root DAG traversalへAuthority filterを入れるのではなく、accepted proposal setをAuthorityごとに作った後、その集合内でancestry reductionする。

### 5. Publisher observation should be optional and separate

E47の情報差とLiciumのaudit／offline diagnosis要件を合わせると、Root parentsだけへPublisher knowledgeを潰すべきではない。一方、Head acceptanceに必須とするとprivacy cost、不整合policy、metadata負担を全Publicationへ強制する。

暫定結論は次である。

> 最小Publicationへ`observed_head_ids`を必須化しない。必要なdeploymentは、Publicationを参照するoptional typed `PublicationObservation` Objectとしてobserved Headsとevaluation snapshot evidenceを保存する。HeadSet acceptanceは、Profileが明示しない限りこのObjectへ依存しない。

この名称、fields、Attestation bindingは未確定であり、Rust typeではない。

## TDD History

Acceptanceは全REDより前の`9fd40af4`にある。各EのREDとGREENは別commitsである。

```text
E41 RED a222e355bb17 -> GREEN b1de783c4f14 -> TEST e672b0af80f5
E42 RED f2b90f7a9752 -> GREEN 4329cbc8a65b -> TEST 7d24bef4c8f1
E43 RED dd280a1539ab -> GREEN 0f28289f69e3 -> TEST 3415e7fc887b
E44 RED 8c496eaaed81 -> GREEN 186d1ea855e2 -> TEST 7787a322e3fc
E45 RED c5666a19549c -> GREEN a2d31fb72dfa -> TEST d25abeca2087
E46 RED 762b184d02db -> GREEN 2253c8d571d4 -> TEST df22984a0f09
E47 RED f21db24eedf6 -> GREEN 46dd279d8e4b -> TEST 68eee06f9893
```

REFACTOR commitsはsquashしていない。E46 stored object coverage、E47 exact set comparison、E46 Published value comparisonは後続self-auditで強化し、ledgerに旧claimの不足を残した。

## Supported

- fixed fixturesでRoot receiptからunpublished complete Rootを評価できる。
- fixed fixturesでunaccepted RootsをPublishedViewから除外できる。
- Publication保存、Attestation保存、Trust acceptanceを別relationsにできる。
- 二つの独立SQLite filesでoffline Headsを保持・交換し、multi-Headを失わず再導出できる。
- merge Publication受理後だけAuthority-scoped HeadSetをreduceできる。
- fixed traceでLocal／Peer Executorsの最終semantic relationsを一致させられる。
- Root parentsとPublisher observed Headsは異なる情報を持ち得る。

## Not Supported

- real signature、certificate path、key rotation、revocation、PQC。
- real network、packet loss、retry、concurrent scheduling、crash recovery。
- consensus、quorum、leader election、Byzantine tolerance、unbounded convergence。
- performance、latency、availability、Spanner behavior。
- content-derived Root、hash、exact wire encoding。
- arbitrary DAG cycle behaviorまたはmalicious ancestry。
- multi-Head Identity一般merge rule。
- optional `PublicationObservation`のfinal schemaまたは必須性。
- traditional SAML／OIDC FederationまたはDID protocol。

## Regression Snapshot

2026-07-17T13:49+09:00以降、次は全てstatus 0だった。

```text
E41–E47 suite:             7 targeted + 10 negative identities
main semantic runner:      178 evaluations
state contract:            4 checks
distributed repository:    6 targeted + 8 negative identities
repository kernel:         6 targeted + 11 negative identities
kernel prototype:          13 checks
pair/tuple:                all PT1–PT5 checks
epoch rotation:            4 positive + 21 negative identities
```

## References

- [Plan](PLAN-E41-E47.md)
- [Acceptance](ACCEPTANCE-E41-E47.md)
- [TDD Ledger](TDD-E41-E47.md)
- [Exit Audit](EXIT-AUDIT-E41-E47.md)
- [Japanese design result](../docs/distributed-publication-view-experiments-e41-e47.ja.md)
- [English design result](../docs/distributed-publication-view-experiments-e41-e47.en.md)
