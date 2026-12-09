---
Type: WORKLOG
Updated: 2026-07-17T13:50:00+09:00
Status: active
Tags: licium, model, e44, peer, sqlite, offline, headset, tdd
Description: E44を二つのSQLite filesでoffline作成、交換、multi-Head再導出したTDD記録。
---

# E44 Offline Multi-Head Worklog

## RED

Peer runner不在を固有markerとstatus 1で確認した。

## GREEN

各runでtemporary directoryへ`peer-a.sqlite`と`peer-b.sqlite`を別々に作る。共通`r0`からAは`r1/value-a`、Bは`r2/value-b`をofflineで作り、各local Publicationを同じTrust Ruleで受理する。

offline HeadSetを評価後、各branchのRoot、RootParent、State Object、RootMember、Publication、AttestationをSQL statementsとしてexportし、相手fileへimportした。post-sync queryは両fileで`r0`をancestorとして除き、`r1`と`r2`をHeadsとして残す。

`profile-require-single-head-v1`はwinnerを選ばず`concurrent-heads`と二member Rootsを返す。このfixtureはreal network、concurrent process、liveness、merge policyを検証しない。

## Negative Control

HeadSet evaluatorをtest seamから`MIN(root)` mutantへ差し替えた。offlineは一Headなのでpassし、同期後だけ一branchを失ってexpected mismatchになる。単なる全case failureではなくmulti-Head境界を狙う。

## REFACTOR

E44をshared publication/view suiteへ接続した。temporary Peer filesは各target／negative runのtrapで解放される。
