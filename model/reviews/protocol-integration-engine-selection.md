---
Type: REVIEW
Updated: 2026-07-30T16:04:00+09:00
Status: confirmed
Tags: licium, oidc, engine, selection, protocol-integration
Description: Protocol Integration Proofだけに用いるreference OIDC engineの暫定選定と再判定条件。
---

# Protocol Integration Proof Engine Selection

## Boundary

これはLicium Core dependency、supported-engine list、OIDC conformance、
production recommendation、実装または公開のauthorizationではない。accepted Planと
Acceptanceが定義する有限で破棄可能なProtocol Integration Proofについてだけ、
reference engine候補を暫定選定する。

選定engineを削除してもLicium Repository、二backend provider、pinned evaluation、
evidenceを失ってはならない。

## Inputs

- [Protocol Integration Proof Plan](../PLAN-PROTOCOL-INTEGRATION-PROOF.md)
- [Protocol Integration Proof Acceptance](../ACCEPTANCE-PROTOCOL-INTEGRATION-PROOF.md)
- [Engine Candidate Inventory](protocol-integration-engine-candidate-inventory.md)

runtime matrixは`oidc-provider` 9.11.1／commit
`c0d92478248999ab9e44fbb8ed9ed2db32aca084`とOry Hydra
v26.2.0／commit `0b84568fffccf151dc5e6c7955fdfb738555bf4b`を比較した。

## Finite Criteria

最初の六項目をhard gateとし、残りをadequateなfixtureのcost比較にだけ使う。

| ID | Criterion | Kind |
| --- | --- | --- |
| ES01 | existing Authorization Code + S256 PKCE、Discovery、JWKS | hard |
| ES02 | canonical engine user／password複製なしのexternal authentication | hard |
| ES03 | external stable subject／selected claims injection | hard |
| ES04 | protocol state、token issuance、signingはengine ownership | hard |
| ES05 | exact pin、local execution、rights boundary | hard |
| ES06 | adapterはprotocol-neutral P1 contractだけへ依存 | hard、実装後再判定 |
| ES07 | disposable code、process、persistent-state surfaceが小さい | preference |
| ES08 | current reference environmentでdependency closureとrerunが容易 | preference |
| ES09 | engine除去がLicium data migrationを要求しない | preference |
| ES10 | negative loginとmandatory PKCEを明示的に検査できる | preference |

## Observation

両候補はfinite spikeでES01–ES05を満たした。どちらもAuthorization Code + S256
PKCEを完了し、JWKSでID Tokenのissuer、audience、nonce、signatureを検証した。
どちらもengine user rowなしでexternal subject／claimsを渡した。negative pathは
同一ではない。Hydraではexternal login rejection、`oidc-provider`ではmandatory
PKCEによるno-PKCE rejectionを実測した。`oidc-provider` adapterのinvalid credential
rejectionは後続P1接続で検査する。

ES06はまだ満たしたと判定しない。後続P1 adapter実装と
`ADAPTER_BACKEND_SCHEMA_COUPLING` controlが必要である。

`oidc-provider`は一つのpinned Node 22 processへengine、development interaction、
loopback fixtureを閉じられる。`interactionDetails`、`interactionFinished`、
`findAccount`が必要hookを持ち、spikeではPKCE必須policyも実行した。ただし本番用でない
upstream memory state／keys／interactionを使っており、project adapterの実量は
未測定である。

Hydraのpublic／admin HTTP splitはprocess境界として強い。一方、この有限fixtureにも
別binary、migration、protocol DB、system-secret lifecycle、public／admin services、
Login／Consent Appを要求する。bundled demo helper incompatibilityがあり、PKCEは
exact defaultでmandatoryではない。これはHydra一般の欠陥ではなく、今回のfixture
costである。

## Provisional Adjudication

Protocol Integration Proofのreference fixtureには`oidc-provider` 9.11.1を暫定選定する。
理由は知名度ではなく、両候補が同じactual-flow hard gatesを満たしたうえで、
process／persistent-state surfaceが小さいためである。

次を満たすまで`SELECTED`または実装済みと表示しない。

1. exact package／lockfileとdeclared-license receiptをcommitする;
2. project-owned minimal interaction adapterのbytesと責務をreviewする;
3. adapterは`auth-backend-v1`だけを使い、SQLite path／table、`sqlite3`、
   canonical credential store、token signing logicを持たない;
4. committed runnerがAuthorization Code + S256 PKCEとno-PKCE rejectionを再現する;
5. Node fixture除去後も二providerとRepository evidenceがbyte-identicalである。

ES06またはdependency closureが失敗した場合、このadjudicationはdraftへ戻る。
Hydraを自動選定しない。Hydraはprocess-separated profileの有力候補として残し、
unsupportedとは宣言しない。

## Correction — Final Selection for the Finite Proof

