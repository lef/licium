---
Type: RESULT
Updated: 2026-08-09T00:00+09:00
Status: confirmed
Tags: licium, experiment, scheduler, sync, oidc, federation, evidence
Description: E88–E101の敵対的schedule、crash、multi-Head、二OP broker、pinned closure比較の詳細結果。
---

# E88–E101 Detailed Results

## Executed Result

E88–E94は六peerの五topology、partition／rejoin、stale cuts、交錯session、prefix、
reverse、duplicate、五crash boundaries、offline concurrent Publications、explicit mergeを
実行した。E94は五topology × 二orders × 二prefix modes × 二duplicate modes × 二partition
classificationsの80 casesを分類した。fair drain後のObject inventoriesは一致し、分断中の
livenessは`not-required`として安全性と分離した。

E95–E97は`oidc-provider` 9.11.1二instanceと`openid-client` 6.8.4を使い、
RP-C → OP-B → OP-A → OP-B → RP-Cのactual Authorization Code + S256 PKCEを
完了した。OP-BとRP-Cの両方で`openid-client`がissuer、audience、signature、state、nonce、
PKCEを含むtoken pathを処理した。PKCEなしのOP-B requestはactual protocol flowで拒否された。

package lock SHA-256は
`221a007298a00c3e39a0c3ccca22a75de97217e8acf2f1a4bee2aefda0f983ff`、
federation fixture SHA-256は
`5bb73cbf730dda05a20e4087ef4f00593e08b4e658a5e2c4a8832f01f5989d2c`である。

## Scheduler Findings

Object Syncはring固有ではなかった。strongly connectedなactive graphと反復配送機会が
戻れば、line、star、tree、非対称directed graph、partial meshで同じimmutable Object
unionへ収束した。stale cutはcut後のwriteを混入せず、次sessionで補った。重複、逆順、
中断prefixはObject数を増幅せず、複数sessionの到着順も最終unionを変えなかった。

crash後に見えたRepository rowsはすべてcomplete Objectsだった。valid prefixは残り、
receipt前後のexecutor crashはretry結果を変えなかった。これはprocess／host durabilityの
証明ではなく、現在のatomic backend writeとexecutor artifact境界の観測である。

partition中のconcurrent Publicationsは両方保存され、暗黙winnerを作らなかった。
Definition-relative evaluationは二Valuesをtyped Conflictとして扱った。両Rootsをparentsに
持つ明示的merge RootとPublicationを追加した場合だけ、derived HeadSetが一つになった。

## Federation and Closure Findings

OP-Bはupstream ID Tokenをdownstream TokenまたはIdentity rowへコピーせず、検証結果を
issuer、upstream subject、assurance、Root、Definition、Profile、Trust revision、provenanceを
持つ実験local Authentication Evidenceへ変換した。OP-Bは自身のissuer namespaceで
`sub-b-alice-v1`を発行した。

別のE98 pathでは、upstream Repositoryにprivate secretを残したまま、Rootがpinする公開
Definition、Profile、ValueだけをclosureとしてOP-B側peerへSyncし、同じpinned inputを
再生できた。secret bytesはreceiver projectionへ現れなかった。E99–E101はsubject collision、
assurance escalation、Trust／Root／Definition mismatch等を決定的policy／evaluation境界で
typed rejectionへした。

actual broker processとE98のRepository evaluatorはまだ一つのruntime pathへ結線していない。
したがって今回支持するのは両者の境界とcomposabilityであり、pinned closureを使うend-to-end
federated IdPの完成ではない。九negative vectorsのうちactual protocol negative flowは
no-PKCE、nonce mismatch、state mismatchである。signature／audience等の個別tamper
matrixは後続課題である。

## Supported Conclusions

- Repository multi-master Syncはring固有でなく、有限のhostile scheduleでもset-unionとして
  強く支持された。
- livenessの前提をfair connectivityとして外出しし、安全性を常時要求できる。
- multi-Headは同期failureではなく保存可能なRepository stateであり、明示的evaluationと
  mergeに渡せる。
- 一般OIDC brokerはLicium Coreへprotocolを入れずに構築できる。
- protocol evidenceとpinned Repository closureは別artifactとして監査・再生できる。

## Non-conclusions

unfair／infinite executionのliveness証明、consensus、leader election、wire protocol、real
network、host durability、Byzantine peer、DoS、quota、Trust Framework構築、OpenID
Federation conformance、全OIDC negative validation、production security／performance、
Authentication EvidenceのCore type昇格は主張しない。

## Evidence

- [Plan](PLAN-E88-E101.md)
- [Acceptance](ACCEPTANCE-E88-E101.md)
- [TDD ledger](TDD-E88-E101.md)
- [Executable aggregate](hostile-scheduler-federation/verify-all.sh)
