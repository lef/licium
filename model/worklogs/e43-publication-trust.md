---
Type: WORKLOG
Updated: 2026-07-17T13:43:00+09:00
Status: active
Tags: licium, model, e43, publication, attestation, trust, tdd
Description: E43 Publication保存、Attestation順序、Trust acceptanceを分離したTDD記録。
---

# E43 Publication Trust Worklog

## RED

runner不在を固有markerでstatus 1として確認した。

## GREEN

delivery relationはObject arrivalだけを表す。PublicationとAttestationは別Object tablesからdecodeし、同じtraceに両方存在し、かつpinned `trust-v1`がbindingを許可した場合だけacceptedとした。

Attestation-firstを到着時に評価して破棄せず、保存後のjoinで再評価する。unsignedとunknown bindingは別diagnosticsになる。opaque token equalityであり、real cryptographyの検証ではない。

## Negative Controls

- store-equals-trust mutantはunsigned／unknown bindingをacceptedへ混ぜる。
- drop-attestation-first mutantはarrival orderをsemantic preconditionにしてvalid evidenceを失う。

どちらもreal sourceとfixed accepted-publications expectedへ対するmismatchで検出した。

## REFACTOR

E43をshared suite entry pointへ接続した。E41–E43の18 relationsと五negative identitiesを連続実行できる。
