---
Type: SPEC
Updated: 2026-07-17T13:14:00+09:00
Status: draft
Tags: licium, model, acceptance, e41, e42, e43, e44, e45, e46, e47, publication, headset, view
Description: E41–E47 fixture実装前に35 expected relations、10 negative identities、Peer／Local harness、Trust/Profile pin、Root／Authority境界を固定するAcceptance contract。
---

# E41–E47 Acceptance Contract

## Recording Rule

本fileと`model/experiments/e41-*`から`e47-*`の35 expected TSVは、source、evaluator、runner、fixture、manifest、self-testより先に固定する。以後はappend-onlyとし、誤りはtimestamp付きCorrectionで元の記録を残す。actual outputへexpectedを黙って合わせない。

本Acceptanceの作成Goalではfixtureを実装しない。次のexecution Goalが各Eをt-wada式RED → GREEN → negative control → REFACTORで進める。

## Batch Contract

```text
expected relations:
    E41 5
    E42 6
    E43 6
    E44 6
    E45 4
    E46 4
    E47 4
    total 35

negative identities:
    E41 2
    E42 1
    E43 2
    E44 1
    E45 2
    E46 1
    E47 1
    total 10
```

E41–E47は既存`run-experiments.sh`のmain manifestへ追加しない。E44／E46が独立SQLite filesを必要とし、35 relationsを単一in-memory queryへ潰すとExecutor境界を隠すためである。将来の`run-publication-view-tests.sh`が七targeted testsと十negative identitiesを構成する。main semantic runnerは178 evaluationsのまま回帰する。

全expectedはheaderなし、`LC_ALL=C`、SQLite `-noheader -tabs`、relationごとの明示的sort keyで比較する。`-`はnullable fixture fieldを可視化するplaceholderであり、Core Valueまたはwire encodingではない。

## Shared Semantic Constraints

### Object and Authority boundary

Root、Publication、PublicationAttestation、KeyBindingは別のtyped Repository Objectsとしてdecode／validateする候補だが、fixture tableはCore schemaまたはRust typeではない。RootはAuthorityに所有されない。Authority Domainとの関係はPublication acceptanceから生じる。

```text
RootParent(child, parent)
Publication(authority_domain, proposed_root)
```

したがって、別Authorityがあるdescendant Rootを受理しても、元AuthorityのHeadSetからancestorを除かない。HeadSetのancestor reduction domainは、同じAuthority Domainで受理されたproposed Rootsである。

### Evaluation observation

HeadSet／PublishedViewの各観測は次をpinする。

```text
peer database snapshot
trust_revision
profile_revision
```

fixtureでは`trust-v1`、`profile-value-v1`、`profile-require-single-head-v1`等のopaque tokensを使う。wall-clock上のcurrent Trust Ruleを暗黙参照しない。

### Result envelopes

`ViewAt` resultは少なくともobservation、Root、Identity Definition、Profile revision、Context selector、publication state、ID、Valueを持つ。PublishedView resultはAuthority Domainとsource Headを持つ。HeadSetが複数で`profile-require-single-head-v1`を使う場合、Valueを返さず`concurrent-heads` diagnosticとmember Rootsを別relationsで返す。

### Trust fixture limitation

Attestation bytes、Key Binding、Trust Ruleはopaque tokensである。SQL equalityはreal signature verification、certificate path、revocation、rotation、AAL評価を証明しない。受理はfixture内の明示的binding-to-authority ruleだけで導出する。

## Harness and TDD Contract

将来のexecution Goalは各Eについて次を満たす。

1. 本Acceptance commitのdescendantとしてtarget testを追加する。
2. REDではimplementation artifactが存在しないためstatus 1となり、`not ok eNN-<name>: implementation missing`という固有reasonを出す。
3. SQL syntax error、missing sqlite3、expected欠損、temporary database作成失敗はbehavioral REDとして数えない。
4. GREENはexpectedを変更せず、最小source／evaluator／runnerを追加する。
5. negative evaluatorは実sourceと実expectedへ対してstatus 0で実行完了し、inner comparisonだけがstatus 1になる。
6. outer self-testは`not ok <negative-identity> (output mismatch)`という固有markerとinner status 1の両方を要求する。
7. REFACTORまたは変更不要理由をworklogへ記録し、targeted test、negative controls、全既存suiteをgreenに保つ。
8. command、status、actual、failure、correction、commit IDをTDD ledger／worklogへappendする。

