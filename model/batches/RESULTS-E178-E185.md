---
Type: RESULTS
Updated: 2026-08-13T00:00:00+09:00
Status: draft
Tags: licium, results, collision, distribution, federation, result-transport, e178, e185
Description: Functional Object方式とMultivalue substrate方式、分散collision、Result transportを比較したE178–E185結果。
---

# E178–E185 Collision Model／Result Transport Results

## 一言でいうと

同一ID／異なるbytesを「保存時に一方だけ拒否する」より、観測されたmultivalue Pairを失わず保持し、exact RootとDefinition-relativeなeligible Object Viewでtyped collisionを導く方が、分散収束、historical replay、arrival-order非依存を同時に満たした。

## 二種類のcollision

次は別問題だった。

```text
Representation identity collision
    同じopaque Object IDに異なるexact representations

Semantic constraint conflict
    別Objectsが同じsemantic roleへ相容れないValuesを主張
```

後者は従来どおり両Objectsを保存し、Definition-relative Conflictとして評価できる。前者について二方式を比較した。

## 二方式の比較

| Criterion | Functional Object | Multivalue substrate |
| --- | --- | --- |
| information preserved | no | yes |
| arrival-order independent | no | yes |
| remote historical Root replay | incomplete | replayable |
| untrusted non-interference | yes | yes |
| POSIX／SQLite parity | yes | yes |
| mandatory per-entry ID absent | yes | yes |
| Result | 3／6, not-adopted | 6／6, design-candidate |

Functional方式はcollision transactionをatomic rejectionし、unrelated incoming Objectのpartial applyも0にできた。しかしremote branchの異bytesを保持しなければ、そのbranch Rootをlocalでcomplete replayできない。保持すればraw candidate inventoryは実質的にmultivalueになる。

Multivalue方式は基礎Pairへ両representationsを残し、selected knowledge cutで同一Object IDへ二representationsが存在するとeligible Object Viewを`OBJECT_IDENTITY_COLLISION`にした。storageがwinnerを作らず、Objectの機能的一意性を検証済みViewとして扱う。

## 分散とresolution

三つの実flat-file inventoriesと三つの実SQLite storesをring、star、asymmetric topologyでedgeごとに同期し、raw delivery inventoryが収束した。720 delivery permutationsの全case identityも独立executorで比較し、Functional方式はterminal eligible representationが`bytes-a` 480件／`bytes-b` 240件、Multivalue方式は720件すべて同じtyped collisionだった。

accepted branch Publicationsは`HeadSet={root-a,root-b}`を導いた。untrusted foreign Rootは保存可能でもPublishedViewへ入らなかった。resolution Rootを保存しただけではHeadSetは変わらず、そのPublicationがacceptedになった後だけ`{root-resolution}`へancestor reductionした。元candidate、branch Roots、pre-resolution collisionはreplay可能なまま残った。

## Result transport theorem candidate

有限fixtureは次の候補性質を支持した。

```text
equal complete evaluation tuple + equal evaluator semantics
    => equal logical Result
```

tupleはknowledge cut、Definition、Profile、Context、Semantics、authority decision、Receipt closure、evaluator semanticsを含む。一軸ずつ変えると八つの別typed mismatchになった。同じAuthority DomainというだけではResultを再利用できない。

exact tupleとlocal binding／capabilityを検証済みのsame-domain Resultは、再計算と同じlogical Resultとして再利用できる。foreign-domain Resultはcopyせず、Evidenceとしてlocal Evaluationへ渡す。

actual OIDC Authorization Code＋PKCEとsigned M2Mの二producerもこの境界を通った。二Evidence occurrencesを保持して一logical Identity relationへ再評価し、foreign Result copyは0、Core outputのprotocol vocabularyも0だった。

## Observation recursion boundary

collisionは必ずtyped Outcomeとして返せるが、同じRepositoryへの永続記録成功をOutcomeの必要条件にはしない。persisted Result、accepted Effect、Decision Observation、executor receiptを分けた。Observation保存が失敗したcaseはResult 1、Effect 0、Observation 0、recursive Observation 0で停止した。

これは「失敗を隠す」境界ではない。Outcomeをcallerへ返し、Resultを保持可能にしつつ、自己記録失敗をさらに自己記録する無限後退をcontractにしない境界である。

## Test strength

