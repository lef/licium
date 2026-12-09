---
Type: REVIEW
Updated: 2026-07-26T22:32:33+09:00
Status: active
Tags: licium, public, reviewer, human, rights, data, claims
Description: Public Reviewer v2 local preparation前に必要なhuman rights／data／material-claim countersignのexact checklist。
---

# Public Reviewer v2 Human Countersign

## State

```text
verdict: PENDING
```

本recordはautomationまたはagent reviewでacceptへ変更しない。project ownerの明示回答
だけを記録する。

## Artifact Reviewed

```text
candidate source revision:
b331f04f8517b9821d96b3563657e691e3a8a191

profile revision:
078843945619a41e9911c18453573ef518fc3179

profile SHA-256:
65ef73fca7c96588826815e15c29bccea414d62284966edfad0ff61f87826fce

manifest SHA-256:
ea42117ae164b7941692c228cf5835501165fd50da5cfb76ede7a747f61cbe25

rights SHA-256:
5c3da04b11372eed2d9033e2ec11887d3502ed64e8e66c11525ba59aefc1e043

claims SHA-256:
6ca4ceab2f6e3332a9357426c7937adbf9a58f3e2af7f6a46a2ef4129ac626a8

claim locations SHA-256:
7d02327538d36b9151e3bbdb5b4ff7a334603236ec6f0c6b4c66d8b5ba34ceb5

proposed tree:
2d3c917196c00e455c2086abd5ed2a9f0c504199
```

## Rights and Data Assertions

- 86 manifest sourcesをexactly once reviewする;
- project licenseはMIT、required noticeは`LICENSE`;
- 56 source rowsはfirst-party approved;
- 30 expected TSV source files（79 physical rows）はproject-authored synthetic
  fixture;
- copied third-party source／assetは0。named external systemsはlink／citation;
- PII、customer data、production data、binary assetは0;
- unknown license、redistribution authority、data originは0。

## Material Claim Assertions

- 21 authority documents、143 unique material claims、340 bound locations;
- 7 supported claimsは同梱E67–E72／reproductionだけ;
- 111 candidate claimsはstable／implemented／supportedへ昇格しない;
- 83 Backend subassertionsはpublic requirements inventoryであり、executable backend
  evidenceではない;
- SQLite／Spanner conformance、production、Rust implementation、E73R inclusion、
  technical push authorizationを主張しない;
- section-level再走査でpublic readerを誤導するmaterial omissionを認識していない。

## Authorization Boundary

`ACCEPTED`は上記artifactに対するhuman countersignだけを意味する。sibling public
repoへのcopy-only local preparation／commitを次gateへ進められるが、public GitHub
pushをauthorizeしない。

## Human Decision

project ownerの回答後、exact wording、timestamp、artifact bindingsを保持して
`ACCEPTED`または`REJECTED`を追記する。旧PENDING stateは削除しない。

## Human Decision — ACCEPTED

```text
decision timestamp: 2026-07-26T22:32:33+09:00
decision maker:     project owner
exact response:     読んだ。承認
verdict:            ACCEPTED
```

project ownerは本recordを読み、上記exact responseで承認した。承認対象は
`Artifact Reviewed`、`Rights and Data Assertions`、`Material Claim Assertions`へ
bindingする。

このdecisionにより、reviewed public baselineへのcopy-only local preparationと
local commit gateへ進める。public GitHub pushは承認していない。

## References

- [Results](../RESULTS-PUBLIC-REVIEWER-V2.md)
- [Acceptance](../ACCEPTANCE-PUBLIC-REVIEWER-V2.md)
- [Rights Inventory](../../publication/public-reviewer-v2/rights.tsv)
- [Material Claims](../../publication/public-reviewer-v2/claims.tsv)
- [Claim Locations](../../publication/public-reviewer-v2/claim-locations.tsv)