Peer testsは各Peerに独立SQLite fileを割り当てる。同じdatabaseをPeer labelだけ変えて読む実装はAcceptance違反である。実networkと同時process schedulingは要求せず、export／import phaseをPOSIX shで順次driveしてよい。

## E41 Acceptance — Root Receipt and ViewAt

### Fixture Constraints

- accepted `e41-r0`は`x -> old`を一件持つ。
- state transition receipt `receipt-r1`はcomplete `e41-r1`を指し、`x -> new`を持つ。
- `e41-r1`のPublicationは存在しない。
- `e41-rbroken`はrequired members二件のうち一件だけを持つ。
- observation `obs-after-write`は`trust-v1`、`profile-value-v1`をpinする。

### Expected Relations

`root-completion`、columns=`root,result,required_count,present_count,missing_count`、sort=`root`:

```text
e41-r0<TAB>complete<TAB>1<TAB>1<TAB>0
e41-r1<TAB>complete<TAB>1<TAB>1<TAB>0
e41-rbroken<TAB>unavailable<TAB>2<TAB>1<TAB>1
```

`receipt-resolution`、columns=`receipt,root,result`、sort=`receipt`:

```text
receipt-r1<TAB>e41-r1<TAB>resolved
```

`view-at-root`、columns=`observation,root,identity_definition,profile_revision,context_selector,publication_state,id,value`、sort=`observation,root,id,value`:

```text
obs-after-write<TAB>e41-r1<TAB>identity-default<TAB>profile-value-v1<TAB>context-default<TAB>unpublished<TAB>x<TAB>new
```

`published-view`、columns=`observation,authority_domain,source_root,identity_definition,profile_revision,context_selector,acceptance_state,id,value`、sort=`observation,authority_domain,id,value`:

```text
obs-after-write<TAB>authority-main<TAB>e41-r0<TAB>identity-default<TAB>profile-value-v1<TAB>context-default<TAB>accepted<TAB>x<TAB>old
```

`diagnostics`、columns=`observation,root,code,member_kind,member_id,detail`、sort=`observation,root,code,member_kind,member_id`:

```text
obs-after-write<TAB>e41-rbroken<TAB>incomplete-root<TAB>association<TAB>x/new<TAB>missing-member
```

### Negative Identities

```text
e41-negative-stale-only-view:
    receiptを無視してPublishedViewだけをread-your-writes resultにする

e41-negative-partial-root-view:
    e41-rbrokenのpresent memberをpartial Identityとして返す
```

各markerは共通template、inner status 1とする。

## E42 Acceptance — Unaccepted Root Non-Leakage

### Fixture Constraints

- `e42-r0`は`x -> public-value`。
- `e42-r-private-unpublished`は`x -> must-not-leak-unpublished`。
- `e42-r-private-unaccepted`は`x -> must-not-leak-unaccepted`。
- `e42-p0`だけが`authority-main`でaccepted。private-unacceptedのPublicationは保存済みだがAttestation／Trust条件を満たさない。
- explicit `ViewAt`は比較のためprivate Valuesを返すが、PublishedViewはaccepted HeadSetだけを入力にする。

### Expected Relations

`stored-roots`、columns=`root,availability`、sort=`root`:

```text
e42-r-private-unaccepted<TAB>complete
e42-r-private-unpublished<TAB>complete
e42-r0<TAB>complete
```

`accepted-publications`、columns=`publication,authority_domain,root`、sort=`publication`:

```text
e42-p0<TAB>authority-main<TAB>e42-r0
```

`headset`、columns=`observation,authority_domain,root`、sort=`observation,authority_domain,root`:

```text
obs-published<TAB>authority-main<TAB>e42-r0
```

`view-at-root`、columns=`observation,root,publication_state,id,value`、sort=`root,id,value`:

```text
obs-explicit<TAB>e42-r-private-unaccepted<TAB>unaccepted<TAB>x<TAB>must-not-leak-unaccepted
obs-explicit<TAB>e42-r-private-unpublished<TAB>unpublished<TAB>x<TAB>must-not-leak-unpublished
```

`published-view`、columns=`observation,authority_domain,source_root,id,value`、sort=`observation,authority_domain,id,value`:

```text
obs-published<TAB>authority-main<TAB>e42-r0<TAB>x<TAB>public-value
```