- POSIX／SQLite normal reports: 全9 relations byte parity;
- delivery schedule: 720 exact rows;
- fixture sensitivity: 4 corruptions × 2 evaluators;
- actual decision-site mutations: 12／12 killed;
- ShellSpec: yash／dash／BusyBox sh 各5 examples／0 failures;
- actual protocol producers: 2、Evidence occurrences 2、copied Results 0。

guarded long、resume、CS-MD／Contextus、final reviewは執筆時点でpendingである。

## Current runtime closure

直前のpending文は初稿時の履歴であり、本節が現在のruntime authorityである。64 segmentsをresource guard下でfresh実行し、`executed=64 skipped=0`、SID `2245857`、`remaining=0`、nice 19、idle I/Oで完了した。同じbindingのresumeは`executed=0 skipped=64`で、完了segmentを再計算しなかった。開始時load ceilingだけは本batchに対するユーザーの既存許可に従いtest-localで10.00へ上げ、他のresource safeguardsと12時間timeoutは維持した。

current component manifestは47 filesをexact hashで閉じた。yash／dash／BusyBox shは各5 examples／0 failuresだった。これらは有限fixtureと実行環境における証拠であり、unbounded convergenceやproduction capacityを支持しない。

current 11-document CS-MD gateは0 MUST／161 SHOULD、Contextus binding checkは`cs-md-only`でGREENとなった。full Contextus conformanceは主張しない。exact committed artifact reviewはこの時点では別gateである。

## Causal correction after independent review

独立reviewは最初のGREENを`REVISE`した。修正版では、720 schedulesをfixture recordsから生成し、六実Repositoryがdeliveryだけでなく8 Rootsと13 Publicationsを同期し、各peerで同じHeadSetを再評価した。Resultはselected Source relationから生成し、actual OIDC／M2M Evidenceもsame transport decisionへ接続した。Observationは別artifact stores、historyはcandidate／Root／old Resultのactual stateになった。

current guarded runはbinding `29d887aa...30b4`、SID `3033793`、remaining 0で64 segmentsを実行した。resumeは64 ledgersを先に検査し、`executed=0 skipped=64 executor_invocations=0`となった。旧SID／bindingの記録は履歴であり、本節がcurrent authorityである。

## Final evidence update

二peerのactual evaluation parityと保存済みcached Result consumptionを追加し、Functional admitted／rejected stateとMultivalue candidate stateも同一delivery streamから明示的に構築した。portable normal reportsは10となった。current manifestは48 files、guarded bindingは`56b66dbe...eb93`、SIDは`3144840`、remaining 0、resumeはexecutor invocations 0である。直前節のbinding／SIDは中間履歴であり、本節がcurrent authorityである。

最終ShellCheck correction後のcurrent authorityはbinding `32322952...71e8`、SID `3440795`、remaining 0、resume executor invocations 0、manifest 48、三shell 5／0である。10.00 load ceilingでの開始拒否とその後のunguarded mechanism runは証拠から除外し、ユーザー許可に基づくtest-local 15.00 ceiling以外のguardを維持したfresh runだけを採用した。

exact `a4ea9f88f010`の独立最終reviewは新規High／Mediumなしで`ACCEPTED`となった。Acceptance 1–28は有限・non-production boundary内でGREENである。これはSemantic Versionのassignment／freezeやpublic promotionを認可しない。

completion auditではE180をさらに強化し、ring／star／asymmetricをforward／reverseの双方で実行した。各sessionは3 flat-file／3 SQLite、6 deliveries、8 Roots、13 Publicationsへ収束し、terminal storeからのresumeと全edge duplicate replay後もRepository digest不変だった。

completion correction後のcurrent runtimeはbinding `7e89bffd...5b15`、SID `708794`、remaining 0、resume executor invocations 0である。三shellはcurrent treeで各5 examples／0 failuresとなった。以前のbinding／SIDは追記型historyとして残すが、current evidenceではない。

## E170 scope correction

E170のset-union algebraは、well-formedなcompatible eligible Object statesに対する証拠である。raw observation substrateへ同じObject ID／異bytesが届くこと自体を禁止した証拠ではない。E178–E185は、raw multivalue inventoryからeligible Object Viewを導く一段を追加した。

## 非結論

`design-candidate`はstable Object modelの採用やVersion assignmentではない。canonical encoding、wire format、unbounded convergence、consensus、Byzantine／DoS、production、Rust、Spanner、formal proofを支持しない。Version assignment／freezeとpublic promotionは人間の別権限であり、本batchでは実行していない。
