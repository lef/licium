---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, acceptance, scheduler, sync, oidc, federation
Description: E88–E101をclaim別に判定する受入条件。
---

# E88–E101 Acceptance

## Hostile Scheduler

| ID | Required evidence |
| --- | --- |
| E88 | 同一TSV traceの二fresh runsがinventory、HeadSet、View、diagnosticsでbyte-identical |
| E89 | 五topologyがfair drain後にexact Object unionへ収束 |
| E90 | partition中の非収束を許容し、rejoin後だけunionへ収束 |
| E91 | stale／interleaved／prefix／reverse／duplicate sessionがObjectを欠落・増幅しない |
| E92 | 五crash pointでcomplete Objectだけが可視、valid prefix保持、retryでcomplete |
| E93 | concurrent Headsを保存し、arbitrary winnerを作らず、explicit mergeだけが縮約 |
| E94 | bounded matrix全caseが分類され、失敗時にexact traceを保持 |

`DRAIN`のliveness claimはstrongly connectedなactive graphと有限の反復配送機会を前提と
する。不公平なscheduleは`not-required`、安全性違反は常に`failure`と分類する。

## OIDC Federation

| ID | Required evidence |
| --- | --- |
| E95 | exact packages、二OP／一RP topology、Trust revision fixtureを固定 |
| E96 | full Authorization Code + S256 PKCEが完了し、no-PKCEを拒否 |
| E97 | upstream token非コピー、検証済みevidence、issuer／subject／assurance／pin／provenance |
| E98 | public evaluation closureだけでpinned Viewを再生し、forbidden secretを出力しない |
| E99 | downstream subject ownership、collision拒否、assurance非昇格 |
| E100 | stale／missing／mismatched revisionをambient latestへfallbackせずtyped failure |
| E101 | positive比較と九negative controlsが固定expected resultへ一致 |

OIDC protocol validationは`openid-client`へ委ねる。Licium codeはtoken signature、state、
nonce、issuer、audience検証を再実装しない。

## TDD and Exit Gate

expected evidenceとnegative identityをsourceより先にcommit可能な形で置く。各streamは
単独verify、intentional mismatch self-test、fresh-run determinismを持つ。最終aggregateは
E81–E87 regression、ShellSpec三shell、shellcheck、OIDC actual flowを含む。観測と
non-conclusionをRESULTSとexit auditへ追記し、過去記録を削除しない。