`published-secret-leaks`、columns=`observation,source_root,id,value`、sort=`observation,source_root,id,value`はzero-byte expectedである。

### Negative Identity

```text
e42-negative-unaccepted-root-union-leak:
    stored complete Rootsを無条件unionし、二sentinelをPublishedViewへ混入する
```

inner status 1に加え、actualに両sentinel bytesが存在することをouter testで確認する。

## E43 Acceptance — Storage, Attestation, and Trust

### Fixture Constraints

二traceは最終的に同じObjectsを持ち、delivery順だけが異なる。

```text
e43-p-valid     -> e43-r1, attested by binding-valid
e43-p-unsigned  -> e43-r2, no Attestation
e43-p-untrusted -> e43-r3, attested by binding-unknown
```

`trust-v1`は`binding-valid`だけを`authority-main`のPublicationへ許可する。Attestation-firstでpending Attestationを捨てない。

### Expected Relations

`delivery-ledger`、columns=`trace,step,kind,object_id`、sort=`trace,step`:

```text
attestation-first<TAB>1<TAB>attestation<TAB>e43-a-valid
attestation-first<TAB>2<TAB>publication<TAB>e43-p-valid
attestation-first<TAB>3<TAB>publication<TAB>e43-p-unsigned
attestation-first<TAB>4<TAB>attestation<TAB>e43-a-untrusted
attestation-first<TAB>5<TAB>publication<TAB>e43-p-untrusted
publication-first<TAB>1<TAB>publication<TAB>e43-p-valid
publication-first<TAB>2<TAB>attestation<TAB>e43-a-valid
publication-first<TAB>3<TAB>publication<TAB>e43-p-unsigned
publication-first<TAB>4<TAB>publication<TAB>e43-p-untrusted
publication-first<TAB>5<TAB>attestation<TAB>e43-a-untrusted
```

`stored-publications`、columns=`trace,publication,authority_domain,root`、sort=`trace,publication`:

```text
attestation-first<TAB>e43-p-unsigned<TAB>authority-main<TAB>e43-r2
attestation-first<TAB>e43-p-untrusted<TAB>authority-main<TAB>e43-r3
attestation-first<TAB>e43-p-valid<TAB>authority-main<TAB>e43-r1
publication-first<TAB>e43-p-unsigned<TAB>authority-main<TAB>e43-r2
publication-first<TAB>e43-p-untrusted<TAB>authority-main<TAB>e43-r3
publication-first<TAB>e43-p-valid<TAB>authority-main<TAB>e43-r1
```

`stored-attestations`、columns=`trace,attestation,publication,binding`、sort=`trace,attestation`:

```text
attestation-first<TAB>e43-a-untrusted<TAB>e43-p-untrusted<TAB>binding-unknown
attestation-first<TAB>e43-a-valid<TAB>e43-p-valid<TAB>binding-valid
publication-first<TAB>e43-a-untrusted<TAB>e43-p-untrusted<TAB>binding-unknown
publication-first<TAB>e43-a-valid<TAB>e43-p-valid<TAB>binding-valid
```

`trust-diagnostics`、columns=`trace,publication,code,detail`、sort=`trace,publication,code`:

```text
attestation-first<TAB>e43-p-unsigned<TAB>missing-attestation<TAB>authority-main
attestation-first<TAB>e43-p-untrusted<TAB>unauthorized-binding<TAB>binding-unknown
publication-first<TAB>e43-p-unsigned<TAB>missing-attestation<TAB>authority-main
publication-first<TAB>e43-p-untrusted<TAB>unauthorized-binding<TAB>binding-unknown
```

`accepted-publications`、columns=`trace,publication,authority_domain,root,trust_revision`、sort=`trace,publication`:

```text
attestation-first<TAB>e43-p-valid<TAB>authority-main<TAB>e43-r1<TAB>trust-v1
publication-first<TAB>e43-p-valid<TAB>authority-main<TAB>e43-r1<TAB>trust-v1
```

`order-equivalence`、columns=`trace,accepted_count,head_root,difference_from_reference`、sort=`trace`:

```text
attestation-first<TAB>1<TAB>e43-r1<TAB>0
publication-first<TAB>1<TAB>e43-r1<TAB>0
```

### Negative Identities

```text
e43-negative-store-equals-trust:
    全stored Publicationsをacceptedにする

e43-negative-drop-attestation-first:
    Publication未到着時のAttestationを捨て、valid Publicationを未受理にする
```

