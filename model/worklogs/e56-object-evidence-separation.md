---
Type: WORKLOG
Updated: 2026-07-17T22:45:00+09:00
Status: active
Tags: licium, model, e56, attestation, binding
Description: E56 Root、Publication、Attestation、Binding、Verification分離のTDD観測記録。
---

# E56 Object Evidence Separation Worklog

## Prediction

re-signingはRoot／Publicationを変えず、verificationとBinding acceptanceはorthogonalに評価できる。

## RED

runner不在によりstatus 1。semantic evaluatorは未実装である。

## GREEN Observation

六relationsがGREEN。五Attestationsを追加してもdistinct Root／Publicationは各1だった。`attestation-failed`はBinding acceptedだがverification failed、`attestation-untrusted`はverification verifiedだがBinding rejectedとなり、両axisを独立に観測した。

## Negative and REFACTOR Observation

四collapse mutantsを検出した。source assertionsは二orthogonal casesとone Publicationへの五Attestationsを実測し、expected Trust statusがsourceに格納されていないことを確認した。

## References

- [Acceptance](../ACCEPTANCE-E55-E60.md)
