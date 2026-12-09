---
Type: WORKLOG
Updated: 2026-07-17T13:51:02+09:00
Status: active
Tags: licium, model, e47, publication, observation, audit, tdd
Description: E47 Root parentsとPublisher observed Headsの情報差をdemonstrationしたTDD記録。
---

# E47 Publication Observation Worklog

## RED

runner不在を固有markerとstatus 1で確認した。

## GREEN

evaluation snapshot Headsを`r1/r2`とし、同じ`r3 parent r1`を提示するaware／unaware Publicationsへ異なるobserved Head setsを与えた。observation-preserving relationは二casesを区別し、parents-only projectionは一semantic shapeへcollapseする。

local snapshotにない`r-missing`は虚偽またはmalformedとせず、`unverifiable-observed-head`だけを返す。そのPublicationへ通常のnot-observed分類を重ねず、確認不能状態を先に保つ。

このGREENはschema capacityのdemonstrationであり、`observed_head_ids`の必須採用、Publisher intentの真実性、audit requirementを証明しない。

## Negative Control

Publisher observation relationを無視してRoot parentsを代入するmutantを置いた。aware／unaware差とunknown observed Head warningが失われ、classification expectedに一致しない。情報差の存在だけを検出し、保存価値の採用判断は行わない。

## REFACTOR

E47をshared suiteへ接続した。これによりAcceptanceの全35 expected relationsと十negative identitiesが一commandから実行される。

## Post-REFACTOR Audit Strengthening

projection variantsの比較をmember countから双方向`EXCEPT`へ変更した。同数で異なるobserved Head setsでも区別し、parents setがexact equalであることを別に確認する。fixture outputは変わらない。
