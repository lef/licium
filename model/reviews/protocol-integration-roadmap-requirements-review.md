---
Type: REVIEW
Updated: 2026-07-30T15:00:00+09:00
Status: active
Tags: licium, public, roadmap, acceptance, tdd, review
Description: Roadmap-only follow-upのexact inheritance、claim closure、negative-control non-vacuityをimplementation前に検査した独立review。
---

# Protocol Integration Roadmap Requirements Review

## Reviewed Bytes

```text
Acceptance SHA-256:
ceed3536e724a795e4843edb84821b0184447d4d6f1de2e4f820d227c71985fa

TDD SHA-256:
983989fbfd9e7e3b07f2c65321d5a911c5369c27637b275c2b6afbed88edeebf
```

reviewerはread-onlyでfile、Git、jj、public repositoryを変更しなかった。

## Findings

```text
High:   0
Medium: 3
Low:    0
```

### Medium 1 — Full inheritance schema

609-row coverageはあったが、608 unchanged manifest／source-lock rowsの
field-exact一致とrightsのcomplete eleven-field一致が要求されていなかった。
一部fieldsだけの比較ではlicense path、data flags、provenanceを安全に継承できない。

### Medium 2 — Material-claim closure

二つの`not-implemented` claimsだけでは、PR02–PR08のengine reuse、分離、
backend characterization、Rust replacement、Core scope、promotion authorizationを
個別にinventoryできない。candidate／supported material statementsにunique ID、
英日locations、適切なmatrixが必要である。

### Medium 3 — Control non-vacuity

RM-N01–RM-N12にclass、exact mutation site、preserved preconditions、
actual reachability、unique marker、inner nonzero status、exact postconditionsがなく、
unrelated earlier failureによるfalse-greenを排除できなかった。

## Verdict

```text
CHANGES REQUIRED
```

exact parent tree／counts、英日parity、full safety rescan、requirements-first RED、
candidate／local preparation／commit／pushの分離は妥当だった。

## Adjudication

三findingはすべてacceptedである。Acceptance Section 16とTDD L002へadditive
Correctionを記録した。Correction後bytesはfresh re-reviewを必要とする。

## First Correction Re-review

```text
Acceptance SHA-256:
1ea3ed3aa7dc979c5b7bac78b2f7539014359ed8e7dc78cc753d7d7aec5df71e

TDD SHA-256:
f18ba24b4469f01829babb54ca4e3e67756b65d26aecb22abdb32fec22747167

High:   0
Medium: 1
Low:    0
Verdict: CHANGES REQUIRED
```

complete-schema inheritanceとcontrol non-vacuityはresolvedだった。残るfindingは、
Section 15のprovisional二IDsがSection 16の十二IDsに明示的にsupersedeされず、
current claim totalが12または14になり得ること、およびPR06のOIDC／security
certification non-commitmentsが欠けることだった。

findingをAcceptance Section 17とTDD L003へ採用した。current inventoryは12 IDs、
candidate 9、not-implemented 3、英日24 locationsである。
`RM-NOT-PRODUCTION-IDP`はproduction IdP、OIDC certification、security
certificationの三non-commitmentsを持つ。

## Second Correction Re-review

```text
Acceptance SHA-256:
3ff82fc377d2aff385917a01889b1bbf66cd715beab8edb99aff50aa2474f69d

TDD SHA-256:
1b9edbdd0d5af18af6787f47f290f862bf4a5a04138cb3a7229d3483834beac1

High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED
```

旧Section 15 IDsはhistoricalでcurrent inventoryから除外され、current totalsは
12 unique claims、9 candidate、3 not-implemented、英日24 locationsに一意化された。
PR06のproduction IdP、OIDC certification、security certification non-commitmentsと
RM-N05三subcasesも明示された。

complete-schema inheritance、claim closure、RM-N01–RM-N12 non-vacuity、
requirements-first TDD orderingに新しいHigh／Medium findingはない。

このverdictはRoadmap requirementsだけをacceptする。candidate、builder、verifier、
self-test、local preparation、local commit、public pushをacceptまたはauthorizeしない。
