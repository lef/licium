---
Type: WORKLOG
Updated: 2026-07-17T03:45:00+09:00
Status: active
Tags: licium, model, e32, sqlite, transaction, atomicity
Description: E32 Root constructionとCurrent publication failure atomicityのpredictionと実測をappend-onlyで保存する。
---

# E32 Transaction Atomicity Worklog

## Prediction

Root construction failureはincomplete Rootを残さない。publication failureはcomplete proposal Rootを保持してよいがCurrentを進めない。object preservationとCurrent CASを不必要に一transactionへ結合しない。

## Status

Tests not authored. Implementation absent.

## Root construction RED — 2026-07-17T04:30:00+09:00

`LICIUM_FAIL_AFTER_ROOT=1`を付けたcreate-rootがstatus 0となり、testはmarker `not ok e32-root-atomicity: failpoint was ignored`でstatus 1。予測どおりfailure boundary未実装。RED commit IDはcommit後に追記する。

## Root construction GREEN — 2026-07-17T04:35:00+09:00

RED commit=`26f2dd96`。Root insert後のinjected SQL errorでcommand non-zero、connection close後のRoot／RootObject countsは0／0。E31もgreen。GREEN commit IDはcommit後に追記する。

## Publication RED — 2026-07-17T04:45:00+09:00

Root-construction GREEN commit=`782e6482`。publish failpointは無視されstatus 0となるため、testがmarker `not ok e32-publication-atomicity: failpoint was ignored`でstatus 1。proposal保存とCurrent rollbackの境界は未実装。

## Publication GREEN — 2026-07-17T04:50:00+09:00

RED commit=`0afc9693`。UPDATE後のfailureでcommand non-zero、Currentはr0、complete proposal r1はresolve可能。Root保存とpublicationを別transactionsにした予測どおりの境界。GREEN commit IDは後続entryで記録する。

## Cycle close — 2026-07-17T04:55:00+09:00

Publication GREEN commit=`9797e8c0`。refactorなし。E31–E32三testsとE1–E30 178 evaluations green。SQLite transaction failure atomicityを支持するがpower-loss durabilityは未検証。

## References

- [Plan](../PLAN-E31-E35.md)
- [TDD Ledger](../TDD-E31-E35.md)

## Packed Root completeness test authored — 2026-07-17T09:00:00+09:00

E34のlayout差し替え後もE32 atomicityが成立するかをcross-boundary testにした。存在しないObjectを含むpacked Rootはnon-zeroで失敗し、Root／Pack／membershipを一件も残してはならない。現実装の`INSERT ... SELECT` 0-row成功を検出する予測である。

実行status=1、actual=`not ok e32-packed-root-atomicity: missing member was accepted`。production commandが0で返ったためtestが意図どおりREDにした。RED commit IDは後続entryへ記録する。

## Packed Root completeness GREEN — 2026-07-17T09:10:00+09:00

RED commit=`e403c813`。transaction内でrequested countとpack membership countをCHECKし、missing member時はRoot／Pack／membership／linkが全て0 rowsへrollbackする最小実装を追加した。targetedおよび全E31–E35結果はTDD ledgerへ記録する。

## Audited publication atomicity test sharpened — 2026-07-17T09:50:00+09:00

既存E32 testを`publish-attempt`へ移し、Currentだけでなくpublication event insertも同じfailure transactionで0件へrollbackすることを要求した。現時点ではaudited operationがfailpointを解釈しないためREDを予測する。

実行status=1、actual=`not ok e32-publication-atomicity: failpoint was ignored`。packed completeness GREEN commit=`6c994050`。audited publication RED commit IDは後続entryへ記録する。

## Audited publication atomicity GREEN — 2026-07-17T10:00:00+09:00

RED commit=`d758a486`。`publish-attempt`のCurrent UPDATE直後へfailureを注入し、Current／eventを同じtransactionでrollbackする。proposal Rootは保存transactionが別なので維持する。

## Final review characterization — 2026-07-17T13:25:00+09:00

Opus F-2を採用。normalized missing-member testはHEADで初回GREENとなり、FK-off mutantでstatus 1になった。存在しないdefectを演出せずcoverage correction commit=`97c37883`として保存した。
