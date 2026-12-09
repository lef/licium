---
Type: RESULT
Updated: 2026-07-17T17:53:33+09:00
Status: confirmed
Tags: licium, model, identity-definition, context, delegation, multi-head, replay, result
Description: E48–E54の44 relations、26 negatives、Acceptance corrections、支持されるIdentity evaluation境界と非結論。
---

# E48–E54 Identity Evaluation Results

## Verdict

固定済みAcceptanceに対し、44 relationsと26 negative identitiesがGREENとなった。

```text
IdentityResult = Evaluate(
    source Root / HeadSet,
    IdentityDefinition,
    Context bindings,
    Trust revision,
    evaluation time,
    evaluation semantics revision
)
```

これはAPI signatureではない。Identity自体をversionedと呼ばず、導出に使ったstate、data、意味論を特定できる候補contractである。

## Per-experiment Results

### E48 IdentityDefinition

values-only、relations、bounded traversal、constraints／completenessのcapacity差を同じneutral recordsから観測した。Definition revisionのambient latest置換と非選択secret混入をnegativeで検出した。D4 shapeまたはDSL採用は非結論である。

### E49 Context

opaque labelは有限casesを区別できるが、near-miss bindingを説明または合成できない。explicit purpose、relationship、acting role、audienceはsame tenant／same Authority DomainのIdentity Viewsを分けた。Contextはtenant、Entity、Authority Domainのaliasではない。

### E50 Delegation

guardian、accountant、LLM Agent、workloadを同じObjectField／Relation machineryで表し、scope、audience、validity、Attestation、retractionからIdentityResultへ含め得るdelegated-authority relationsを導出した。final permit／deny、legal agency、general capability systemは扱わない。

### E51 multi-Head

per-Root results、typed conflict、explicit Definition projectionを同時に保持できた。arbitrary winner、unconditional union、cross-Authority HeadSet、conflict-as-successをnegativeで検出した。M3／M4／M5のdefault winnerは未決である。

### E52 Context-bound Delegation

purpose、audience、acting roleのconjunctionがdelegated-authority relationの包含を変えた。father Context、Consumer recovery、SOC operations、Agent case scopeを混合しないfinite behaviorを得た。これはauthorization decisionではない。

### E53 Replay

source、Definition、Context、Trust、time、evaluation semanticsを一軸ずつ省略するcounterexampleを得た。R7だけがfixture上sufficientだった。Local／Peer semantic differencesは0。optional PublicationObservationはoffline diagnosis候補でありsemantic replay mandatoryではない。

### E54 IdentityResult

complete-empty、unavailable、incomplete、conflict、Context failure、Definition failure、forbidden、Trust rejectionを区別した。source evidenceとevaluation input refsは全status casesで保持し、conflict／provenanceはconditional optional sections候補となった。

## Acceptance Corrections During Execution

- Correction 2: `human-d2` leak count omission。
- Correction 3: accountant `scope, authority_ref` column order。
- Correction 4: E52 missing-binding leak rows。

いずれも旧expectedと理由を履歴に残し、実装commitより先へ分離した。relation schema/countとdesign winnerは変更していない。

## Self-audit Strengthening

- 五leak-bearing experimentsへsource sentinel non-vacuity assertionを追加。
- E52／E54 constant-zero可能性をactual output-value scanへ変更。
- E50 negative mutantsをexpected-like literal rowsからneutral source derivationへ変更。
- expected TSV 44 filesはinitial Acceptance ancestryを保ち、上記明示Corrections以外で変更していない。

## Supported

- Identityを一Entity recordではなく、明示stateから選ばれたValuesとRelationsとして構成できる。
- Context bindingsはIdentity compositionとdelegated-authority relation inclusionを変え得る。
- DelegationをPair Kernelとは別の魔法primitiveにせずtyped upper interpretationで扱えるfinite capacityがある。
- multi-Headをstorage LWWせず結果へ保持できる。
- semantic replayはevaluation semantics revisionまで含むpinned inputsを必要とするcaseがある。
- failure、empty success、conflictをsilent empty rowsへ潰さないlogical envelopeを持てる。

## Not Supported

- general Context ontology、stable IdentityDefinition DSL。
- multi-Head default resultの最終選択。
- final authorization permit／deny、risk decision。
- real Trust、signature、rotation、revocation。
- canonical bytes、IdentityResult permanent ID、content hash。
- production privacy proof、performance、network convergence。
- Rust type、ORM、wire schema。

## Next Decision

次はE55–E60 Trust temporal semanticsである。ただしその前に、E51のM3 per-RootとM4 typed conflictをReference contractで両方保持するか、RESULTSに基づく設計議論を行える。

## Subsequent E51R Refinement

後続の[E51R](RESULTS-E51R.md)は、E51の`private-role concurrent-heads` rowをConflict contractとして採用しない。旧rowはM4 candidate comparisonの履歴として保持する。refinementではconcurrencyをRepository state、ConflictをpinされたDefinition／Constraintに相対的なDerived Resultへ分離し、Definition validationを同形Evaluationで扱った。

## References

- [Plan](PLAN-E48-E54.md)
- [Acceptance](ACCEPTANCE-E48-E54.md)
- [TDD Ledger](TDD-E48-E54.md)
- [Exit Audit](EXIT-AUDIT-E48-E54.md)
- [E51R Refinement](RESULTS-E51R.md)
