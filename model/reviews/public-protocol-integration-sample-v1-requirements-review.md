---
Type: REVIEW
Updated: 2026-07-31T00:40:00+09:00
Status: confirmed
Tags: licium, public, sample, oidc, protocol-integration, requirements
Description: Public Protocol Integration Sample v1の実装前Plan／AcceptanceをCommon Contract、Roadmap parent、runtime dependency境界に照らして検査する。
---

# Public Protocol Integration Sample v1 Requirements Review

## Reviewed Inputs

- `model/PLAN-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md`
- `model/ACCEPTANCE-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md`
- `model/ACCEPTANCE-PUBLIC-SAMPLE-CONTRACT.md`
- `publication/protocol-integration-roadmap/profile.tsv`
- current Protocol Integration Proof runner／lock boundary

requirements commit:

```text
24aef4b5
```

## Result

```text
High:    0
Medium:  3
Low:     0
Verdict: CHANGES_REQUIRED
```

## M1 — Inherited reader-visible authority closure

新candidateはRoadmap candidateをparentにするが、Acceptance D03はroot READMEの
`planned` wording訂正だけを直接要求する。parentの609 filesには他のreader-visible
文書もあるため、baseline union分類だけでは「実装済み有限proof」と矛盾する継承文書を
見落とせる。

### Required Correction

parent candidateとlive baselineのreader-visible全pathsをinventoryし、各pathを
consistent、historical-with-banner、replaced-current-authorityのいずれかへ分類する。
current authorityとして残る`Proof is planned/not implemented`相当のmaterial claimを
0件にするnegative gateを追加する。

## M2 — Runtime network and port boundary

Setupがnpm registry accessを必要とすることは明記されるが、actual OIDC proofの
loopback portsとruntime外部network境界がProfile requirementになっていない。port
collisionをsemantic failureと誤読し、またruntimeがexternal IdPへ接続すると誤読できる。

### Required Correction

Profileへsetup networkとproof runtime networkを別fieldで固定する。runtimeは
loopback `127.0.0.1:56100`、redirect identifier `127.0.0.1:56101`を使用し、56101に
listenerを要求せず、external networkを要求しない。port unavailableはenvironment
precondition failureとして独立診断する。

## M3 — Immutable candidate versus disposable execution copy

C05はcandidateの`node_modules`を0件とし、E02はsetupが`node_modules`を作る。
artifactとexecution workspaceの区別を明示しないと、install後treeをcandidateと呼ぶか、
node_modulesを黙ってignoreするかが実装依存になる。

### Required Correction

review／authorization対象はdependency未installのimmutable candidate treeとする。
runtimeはそのbyte-identical disposable copyでのみ`npm ci`を行う。install前後で
tracked candidate pathsのkind／mode／bytesとlockfile不変を検査し、`node_modules`は
runtime-generated excluded pathとしてcleanupする。rights inventoryはlockfile bytesと
非vendored dependency metadata／license observationを区別する。

## Accepted Boundaries

- Roadmap candidateをhistorical recordとして保存し、successorでcurrent stateを訂正する。
- exact二providerと63 suitesを越えて一般化しない。
- `node_modules`、runtime secrets、private review corpusを公開artifactへ含めない。
- candidate acceptance、owner artifact approval、local prep、pushを分離する。

## Authority Boundary

このreviewはrequirements qualityだけを扱い、candidate implementation、runtime
result、rights countersign、public mutationをacceptしない。

## Adjudication

M1–M3はすべてacceptedされ、Acceptance Correction 1とTDD L003へ反映された。

- inherited reader-visible全pathsのclassificationとstale-current-claim rejection;
- setup network／loopback runtime／port preconditionの分離;
- immutable candidateとdependency-installed disposable execution copyの分離;
- lockfile publication rightsと非vendored dependency observationの分離。

```text
High:    0
Medium:  0
Low:     0
Verdict: ACCEPTED FOR IMPLEMENTATION
```

このverdictはrequirements freezeだけをacceptする。
