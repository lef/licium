---
Type: RESULT
Updated: 2026-08-09T00:00+09:00
Status: confirmed
Tags: licium, experiment, authentication-evidence, resolution, sync, independence
Description: E111–E117のEvidence identity、三placement、別process Sync、ancestry、replay、independence結果。
---

# E111–E117 Detailed Results

## Executed Result

Authentication Evidenceを既存10-column Object store上のordinary `evidence`、`binding`、`fact`、
`root` Objectsとして表現した。EvaluationはEvidence Root、Definition、Profile、Context、Trust
revision、evaluation-time binding、assurance requirementをpinし、全pinsを含むResultを返した。

同じEvidence graphをinline bundle、experiment-local transient ref、Repository exportから別consumer
processへ渡した。三Resultはbyte-identicalだった。Repository pathではflat-file producerからSQLite
consumerと、その逆方向を既存Filesystem Syncで完走した。

## Identity and Closure

同じObject bytesのretryはObject数を変えなかった。同じsubject、method、assurance、provenanceを持つ
異なるoccurrencesは二Evidenceとして残った。同一Object IDのassurance bytesを変更すると既存backendが
collisionを拒否した。

Rootだけ届きrequired membersが不足する状態は`EVIDENCE_CLOSURE_INCOMPLETE`だった。missing Root、
missing Binding／provenance member／parent、pin mismatchをそれぞれtyped failureにし、partial Resultや
ambient substitutionを作らなかった。

## Ancestry and Replay

三段chainとdiamondを解決した。diamondはshared ancestorを一Objectとして保持し、top Evidenceからの
二pathsを失わなかった。cycle、missing parent、実験上のdepth limitは別Findingsになった。

pinned historical requestの後にambient fact、Trust revision v2、別Rootを追加してもResultは変わらなかった。
これはhistorical pinsのreplayを支持するが、Trust revision v2や別Rootをaccepted Headとして評価した
ものではない。

## Definition-relative Independence

independenceはEvidenceまたはRootのglobal propertyではなかった。同じfixturesを三Definitionsで評価した。

- 異なるoccurrencesは`distinct-occurrence`を満たすが、relayされた同一occurrenceは満たさない。
- 異なるBindingsは`distinct-binding`を満たすが、別occurrencesでも同一Bindingなら満たさない。
- 異なるAuthoritiesは`distinct-authority`を満たすが、別Bindingsでも同一Authorityなら満たさない。

relay fixtureは二Evidence refsと二origin-root labelsを持つ。したがってnaive root countは二になるが、
occurrence-relative evaluationは拒否した。E107のshared-root rejectionは必要なstructural controlだったが、
distinct rootsだけでindependenceを十分に証明するものではない。

## Placement and Materialization

配置はlogical Resultを変えなかった。inline／transient evaluationはinput bytesを変更せず、Repository
consumerのordinary Evaluation二回もexportを変更しなかった。Repository placementではproducerの
explicit Source ingestだけがEvidence Objectsを追加した。optional persisted Resultは別Objectとして
追加できたが、state transitionとDecision Observationは追加されなかった。

したがって、ordinary Source graphにはAuthentication Evidenceを表現するfinite capacityがある一方、
全login EvidenceのRepository保存をCore requirementにする理由は得られなかった。

## Non-conclusions

10-column mapping、failure names、depth four limit、transient refはexperiment-localである。processesは
別shell invocationsだが同一hostとorchestrator filesystemを使う。network transport、canonical bytes、
cryptographic event identity、real authenticator、Trust correctness、OIDC、retention、performance、DoS、
Byzantine peerを検証していない。

## Evidence

- [Plan](PLAN-E111-E117.md)
- [Acceptance](ACCEPTANCE-E111-E117.md)
- [TDD ledger](TDD-E111-E117.md)
- [Executable fast aggregate](authentication-evidence-resolution/verify-all.sh)
- [Executable exit aggregate](authentication-evidence-resolution/verify-exit.sh)
