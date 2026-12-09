---
Type: REVIEW
Updated: 2026-07-30T14:40:00+09:00
Status: active
Tags: licium, public, roadmap, inventory, spark, review
Description: README-only Roadmap follow-upでPublic Reviewer v3の608 unchanged filesを安全に継承するためのmechanical inventoryと裁定。
---

# Protocol Integration Roadmap Overlay Inventory

## Scope

Spark reviewerはread-onlyでPublic Sample Contract、Protocol Integration Acceptance、
Public Reviewer v3のmanifest、source lock、rights、claims、claim locations、
safety exceptions、READMEを検査した。file、Git、jj、public repositoryを変更しなかった。

## Mechanical Findings

v3 candidate inventoryは次のcardinalityを持つ。

```text
manifest:           609 rows
source lock:        609 rows
rights:             609 rows
claims:             159 rows
claim locations:    399 rows
safety exceptions:   49 rows
```

README-only follow-upでもpartial README auditだけでは不十分であり、次を
full-candidateで検査する必要がある。

- 609 destination paths、kinds、modes、blobs、SHA-256;
- `README.md`以外の608 destinationsのexact parent一致;
- manifest、source lock、rightsのfull closure;
- READMEにauthorityを持つexisting claims／locationsのanchorとwording;
- full safety scanとREADME blobにbindingされたexceptions;
- deterministic two-build;
- current status、planned Roadmap、英日parity、段階authorization。

v3 inventoryでREADMEへ直接関係するhistorical rowsは少なくとも次である。

```text
manifest.tsv:          row 2
source-lock.tsv:       row 2
rights.tsv:            row 601
safety-exceptions.tsv: rows 1 and 6
```

claims／claim locationsではREADME authorityを持つ既存rowsを、anchorを保つ場合も
再検査する必要がある。

## Adjudication

reviewerはv3 source rowとそのhash fieldsを更新する案を提示した。この部分は
`rejected`とする。

理由は、現行Public Reviewer v3のexact source、inventory、candidate treeを
遡及変更し、Acceptance Section 11の「v3 exact candidateを変更しない」に違反する
ためである。

Roadmap follow-upは次のadditive structureを使用する。

```text
unchanged v3 publication source and inventories
    + new Roadmap overlay source
    + new Roadmap full-candidate manifest / source lock / rights / claims / safety
```

新inventoryは608 unchanged destinationsをv3 candidateとexact照合し、
`README.md`だけをnew source／blob／SHAへbindingする。新しいplanned claimsは
既存claimsを上書きせず、`not-implemented` rowsとして追加する。

## Disposition

```text
mechanical 609-file inheritance finding: accepted
affected historical-row inventory:       accepted
edit-v3-source recommendation:            rejected
new additive overlay boundary:            required
```

このreviewはRoadmap candidate、builder、verifier、local preparation、pushを
acceptまたはauthorizeしない。
