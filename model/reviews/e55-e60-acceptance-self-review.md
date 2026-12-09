---
Type: REVIEW
Updated: 2026-07-17T22:25:00+09:00
Status: confirmed
Tags: licium, model, e55, e60, acceptance, review, trust, temporal
Description: E55–E60 initial Acceptanceのorthogonality、non-vacuity、Definition-driven derivation、recorded decision evidenceに対するcritical self-review。
---

# E55–E60 Acceptance Critical Self Review

## Verdict

39 relation shapesと28 negative identitiesはPLANを概ねtraceするが、fixture前に五Correctionが必要である。E56 verification／binding交絡とE60 Definition Finding／decision observation evidence欠落はhigh severityである。

## Findings

### AR1 — high — E56 verification failureとBinding rejectionが交絡する

initial expectedは`attestation-failed`を`binding-untrusted`へ結び、verification=`failed`、binding=`rejected`とした。これでは`verified != trusted`と`one failure isolation`を独立に判定できない。Source Requirementsの「verifiedだがAuthority binding rejected」caseもexpected rowsに存在しない。

Correction：accepted `binding-failed`を使うfailed Attestationと、rejected `binding-untrusted`を使うverified Attestationを分ける。Attestation countは4から5へ訂正する。

### AR2 — high — E60 invalid DefinitionのFinding graphがexpectedにない

`expected-definition-validation.tsv`はinvalid dependency countを持つが、uniform Derived graph側はcomplete Definitionのvalidation edgesしか固定していない。専用validation relationだけをGREENにし、Definition-as-Source Result graphを欠落させるfalse greenが可能である。

Correction：invalid Definitionのevaluated-definition、result-kind、status、diagnostic edgesを`expected-result-graph-edges.tsv`へ追加する。

### AR3 — high — recorded Trust Observationとstate transitionの参照edgeがない

`expected-recording-disposition.tsv`はHead acceptance等を`observation_required=yes`とするが、Result refとstate transition refを結ぶexpected evidenceがない。固定文字列のmatrixだけでGREENになり得る。

Correction：少なくともHead acceptanceとPublication rejectionについて、Decision ObservationからResultとstate transitionへのedgesをResult graph expectedへ追加する。ordinary readにはObservationを作らないnegative／absence assertionを要求する。

### AR4 — medium — E55 receipt observationがoutput evidenceから見えない

Source Requirementsはclaimed effective timeとreceiptを分けるが、initial cut membershipはRevocationEvidence本体だけを追加し、receipt observation objectの存在をexpectedへ固定しない。N3がconstant mutantになり得る。

Correction：`cut-after`へ別`receipt-revocation-1` Evidenceを追加し、RevocationEvidenceとの別object性をsource assertionする。

### AR5 — medium — E60 verification-failed statusのBinding axisがunknown

E60 status matrixの`verification-failed`がbinding=`unknown`だと、E56で分離したorthogonal axesをResult envelopeで再び失う。failed verificationでもBinding applicabilityを独立に評価できるfixtureが必要である。

Correction：`verification-failed`をbinding=`applicable`とし、Trust rejectionがverification axisに由来することを保持する。

## Cross-cutting False-green Requirements

- sourceへexpected status、reason、dispositionをauthoritative rowとして格納しない。
- Definition／Constraint refsとEvidenceからResultを導出する。
- same-time／different-cut、same-cut／different-timeはlabelsだけでなく少なくとも一membership／applicability差を持つ。
- E56 five Attestations、E57 overlap two applicable Bindings、E58 prior three Results、E59 two perspectives、E60 three secret sentinelsをsource assertionする。
- Decision Observation countはstate-transition use casesだけに存在し、ordinary-readは0である。

## Required Corrections

1. E56 orthogonal Attestation／Binding rows。
2. E60 invalid Definition Finding edges。
3. E60 Decision Observation linkage edges。
4. E55 receipt observation membership。
5. E60 verification-failed Binding applicability。

旧expectedと理由をAcceptance Correctionへ残し、Correction commitをfixture／evaluatorより前に置く。

## Review Scope

initial Acceptance commit `02c47f57`をread-only評価した。source fixture、evaluate SQL、runnerは存在しない。

## Correction Disposition

Acceptance Correction 1はAR1–AR5をすべて反映した。E56 axesを直交化し、E60 invalid FindingとDecision Observation edgesを追加し、E55 receipt objectを明示し、failed verificationのBinding applicabilityを保持した。relation schemas/countsとnegative identitiesは不変であり、fixture作成前Correctionとして妥当である。

## References

- [Acceptance](../ACCEPTANCE-E55-E60.md)
- [Plan](../PLAN-E55-E60.md)
- [Plan Critical Self Review](e55-e60-plan-self-review.md)