Provisional Adjudication後、exact adapter、two-provider parity、reachable PI-N01、
engine-removal invariant、責務reviewを実装・実行した。このCorrectionは上の
「次を満たすまで`SELECTED`と表示しない」を、次の有限scopeに限ってsupersedeする。

```text
reference engine:
oidc-provider 9.11.1

decision:
SELECTED FOR PROTOCOL INTEGRATION PROOF ONLY

not selected as:
Licium Core dependency
supported-engine standard
production recommendation
OIDC-conformant certification
security-certified component
```

### Hard-gate closure

| Gate | Current evidence | Disposition |
| --- | --- | --- |
| ES01 | exact selection spikeとintegration runnerがAuthorization Code + S256 PKCE、Discovery、JWKSを実行 | PASS |
| ES02 | custom interactionはP1 backendを呼び、server sourceにcanonical engine user／password rowなし | PASS |
| ES03 | stable subjectとselected value／relationをID Token／UserInfoへ注入 | PASS |
| ES04 | engineがsession、authorization state、Grant、token、signingを所有 | PASS |
| ES05 | package `9.11.1`、lock SHA-256 `f0073e4364c60b2385630cda8659193500d41e8f630946aec055f26caf2a4a28`、MIT／declared-license inventory、exact local command | PASS |
| ES06 | protocol-neutral backend commandだけへ依存するadapter、positive boundary、dynamic reachable PI-N01 rejection | PASS |

### Five finalization conditions

1. exact package／lockとdeclared-license receiptはcommit済み;
2. exact adapter責務reviewはcommit
   `6c3f23041b177a9a948cc4da665fbf0277d689e1`で`confirmed`;
3. positive adapter boundary SHA-256は
   `38b6bfcae1be9c817a022f4c98512154b7eaff55e0cec8c25131de21ad34dfa9`、
   reachable PI-N01 self-testは
   `f67444bb7dca4852e9537b24db88d7e794275b7bded37f7f1d7735e7a0380f32`;
4. committed runnerはOIDC semantic SHA-256
   `d98177d3923ec5a6b04aadd36baa587927028f77262554e7ef7d33d5abd17128`
   でvalid Authorization Code + S256 PKCEとinvalid-proof／no-PKCE rejectionを再現;
5. engine／adapter removal verifier SHA-256
   `94d26b5b25bd989a230ad1cbc5097add4437090fabca5f21d42ce55487259eb6`
   は、removal後もprovider／vector manifest不変、PN01–PN12、BR01–BR03 GREENを確認。

two-provider OIDC parityは
`d205b09cfd0c044961df6b990e89ed7c0ba27eb64c25c8b1506aa65e78f982ec`、
inspectable provenance／protocol isolationは
`b39ca2a004785b1d3cffa92b380e8c5b8a2a9db1e6d1fc7d4f0d8b807b5f6cd4`
だった。

selectionはremaining OI observations、PI-N02–PI-N19、public promotion、
production readinessを完了しない。exact engineまたはadapter boundaryが変わる場合は
このdecisionを自動継承せず、同じmatrixを再実行する。

## Non-conclusions

- LiciumがすべてのOIDC engineをsupportする。
- `oidc-provider`がLicium Core dependencyになる。
- finite spikeがOIDC conformanceまたはproduction securityを証明する。
- HydraがLiciumに不適切である。
- 将来Rust providerが同じprocessまたはlanguageを使う。

## References

- [Engine Candidate Inventory](protocol-integration-engine-candidate-inventory.md)
- [Protocol Integration Adapter Review](protocol-integration-adapter-review.md)
- [Protocol Integration Proof Plan](../PLAN-PROTOCOL-INTEGRATION-PROOF.md)
- [Protocol Integration Proof Acceptance](../ACCEPTANCE-PROTOCOL-INTEGRATION-PROOF.md)

## Correction 2 — Current-source Selection Revalidation

上のFinal Selectionは旧adapter boundaryのhistorical decisionとして保持する。その後の
boundary変更を自動継承せず、exact revision
`b7a7cd765aa08a0dbf6faa6189b0a875d7ff652f`へ同じfinite matrixを再適用した。

fresh [Current-source Review](protocol-integration-current-source-review.md)は
High 0／Medium 0／Low 0で次を再承認した。

```text
reference engine:
oidc-provider 9.11.1

decision:
SELECTED FOR PROTOCOL INTEGRATION PROOF ONLY
```

current package lock SHA-256は
`f0073e4364c60b2385630cda8659193500d41e8f630946aec055f26caf2a4a28`
で不変である。adapter／integration boundaryはcurrent exact hashesへrebindされ、
BR04 active source closure、same-sector pairwise reruns、OI12 reassignment control、
63-suite post-correction aggregateを追加確認した。

このCorrectionはCore dependency、supported-engine standard、production recommendation、
OIDC／security certification、general session／subject semantics、Rust implementation、
public promotionを選定しない。
