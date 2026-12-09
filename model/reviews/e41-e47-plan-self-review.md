---
Type: REVIEW
Updated: 2026-07-17T12:59:14+09:00
Status: confirmed
Tags: licium, model, e41, e42, e43, e44, e45, e46, e47, review
Description: E41–E47計画の内部整合、反証可能性、既存実験との差分、KISS境界に対するself reviewと補正記録。
---

# E41–E47 Plan Self Review

## Scope

[E41–E47 Plan](../PLAN-E41-E47.md)を、次の観点でread-only評価した後、findingへの補正だけをPLANへ追記した。

- 現在の設計合意を循環的にfixtureへ埋め込んでいないか。
- E16–E29の観測を新しい証明として再包装していないか。
- `ViewAt`とPublishedViewが情報漏洩を起こさず共存するか。
- HeadSetが保存pointerまたはglobal currentへ戻っていないか。
- BackendとExecutorの直交性がtrue-by-constructionだけになっていないか。
- 未決のmulti-Head View ruleまたはPublisher observationを先に採用していないか。

外部reviewer、Claude、Opusは使用していない。fixture、expected output、runnerは未実装である。

## Findings and Corrections

### SR1 — high — Trust evaluation snapshotが暗黙だった

初版PLANはHeadSetをRepository stateとTrust Frameworkから導くとしたが、common fixtureは`TrustRule`だけを列挙し、どのrevisionを各観測が使用したかを要求していなかった。Trust rulesが変われば同じstored Publicationsから異なるHeadSetが得られるため、source snapshotだけを固定しても再現可能性は成立しない。

Correction:

- common fixtureへ`EvaluationObservation`を追加した。
- 各観測がPeer database snapshot、TrustRule revision、Profile revisionを明示するよう要求した。
- expected output familyへ`evaluation-input-revisions`を追加した。

この補正はTrust Frameworkのversioning方式を決定しない。fixture tokenで評価入力をpinするだけである。

### SR2 — high — multi-Head PublishedViewが未定義だった

E44は同期後HeadSetを`{r1,r2}`と予測し、E46はPublishedViewのExecutor間同値を要求していた。しかし一般のmulti-Head Identity View ruleは明示的な未決事項であり、union、per-Root Views、typed conflictのどれを比較するかが定まっていなかった。このままではexpected TSVを正当に固定できない。

Correction:

- E44 fixtureだけに用いる`require-single-head` Profileを明示した。
- multi-Headではarbitrary merge／winner selectionをせず、`concurrent-heads(r1,r2)` diagnosticを返すと予測した。
- E46のPublishedView比較を、この固定Profile diagnosticに限定した。

これはLicium一般のmulti-Head View policy採用ではない。Profileが未解消状態をtyped diagnosticとして保持できる最小caseである。

### SR3 — medium — `HeadSet update`が保存状態を示唆した

日英設計文書のLocal Executor例が`HeadSet update`と書いており、HeadSetをevidenceから導くViewとする本文に反してmutable pointerを連想させた。

Correction:

- 日英文書とも`HeadSet derivation`へ訂正した。

旧文言は未commitの自己レビュー中に訂正したため、Git history上の別decisionではない。本reviewに理由を保存する。

## Accepted Without Correction

### E41とE42の分離

unaccepted Rootを`ViewAt`できることと、PublishedViewへ漏らさないことは矛盾しない。前者は明示Root selector、後者はaccepted HeadSet selectorであり、result envelopeがsource Rootsとacceptance observationを区別する。E42はsecret bytesが一行でも出ればfailするため、構成的demonstrationではなく実際のnon-leakage testになる。

### E43のopaque Attestation

SQLによるbinding一致は実署名検証ではないが、このbatchが問うのはcryptographic securityではなく、保存とtrust acceptanceを別relationにできるかである。real cryptographyを非目標へ置いているため妥当である。

### E44とE45のE23との差分

E23は同一opaque merge Rootを全replicaが受信した後のancestor reductionを示した。E44／E45はAuthority Domain、separate Publication／Attestation、Trust evaluationを通過したRootsだけからHeadSetを導く。E23を分散合意の証明として再利用せず、差分がPLANに明記されている。

### E46の有限性

Local／Peer final comparisonは同じlogical traceから構成されるため、一般的Executor equivalence proofではない。PLANはfinite conformance testとし、untrusted PublicationをLocal pathだけが暗黙受理するnegative controlを置く。判定力は「同じになる」こと自体より、同期合成がtrust boundaryを消さないことにある。

### E47の非循環性

observation列を落とせば情報が失われることはschemaから必ず導かれる。PLANはこれをdemonstrationと分類し、`observed_head_ids`の必須採用を自動結論にしていない。audit価値、privacy cost、Root parentsとの不整合policyをDecision Gateへ残している。

## Remaining Risks for Acceptance Review

- exact expected relationsとsort keysはまだ存在しない。
- `EvaluationObservation`がRootまたはPublicationを自己参照するphysical shapeは未決である。
- Attestation-first deliveryのpending stateをどのrelationで表すかはAcceptanceで固定する必要がある。
- Authority Domainを跨ぐRoot parentをinvalidとするか、保存は許してdiagnosticにするかはE45 fixture前に決める必要がある。
- `concurrent-heads` diagnosticのorderingとresult envelope fieldsを逐語expectedで固定する必要がある。
- E47のimpossible observation diagnosticは、Publisherの主張を事実確認した結果なのか、単なるsnapshot-relative warningなのかを区別する必要がある。

これらはPLANを実装不能にするblocking defectではない。Acceptance作成時に判断を記録し、fixtureより先にreviewする。

## Validation Evidence

2026-07-17T13:05+09:00に次を実行した。

```text
CS-MD frontmatter lint:       4 files, 0 MUST
CS-MD reference lint:         4 files, 0 MUST
git diff --check:             clean
main semantic runner:         178 evaluations passed
state contract runner:        4 checks passed
distributed repository:       6 targeted tests + 8 negative identities passed
repository kernel:            6 targeted tests + 11 negative identities passed
kernel prototype:             13 checks passed
pair/tuple runner:            status 0, all PT1–PT5 checks passed
epoch rotation runner:        4 positive + 21 negative identities passed
```

reference lintはrelative internal linkに対する`repo:blob-hash`推奨をSHOULDとして出した。新規未commit文書同士の参照を含み、既存Licium文書もrelative linkを使用しているため、本Goalでは変換しない。broken referenceのMUST diagnosticは0件だった。

新しいE41–E47 fixtureは作っていない。上記runnerは既存evidenceが文書追加で壊れていないことのregression確認であり、新PLANのGREEN evidenceではない。

## Verdict

SR1–SR3を反映後、PLANは次のexecution Goalへ渡せる。計画は分散IdP、real trust、multi-Head一般mergeを実装または証明したとは主張せず、Root指定read-your-writesとaccepted PublishedViewの分離をSQLiteで安価に壊せる形にしている。

SELF_REVIEW_ACCEPTED_E41_E47_PLAN
