---
Type: WORKLOG
Updated: 2026-07-17T13:34:00+09:00
Status: active
Tags: licium, model, e41, root, receipt, view, tdd
Description: E41 Root receipt、ViewAt、PublishedView、incomplete RootのTDD実装記録。
---

# E41 Root Receipt and ViewAt Worklog

## RED

`test-e41-root-receipt-view.sh`はrunner不在を固有markerでstatus 1にした。expected、SQLite、SQL syntaxのfailureではない。

## GREEN

full state rowsを直接expectedとして保存せず、`root_required`と`root_present`の差からcompletion／diagnosticを導出した。receiptは`e41-r1`へ解決され、Publicationがなくてもcomplete Rootを明示指定して`new`を返す。同じobservationのPublishedViewはAttestationと`trust-v1`で受理された`e41-r0`から`old`を返す。

このfixtureは即時latencyを測らない。receipt後の同じlogical observationでRoot指定readが可能というsequenceだけを検証する。

## Negative Controls

- stale-only mutantはRoot指定selectorをPublishedView selectorへ潰す。
- partial-root mutantはcompletion checkを省き、present memberだけをIdentityとして返す。

両方ともSQL errorではなくexpected mismatchとして検出された。

## REFACTOR

後続E42–E47でも同じinner status 1／固有marker contractを使うため、negative assertionをshared POSIX helperへ抽出した。E41の意味論とexpectedは変更していない。
