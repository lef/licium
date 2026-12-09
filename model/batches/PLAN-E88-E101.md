---
Type: PLAN
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, experiment, scheduler, sync, oidc, federation
Description: 敵対的schedulerでSync contractを検証し、通常のOIDC brokerとLicium評価closureを比較する計画。
---

# E88–E101 Hostile Scheduler and OIDC Federation Plan

## Goal and Order

E74–E87の有限で公平なring配送を、再生可能な敵対的schedulerへ拡張する。同時に
OP-A → broker OP-B → RP-Cの通常OIDC flowを独立に作り、scheduler gate完了後に
Liciumのpinned evaluation closureを使う方式と比較する。

実装順は次で固定する。

1. Plan、Acceptance、expected evidenceを先に固定する。
2. E88–E94とE95–E97を独立streamとして実装する。
3. E94がGREENになってからE98–E101を実装する。
4. aggregate、negative controls、結果文書、exit auditを追加する。

## E88–E94 — Hostile Scheduler

- E88はTSV traceの`INIT`、`WRITE`、`LINK`、`PLAN`、`DELIVER`、`CRASH`、`RESTART`、
  `DRAIN`を同一入力から再生する。
- E89はline、star、tree、asymmetric directed graph、partial meshを使う。
- E90は独立writeを伴うpartition、asymmetric cut、offline peer、rejoinを扱う。
- E91はstale inventory cut、複数session、prefix、逆順、重複を交錯させる。
- E92はcut後、plan後、valid prefix後、receipt直前、receipt直後のcrashを注入する。
- E93はoffline Publicationが作るmulti-Headを保存し、Definition-relative resultまたは
  typed Conflictを返す。明示的mergeだけがancestryでHeadSetを縮約する。
- E94は上の次元をbounded matrixとして列挙し、失敗traceをそのまま再生可能にする。

収束は、write停止後にactive graphがstrongly connectedとなり、各active edgeへ反復配送
機会を与えるfair drainにだけ要求する。分断中またはunfairなtraceをfailureとしない。
Object inventoryとViewは別々に比較する。

## E95–E101 — OIDC Federation Comparison

- E95は二つの`oidc-provider` OPと`openid-client` broker RP、外部のversioned Trust
  Framework fixtureを固定する。
- E96はAuthorization Code + PKCEでRP-C → OP-B → OP-A → OP-B → RP-Cを完走する。
- E97はupstream tokenをコピーせずprotocol-neutral Authentication Evidenceへ変換する。
- E98はOP-Bへ公開かつ評価可能なpinned closureだけを同期し、secretを同期しない。
- E99はOP-B自身のissuer namespaceでsubject／claimsを発行し、assuranceを自動昇格しない。
- E100はRoot、Definition、Trust revision、staleness、partitionを明示入力にする。
- E101は通常brokerとLicium closure方式を再現性、監査性、同期依存、failure境界で比較する。

## Boundary

filesystem、SQLite、POSIX sh、sed、awk、Node.jsと上記二OIDC librariesだけを使う。
Sync wire protocol、malicious peer、DoS、quota、signature、Trust Framework構築、OpenID
Federation conformance、production readinessは対象外である。Authentication Evidenceは
実験localな候補であり、この実験だけでLicium Core typeへ昇格しない。

## References

- [Acceptance](ACCEPTANCE-E88-E101.md)
- [E81–E87 Results](RESULTS-E81-E87.md)
- [Distributed Authority and View](../docs/distributed-identity-authority-publication-and-view.ja.md)