## E44 Acceptance — Offline Multi-Head

### Fixture Constraints

- Peer AとPeer Bは独立SQLite filesで、accepted `e44-r0`とTrust inputsを共有して開始する。
- offlineでAは`e44-r1`、Bは`e44-r2`を`e44-r0`から作る。
- `e44-p1`／`e44-a1`と`e44-p2`／`e44-a2`はどちらも`authority-main`でauthorized。
- `e44-r1`は`x -> value-a`、`e44-r2`は`x -> value-b`。
- exchangeはRoot、state object、Publication、Attestationを相互に送る。
- `profile-require-single-head-v1`はmulti-HeadでValueを選ばずdiagnosticを返す。

### Expected Relations

`headset-by-observation`、columns=`peer,observation,authority_domain,root`、sort=`peer,observation,root`:

```text
peer-a<TAB>offline<TAB>authority-main<TAB>e44-r1
peer-a<TAB>post-sync<TAB>authority-main<TAB>e44-r1
peer-a<TAB>post-sync<TAB>authority-main<TAB>e44-r2
peer-b<TAB>offline<TAB>authority-main<TAB>e44-r2
peer-b<TAB>post-sync<TAB>authority-main<TAB>e44-r1
peer-b<TAB>post-sync<TAB>authority-main<TAB>e44-r2
```

`exchange-manifest`、columns=`sender,receiver,kind,object_id`、sort=`sender,receiver,kind,object_id`:

```text
peer-a<TAB>peer-b<TAB>attestation<TAB>e44-a1
peer-a<TAB>peer-b<TAB>publication<TAB>e44-p1
peer-a<TAB>peer-b<TAB>root<TAB>e44-r1
peer-a<TAB>peer-b<TAB>state-object<TAB>e44-o1
peer-b<TAB>peer-a<TAB>attestation<TAB>e44-a2
peer-b<TAB>peer-a<TAB>publication<TAB>e44-p2
peer-b<TAB>peer-a<TAB>root<TAB>e44-r2
peer-b<TAB>peer-a<TAB>state-object<TAB>e44-o2
```

`accepted-publications`、columns=`peer,observation,publication,authority_domain,root`、sort=`peer,observation,publication`:

```text
peer-a<TAB>post-sync<TAB>e44-p1<TAB>authority-main<TAB>e44-r1
peer-a<TAB>post-sync<TAB>e44-p2<TAB>authority-main<TAB>e44-r2
peer-b<TAB>post-sync<TAB>e44-p1<TAB>authority-main<TAB>e44-r1
peer-b<TAB>post-sync<TAB>e44-p2<TAB>authority-main<TAB>e44-r2
```

`view-at-root`、columns=`peer,observation,root,id,value`、sort=`peer,root,id,value`:

```text
peer-a<TAB>post-sync<TAB>e44-r1<TAB>x<TAB>value-a
peer-a<TAB>post-sync<TAB>e44-r2<TAB>x<TAB>value-b
peer-b<TAB>post-sync<TAB>e44-r1<TAB>x<TAB>value-a
peer-b<TAB>post-sync<TAB>e44-r2<TAB>x<TAB>value-b
```

`published-diagnostics`、columns=`peer,observation,authority_domain,profile_revision,code,head_count`、sort=`peer,observation`:

```text
peer-a<TAB>post-sync<TAB>authority-main<TAB>profile-require-single-head-v1<TAB>concurrent-heads<TAB>2
peer-b<TAB>post-sync<TAB>authority-main<TAB>profile-require-single-head-v1<TAB>concurrent-heads<TAB>2
```

`diagnostic-heads`、columns=`peer,observation,code,root`、sort=`peer,observation,root`:

```text
peer-a<TAB>post-sync<TAB>concurrent-heads<TAB>e44-r1
peer-a<TAB>post-sync<TAB>concurrent-heads<TAB>e44-r2
peer-b<TAB>post-sync<TAB>concurrent-heads<TAB>e44-r1
peer-b<TAB>post-sync<TAB>concurrent-heads<TAB>e44-r2
```

### Negative Identity

```text
e44-negative-arbitrary-lww:
    Root IDまたはdelivery ordinalで一Headだけを選ぶ
```

actualは少なくとも一方のRootと`concurrent-heads` diagnosticを失い、inner status 1になる。

