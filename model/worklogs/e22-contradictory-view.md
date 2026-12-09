---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, e22, profile, view, contradiction
Description: E22 contradictory attribute retentionとopaque authority signal selectionの事前予測、TDD実行、判断をappend-onlyで保存する。
---

# E22 Contradictory Attribute View Worklog

## Pre-execution Prediction

repositoryはsales／engineeringの二associationを保持する。ProfileはValue文字列ではなくopaque authority signalで一方を選択する。require-singleはcandidate count 2からambiguousを導出する。storage LWWは一Profileの入力を失う。

## Execution Log

Not executed at the time of this entry. Expected TSVs were authored before source、manifest、evaluator。

## 2026-07-16T13:22:00+09:00 — RED

Profile labelとValue bytesを切り離したauthority mapping sourceを作成し、missing evaluatorのREDを開始した。

## 2026-07-16T13:25:00+09:00 — GREEN

矛盾する二属性をrepositoryから消さず、Profile authority joinで選択し、single-required Viewだけambiguous count 2を返した。

## 2026-07-16T13:30:00+09:00 — Negative controls

LWW collapseとvalue-keyed selectionを独立に破壊し、両方のexpected mismatchを固有markerで検出する。

## 2026-07-16T13:33:00+09:00 — REFACTOR judgment

保存repositoryと意味論Viewを別queryに保つこと自体が結論なので共通化しない。全tests greenを確認した。

## Pre-execution Correction — 2026-07-16T10:30:00+09:00

Acceptance review F-2を受け、Profile labelsを`profile-one/two`へ変更した。`profile-one`はauthority-bからengineering、`profile-two`はauthority-aからsalesを選ぶ。これによりProfile／Value name matchingは成立せず、value-keyed evaluatorを第二negative controlとして検出できる。旧predictionは実行前にsupersededされ、Git historyとAcceptance Correctionに保持される。

## References

- [Acceptance](../ACCEPTANCE-E19-E24.md)
- [TDD Ledger](../TDD-E19-E24.md)
