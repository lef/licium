---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, authentication-evidence, closure, independence
Description: E111–E117で比較するprotocol-neutral Evidence graphと七role Evaluation request。
---

# Authentication Evidence Graph

Evidenceは既存Object rowの`kind=evidence`を使い、subject、assurance、occurrence lineage、producer
Binding、parents、provenance member、methodを別rolesとして保持する。Root inventoryはEvidence、
Bindings、provenance、Definition、Profile、Context、Trust revision、time、assurance requirementを
completeに含む。

Evaluation RequestはRootと残る六pinsの七fieldsである。independenceはDefinitionの
`distinct-occurrence`、`distinct-binding`、`distinct-authority`に相対的に導出する。これらの
namesと10-column mappingはexperiment-localである。

## References

- [Acceptance](../../ACCEPTANCE-E111-E117.md)
- [Placement and process boundary](placement.md)
