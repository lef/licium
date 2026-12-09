---
Type: RESULT
Updated: 2026-07-17T19:45:00+09:00
Status: confirmed
Tags: licium, model, trust, temporal, rotation, revocation, result
Description: E55–E60の39 relations、28 negativesから得たTrust temporal semanticsの支持範囲と非結論。
---

# E55–E60 Trust Temporal Semantics Results

## Verdict

固定済みAcceptanceに対し、39 relationsと28 negative identitiesがGREENとなった。有限fixtureが支持する最小contractは、TrustをObjectの属性へ潰さず、明示的にpinした入力からResultを導出することである。

```text
TrustResult = Evaluate(
    evaluation subject,
    Trust Definition,
    evidence graph,
    Binding graph,
    evaluation-time binding,
    knowledge cut,
    evaluation semantics
)
```

これはAPI signature、保存schema、stable status enumではない。

## Per-experiment Results

### E55 Temporal Axes

evaluation time、knowledge cut、claimed effective time、receipt observationは同一軸ではない。同じ過去時点でも当時既知だったEvidenceだけを見るqueryと、後から得たEvidenceで過去を再評価するqueryは異なるResultを返し得る。

### E56 Object and Evidence

Root／Publication、Attestation、cryptographic verification、Binding acceptance、Trust acceptanceを分離できた。再署名はRootを変更せず、one failed Attestationも他のaccepted Attestationsを無効にしない。

### E57 Rotation

rotation continuityはdelivery orderや`latest` labelから決めず、cut内Evidence、issuer Binding、selected Trust Definitionに相対的に評価できた。old／new Bindingのoverlapとhistorical evaluationを保持できる。

### E58 Revocation

同一RevocationEvidenceはDefinition、scope、evaluation time、knowledge cutにより異なるResultを持ち得る。prior Resultは後の再評価で上書きせず、historical observationとして保持できる。

### E59 Plural Trust

同じEvidence、cut、timeでもpersonalとEnterpriseのTrust Definitionは異なるResultを返し得る。Repository write能力、Identity Authority、bridge Evidenceの評価は別であり、global trusted flagへcollapseできない。

### E60 Pinned Result

verification、Binding applicability、Trust disposition、completenessをorthogonalに保持するResult graphを構成できた。Definition validationも同じDerived graph shapeを使い、unknown dependencyをFindingとして表せる。state transitionに使用したResultはDecision Observationへlinkできる一方、ordinary readは必ずしも永続Observationを要しない。

Local／Peerの別SQLite sourcesは逆delivery orderでも同じobject setから同じ比較結果を得た。key material、signature bytes、private Identity valueの三sentinelsはResult projectionへ漏れなかった。

## Supported

- TrustはObjectへ格納するglobal booleanではなく、pinされたDefinition、Evidence、Bindings、time、cut、semanticsに相対的なDerived Resultになり得る。
- evaluation timeとknowledge cutを分離すれば、as-known-thenとretrospective evaluationを同じRepository historyから再現できる。
- rotation、revocation、plural Authorityをordinary Source objectsとDefinition-relative evaluationで扱える。
- Definition自体をSourceとして検証し、Findingを通常のResult graphへ載せられる。
- write／state transitionへ使ったResultだけをObservationとして記録する候補境界が成立する。
- Resultはsecret bytesを複製せず、参照とdiagnosticを保持できる。

## Not Supported

- real cryptography、secure clock、key custody、production Trust Framework。
- universal rotation／revocation policy、legal agency、authorization permit／deny。
- stable Definition language、status enum、wire format、Result permanent identity。
- distributed consensus、network convergence、performance、storage retention／GC。
- SQLite以外のbackend equivalence、Rust types、ORM mapping。
- finite sentinelによる一般的なnon-leakage proof。

## Design Consequence

Repository CoreはTrust-specific magic objectsを必要としない。Source graphとEvaluation engineがcoreの二面であり、Trust、Context、Identity composition、Definition validationはpinされたDefinitionを通して同じevaluation shapeへ載せられる可能性が高い。

ただしResultを常に保存する必要はない。ordinary readはephemeralでもよく、Head acceptance、Publication rejection、rotation continuity acceptanceなどRepository stateを変える判断にはResultを参照するDecision Observationを残す候補が支持された。

## References

- [Plan](PLAN-E55-E60.md)
- [Acceptance](ACCEPTANCE-E55-E60.md)
- [TDD Ledger](TDD-E55-E60.md)
- [Exit Audit](EXIT-AUDIT-E55-E60.md)