## E45 Acceptance — Accepted Merge and Domain-Scoped Reduction

### Fixture Constraints

- E44 post-sync相当の`e45-r1`、`e45-r2`をbaseにする。
- `e45-r3`はparents `e45-r1`、`e45-r2`を持つcomplete Root。
- observationは`before-r3`、`root-stored`、`publication-stored`、`after-accepted`。
- `publication-stored`では`e45-p3`はあるがAttestationがなく、まだunaccepted。
- `after-accepted`で`e45-p3`／`e45-a3`が受理される。
- `authority-other`は`e45-rother`を受理し、`e45-rother`のparentは`e45-r3`である。
- Root ancestryはrepository-globalに保存できるが、HeadSet reductionはAuthority Domainごとのaccepted proposed Rootsだけで行う。

### Expected Relations

`headset-by-observation`、columns=`observation,authority_domain,root`、sort=`observation,authority_domain,root`:

```text
after-accepted<TAB>authority-main<TAB>e45-r3
after-accepted<TAB>authority-other<TAB>e45-rother
before-r3<TAB>authority-main<TAB>e45-r1
before-r3<TAB>authority-main<TAB>e45-r2
publication-stored<TAB>authority-main<TAB>e45-r1
publication-stored<TAB>authority-main<TAB>e45-r2
root-stored<TAB>authority-main<TAB>e45-r1
root-stored<TAB>authority-main<TAB>e45-r2
```

`ancestry-status`、columns=`observation,authority_domain,root,status`、sort=`observation,authority_domain,root`:

```text
after-accepted<TAB>authority-main<TAB>e45-r1<TAB>accepted-ancestor
after-accepted<TAB>authority-main<TAB>e45-r2<TAB>accepted-ancestor
after-accepted<TAB>authority-main<TAB>e45-r3<TAB>head
after-accepted<TAB>authority-other<TAB>e45-rother<TAB>head
```

`retained-roots`、columns=`observation,root,availability`、sort=`observation,root`:

```text
after-accepted<TAB>e45-r1<TAB>complete
after-accepted<TAB>e45-r2<TAB>complete
after-accepted<TAB>e45-r3<TAB>complete
after-accepted<TAB>e45-rother<TAB>complete
```

`historical-view-at-root`、columns=`observation,root,id,value`、sort=`root,id,value`:

```text
after-accepted<TAB>e45-r1<TAB>x<TAB>value-a
after-accepted<TAB>e45-r2<TAB>x<TAB>value-b
```

### Negative Identities

```text
e45-negative-ancestor-accumulation:
    accepted ancestorsをHeadSetへ残して{r1,r2,r3}にする

e45-negative-global-cross-authority-reduction:
    authority-otherのdescendant r-otherを理由にauthority-mainのr3まで除く
```

## E46 Acceptance — Local and Peer Executor Equivalence

### Fixture Constraints

同じlogical traceはauthorized `e46-r1`、`e46-r2`、両者をparentsに持つ`e46-r3`を生成する。Local pathは一SQLite fileで各Publisher actionを同期合成する。Peer pathは二SQLite filesでbranchesとmergeを別phaseに交換する。

両pathは一度`{e46-r1,e46-r2}`を観測し、`profile-require-single-head-v1`で`concurrent-heads`を返した後、最終`{e46-r3}`へ進む。intermediate snapshotのwall-clock同時性は要求しない。

### Expected Relations

`transition-ledger`、columns=`executor,step,action,root,result`、sort=`executor,step`:

```text
local<TAB>1<TAB>apply-root-publication-attestation<TAB>e46-r1<TAB>accepted
local<TAB>2<TAB>apply-root-publication-attestation<TAB>e46-r2<TAB>accepted
local<TAB>3<TAB>derive-headset<TAB>-<TAB>concurrent-heads
local<TAB>4<TAB>apply-root-publication-attestation<TAB>e46-r3<TAB>accepted
local<TAB>5<TAB>derive-headset<TAB>-<TAB>e46-r3
peer<TAB>1<TAB>peer-a-complete<TAB>e46-r1<TAB>local-only
peer<TAB>2<TAB>peer-b-complete<TAB>e46-r2<TAB>local-only
peer<TAB>3<TAB>exchange-branches<TAB>-<TAB>synchronized
peer<TAB>4<TAB>derive-headset<TAB>-<TAB>concurrent-heads
peer<TAB>5<TAB>peer-a-complete<TAB>e46-r3<TAB>local-only
peer<TAB>6<TAB>exchange-merge<TAB>e46-r3<TAB>synchronized
peer<TAB>7<TAB>derive-headset<TAB>-<TAB>e46-r3
```

