---
Type: REVIEW
Updated: 2026-07-26T22:00:00+09:00
Status: active
Tags: licium, public, reviewer, package, review
Description: Public Reviewer v2 Plan／Acceptanceのscope、claim、safety、rights、authorization review。
---

# Public Reviewer v2 Plan Review

## Reviewed Artifact

```text
6f4aeb79efab40776a7c2d0a02aeee7eb09b71b6
```

二つのindependent read-only reviewsは`CHANGES_REQUIRED`を返した。

## Scope／Reader Findings

- material claim inventoryとsupported／candidate evidence separationがv2本文にない;
- cold-reader question IDs、entry points、required fields、verdictがない;
- reviewerへのwhy-now、feedback wanted、shortest pathがlinkだけでは不足;
- `64 executable files`と30 relationsの用語が曖昧;
- safety patternがpublicなagent概念まで拒否し得る。

## Safety／Promotion Findings

- Common MUST／i18n MUST／profile fieldsのadditive inheritanceがnormativeでない;
- candidate normative claimsを既存四class taxonomyで正確に表せない;
- rights／dataが変更九pathsだけで、86 source pathsをcoverしない;
- historical protected artifactsとcontrol revisionが不明確。

## Adopted Corrections

全findingを採用した。

- Common Contract Correction 9へ`candidate` classとcandidate matrixを追加;
- v2はCommon全requirementsをbindingに継承;
- exact material inventory、cold-reader matrix、review invitationを追加;
- rightsは86 sources exactly-once、historical reuseはblob／mode／rights／origin一致時
  だけとした;
- historical control revision `022bf1f9`とprotected set、80-file digestsを固定;
- 用語を64-file executable closure、30 relation oracle files、79 rowsへ訂正;
- safetyをprivate agent／reviewer identityとtranscript provenanceへ限定した。

## Pending

Correction後のexact commitをfresh re-reviewする。package implementation GREENは
Plan acceptanceと別にreviewする。
