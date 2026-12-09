---
Type: WORKLOG
Updated: 2026-07-17T13:51:02+09:00
Status: active
Tags: licium, model, e45, merge, authority, headset, tdd
Description: E45 merge Root保存、Publication、acceptance、Authority-scoped ancestor reductionのTDD記録。
---

# E45 Accepted Merge Reduction Worklog

## RED

runner不在を固有markerとstatus 1で確認した。

## GREEN

四observationsへordinalを与え、Root、Publication、Attestationがそれぞれ利用可能になるstageを分離した。accepted relationは各observationのTrust Rule joinから導出する。

global Root DAGでは`r-other`が`r3`のdescendantである。一方、HeadSet queryは同じobservation、Authority Domain、Trust revision内のaccepted proposed Rootsだけでancestorを除く。このため`authority-main/r3`と`authority-other/r-other`は同時にHeadsになる。

Headから外れた`r1/r2`はcomplete Rootsとして残り、明示Root Viewを再現できる。physical deletionまたはmerge contentsの正しさは検証しない。

## Negative Controls

- ancestor accumulationはHeadSetをaccepted proposal Setと同一視する。
- cross-authority reductionはRoot DAGがglobalであることをAuthority ownershipと誤解する。

後者はRootの保存可能なancestryと、Publication acceptanceから導くAuthority-scoped HeadSetを分けるための最小反例である。

## REFACTOR

E45をshared suiteへ接続し、HeadSet stage changesとhistorical Viewsを後続E46回帰へ含めた。