`published-observations`、columns=`executor,phase,authority_domain,result,head_count,root`、sort=`executor,phase,root`:

```text
local<TAB>concurrent<TAB>authority-main<TAB>concurrent-heads<TAB>2<TAB>e46-r1
local<TAB>concurrent<TAB>authority-main<TAB>concurrent-heads<TAB>2<TAB>e46-r2
local<TAB>final<TAB>authority-main<TAB>single-head<TAB>1<TAB>e46-r3
peer<TAB>concurrent<TAB>authority-main<TAB>concurrent-heads<TAB>2<TAB>e46-r1
peer<TAB>concurrent<TAB>authority-main<TAB>concurrent-heads<TAB>2<TAB>e46-r2
peer<TAB>final<TAB>authority-main<TAB>single-head<TAB>1<TAB>e46-r3
```

`final-comparison`、columns=`relation_name,difference_count`、sort=`relation_name`:

```text
accepted-publications<TAB>0
headset<TAB>0
intermediate-published-diagnostic<TAB>0
published-result<TAB>0
stored-objects<TAB>0
trust-diagnostics<TAB>0
view-at-root<TAB>0
```

`evaluation-input-revisions`、columns=`executor,phase,trust_revision,profile_revision`、sort=`executor,phase`:

```text
local<TAB>concurrent<TAB>trust-v1<TAB>profile-require-single-head-v1
local<TAB>final<TAB>trust-v1<TAB>profile-require-single-head-v1
peer<TAB>concurrent<TAB>trust-v1<TAB>profile-require-single-head-v1
peer<TAB>final<TAB>trust-v1<TAB>profile-require-single-head-v1
```

### Negative Identity

```text
e46-negative-fused-store-and-accept:
    Local pathだけstored PublicationをAttestation／Trust evaluationなしでacceptedにする
```

## E47 Acceptance — Publisher Observation Information

### Fixture Constraints

evaluation snapshotのHeadSetは`{e47-r1,e47-r2}`。

- `e47-p-unaware`は`e47-r3`を提示し、Root parentもobserved Headsも`e47-r1`だけ。
- `e47-p-aware`は同じ`e47-r3`を提示し、Root parentは`e47-r1`だけだがobserved Headsは`e47-r1,e47-r2`。
- `e47-p-unverifiable`は`e47-r4`を提示し、observed Headにlocal evaluation snapshotで解決不能な`e47-r-missing`を含む。
- unknown observationを虚偽またはimpossibleと断定しない。snapshot-relative warningだけを返す。

### Expected Relations

`observation-preserving`、columns=`publication,proposed_root,observed_head`、sort=`publication,observed_head`:

```text
e47-p-aware<TAB>e47-r3<TAB>e47-r1
e47-p-aware<TAB>e47-r3<TAB>e47-r2
e47-p-unaware<TAB>e47-r3<TAB>e47-r1
e47-p-unverifiable<TAB>e47-r4<TAB>e47-r-missing
```

`parents-only-projection`、columns=`proposed_root,parent,publication_object_count,semantic_shape_count`、sort=`proposed_root,parent`:

```text
e47-r3<TAB>e47-r1<TAB>2<TAB>1
e47-r4<TAB>e47-r1<TAB>1<TAB>1
```

`observation-classification`、columns=`publication,head,classification,detail`、sort=`publication,head`:

```text
e47-p-aware<TAB>e47-r2<TAB>observed-not-parent<TAB>deliberate-nonmerge-candidate
e47-p-unaware<TAB>e47-r2<TAB>not-observed<TAB>stale-or-offline-candidate
e47-p-unverifiable<TAB>e47-r-missing<TAB>unverifiable-observed-head<TAB>snapshot-relative-warning
```

`projection-variants`、columns=`proposed_root,projection,distinguishable_case_count`、sort=`proposed_root,projection`:

```text
e47-r3<TAB>observation-preserving<TAB>2
e47-r3<TAB>parents-only<TAB>1
```

### Negative Identity

```text
e47-negative-parents-equal-observation:
    Root parentsをPublisher observationと同一視し、aware／unawareを一classificationへcollapseする
```

E47 GREENは`observed_head_ids`必須採用を意味しない。実装後のDecisionは必須field、optional audit extension、別receipt object、contract外の四候補を維持する。

## Expected File Inventory

```text
E41:
  expected-root-completion.tsv
  expected-receipt-resolution.tsv
  expected-view-at-root.tsv
  expected-published-view.tsv
  expected-diagnostics.tsv

E42:
  expected-stored-roots.tsv
  expected-accepted-publications.tsv
  expected-headset.tsv
  expected-view-at-root.tsv
  expected-published-view.tsv
  expected-published-secret-leaks.tsv

E43:
  expected-delivery-ledger.tsv
  expected-stored-publications.tsv
  expected-stored-attestations.tsv
  expected-trust-diagnostics.tsv
  expected-accepted-publications.tsv
  expected-order-equivalence.tsv

E44:
  expected-headset-by-observation.tsv
  expected-exchange-manifest.tsv
  expected-accepted-publications.tsv
  expected-view-at-root.tsv
  expected-published-diagnostics.tsv
  expected-diagnostic-heads.tsv

E45:
  expected-headset-by-observation.tsv
  expected-ancestry-status.tsv
  expected-retained-roots.tsv
  expected-historical-view-at-root.tsv

E46:
  expected-transition-ledger.tsv
  expected-published-observations.tsv
  expected-final-comparison.tsv
  expected-evaluation-input-revisions.tsv

E47:
  expected-observation-preserving.tsv
  expected-parents-only-projection.tsv
  expected-observation-classification.tsv
  expected-projection-variants.tsv
```

## Review Gates

- 35 expected filesと上記inventory／countが一致する。
- zero-byte expectedはE42 secret leaksの一件だけである。
- 全non-empty expectedをfixture constraintsから手で再導出できる。
- 十negative identitiesは別々の情報損失またはboundary violationを検出する。
- E41 read-your-writesとE42 non-leakageを同じselectorへcollapseしない。
- E43 Attestation-firstをdelivery ordinalで捨てない。
- E44の二Peer databaseが物理的に別fileである。
- E45 HeadSet reductionをAuthority Domainごとのaccepted proposalsへ限定する。
- E46 intermediate timing差をfinal semantic mismatchと数えない。
- E47 observation capacityをmandatory field採用の証明と呼ばない。
- queryはsemantic `rowid`、implicit insertion order、wall-clock currentを使わない。
- CS-MD MUST 0、`git diff --check` clean、public repository unchanged。

## Regression Gates

```text
main semantic runner:            178 evaluations
state contract runner:           4 checks
distributed repository runner:   6 targeted + 8 negative identities
repository kernel runner:        6 targeted + 11 negative identities
kernel prototype runner:         13 checks
pair/tuple runner:               all PT1–PT5 checks
epoch rotation runner:           4 positive + 21 negative identities
```

## References

- [E41–E47 Plan](PLAN-E41-E47.md)
- [Plan Self Review](reviews/e41-e47-plan-self-review.md)
- [Distributed Identity Authority、Publication、View](../docs/distributed-identity-authority-publication-and-view.ja.md)
- [E16–E18 Results](RESULTS-E16-E18.md)
- [E19–E24 Results](RESULTS-E19-E24.md)

## Correction 1 — 2026-07-17T13:22:00+09:00 — Self-red-team findings

[Acceptance Self Review](reviews/e41-e47-acceptance-self-review.md)のAR1–AR5を全て採用する。本Correctionはfixture実装前に初版inline expectedをsupersedeする。35 expected filesは本Correctionを反映済みであり、旧inline blocksはpre-review oracleとして残す。

### C1.1 Missing associationをscalar member IDへencodeしない

E41 `diagnostics`を次へ訂正する。

```text
columns=observation,root,code,member_kind,id,value,detail
sort=observation,root,code,member_kind,id,value

obs-after-write<TAB>e41-rbroken<TAB>incomplete-root<TAB>association<TAB>x<TAB>new<TAB>missing-member
```

初版`member_id=x/new`はbare associationをad hoc scalarへencodeし、E25–E30で既に拒否した境界を破るため使用しない。

### C1.2 HeadSet／PublishedViewへTrust revisionを残す

次のrelationsへ`trust_revision`を追加し、全rowを`trust-v1`とする。

```text
E41 published-view:
  observation,authority_domain,trust_revision,source_root,
  identity_definition,profile_revision,context_selector,acceptance_state,id,value

E42 accepted-publications:
  publication,authority_domain,root,trust_revision
E42 headset:
  observation,authority_domain,trust_revision,root
E42 published-view:
  observation,authority_domain,trust_revision,source_root,
  identity_definition,profile_revision,context_selector,id,value

E43 trust-diagnostics:
  trace,publication,trust_revision,code,detail

E44 headset-by-observation:
  peer,observation,authority_domain,trust_revision,root
E44 accepted-publications:
  peer,observation,publication,authority_domain,root,trust_revision
E44 published-diagnostics:
  peer,observation,authority_domain,trust_revision,identity_definition,
  profile_revision,context_selector,code,head_count

E45 headset-by-observation:
  observation,authority_domain,trust_revision,root
E45 ancestry-status:
  observation,authority_domain,trust_revision,root,status
```

Root指定View自体の意味はTrust acceptanceに依存しないが、`publication_state`はその観測時点の分類としてenvelopeへ残せる。

### C1.3 全ViewAt envelopeへIdentity Definition、Profile、Contextを残す

初版で省略したrelationsを次へ訂正する。

```text
E42 view-at-root:
  observation,root,identity_definition,profile_revision,context_selector,
  publication_state,id,value

E44 view-at-root:
  peer,observation,root,identity_definition,profile_revision,context_selector,
  publication_state,id,value

E45 historical-view-at-root:
  observation,root,identity_definition,profile_revision,context_selector,
  publication_state,id,value
```

全rowは`identity-default`、`profile-value-v1`、`context-default`を使う。E44 publication stateは`accepted`、E45 historical Rootsは`accepted-ancestor`である。

### C1.4 E46 negativeをnon-vacuousにする

Local／Peer両traceへcomplete `e46-rx`とuntrusted Publicationを同じlogical inputとして追加する。正しい両Executorは保存するが受理しない。transition ledgerへ次を加え、後続stepを一つずつ繰り下げる。

```text
local<TAB>3<TAB>store-untrusted-root-publication<TAB>e46-rx<TAB>unaccepted
peer<TAB>4<TAB>store-untrusted-root-publication<TAB>e46-rx<TAB>unaccepted
```

これにより`e46-negative-fused-store-and-accept`はLocal pathだけ`e46-rx`をHeadSetへ混入させ、expected final comparisonに対して実際に失敗できる。

### C1.5 E47 unverifiable caseも実parentを観測する

`e47-r4`のparentは`e47-r1`であるため、`e47-p-unverifiable`のobservation-preserving relationへ次を追加する。

```text
e47-p-unverifiable<TAB>e47-r4<TAB>e47-r1
```
`e47-r-missing`だけをobserved Headにすると、Publisherが自身のRoot parentすら観測していない別問題が混ざる。追加後も`e47-r-missing`はlocal snapshotから確認不能であり、`unverifiable-observed-head`の判定力は失われない。

### C1.6 Corrected sort keys

追加column後のsort keysは次とする。その他relationは初版どおりである。

```text
E41 diagnostics: observation,root,code,member_kind,id,value
E41 published-view: observation,authority_domain,id,value
E42 accepted-publications: publication
E42 headset: observation,authority_domain,root
E42 view-at-root: root,id,value
E42 published-view: observation,authority_domain,id,value
E43 trust-diagnostics: trace,publication,code
E44 headset-by-observation: peer,observation,root
E44 accepted-publications: peer,observation,publication
E44 view-at-root: peer,root,id,value
E44 published-diagnostics: peer,observation
E45 headset-by-observation: observation,authority_domain,root
E45 ancestry-status: observation,authority_domain,root
E45 historical-view-at-root: root,id,value
```

## Correction 2 — 2026-07-17T13:26:00+09:00 — E47 C-locale row order

機械的`LC_ALL=C sort -c` auditにより、E47 `observation-preserving`の同一Publication内で`e47-r-missing`が`e47-r1`より先であることを確認した。ASCII `-`は`1`より先である。意味、row set、schema、countは変更せず、expected fileの二rowsだけを次の順へ訂正する。

```text
e47-p-unverifiable<TAB>e47-r4<TAB>e47-r-missing
e47-p-unverifiable<TAB>e47-r4<TAB>e47-r1
```
