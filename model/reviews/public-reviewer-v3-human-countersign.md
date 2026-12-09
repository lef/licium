---
Type: REVIEW
Updated: 2026-07-30T01:40:08+09:00
Status: active
Tags: licium, public, reviewer, owner, countersign, authorization
Description: Public Reviewer v3のproject-owner artifact countersign用draft。technical gate完了前はNOT STARTEDであり、public pushを許可しない。
---

# Public Reviewer v3 Human Artifact Countersign

## Current State

```text
record state:                DRAFT
technical gate:              PENDING
formal EN cold reader:       NOT STARTED
formal JA cold reader:       NOT STARTED
owner review:                NOT STARTED
local preparation:           NOT AUTHORIZED
public push:                 NOT AUTHORIZED
```

このdraftの存在はowner countersign、sibling public repositoryの変更、local commit、
public pushをauthorizeしない。全technical gateとformal readersがterminal
`ACCEPTED`になった後、decision-time remote stateを再確認してownerへ提示する。

## Exact Source and Target Boundary

```text
private authority input:
279298c28150de9c29b3fdbf817bd23f429c955a

builder/source revision:
5d301fbed3b344adca90e2594d9bbf2ff67319a4

requirements / paired-inventory / profile revision:
ba57cf671f9abdcc0053d97d508b76932438c9e0

target repository:
https://github.com/lef/licium.git

target ref:
refs/heads/main

local public baseline:
13428b5be3a6774bf49e9222f5c5deaf1dee41fa

expected live baseline:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec
```

decision時にlive remoteがexpected baselineと異なる場合、このdraftを承認せず
baseline、diff、candidate binding、reviewを更新する。

## Paired Exact Inventory

ownerは次の二fileを不可分な一つのexact inventoryとしてreviewする。片方だけの
review／countersignは無効である。

```text
manifest.tsv
Git blob:
a0b562baba491216638e9b53b35b353ed5c2af89
SHA-256:
08d367e96af5352c8ef51556151866af0ef056fd3f061d0423676d527bc3d6a7
rows / fields:
609 / 3

source-lock.tsv
Git blob:
5b6ec99038a64504eca6dc5ab0d0504d03ee5f06
SHA-256:
55994e18f58a1821b445aa835e60b36e87e8d8a9553b0b559fbdb441d40f36f4
rows / fields:
609 / 6

required join:
cut -f1-3 source-lock.tsv == manifest.tsv

observed join:
byte-identical
```

`manifest.tsv`はsource、destination、roleを固定する。`source-lock.tsv`は同じ
三fieldsへmode、Git blob ID、SHA-256を追加する。ownerは両Git blobs、digests、
row counts、field shapes、join resultをbindingする。

## Candidate

```text
regular files:   609
mode 100644:     346
mode 100755:     263
other kinds:       0
bytes:        3320752

candidate Git tree:
8643ea8ba5d42e306375edcc65a665dba3369687

canonical inventory SHA-256:
b6710248c1067dbcbffa56710927025fc686612ffd5c2985bcc4b8b7e2ff0b52

live-baseline binary diff SHA-256:
a616f6631379ea036ce68565134853b108dfa3b739fdbb67329787faffaba5f7

v2-baseline binary diff SHA-256:
4b67041a50911e94b509c381a3bdf183b59f573473917ae4d16c751826f1fdb0
```

diff shapeはlive baselineに対して529 additions／3 modifications、v2 baselineに
対して523 additions／5 modificationsで、deletion、rename、copyは0である。

## Rights, Data, Claims, and Safety

```text
profile
Revision: ba57cf671f9abdcc0053d97d508b76932438c9e0
Git blob: bcb2688bb52ee480012d090dde8f4b8517352ae8
SHA-256: e4bc6a364f5ff37a96459be19112c6bf30bc89c2a13f2c4ef22399accc87373a

rights.tsv
Git blob: 7c2c2427cd66d432144baae6bf2fca4a53f82c5a
SHA-256: 06124a9f40025b05c9c413c586b80e6b65979c7405e98676bf38337ea88063d4
rows: 609

claims.tsv
Git blob: 199cf46f2b2b4b5e5b00644b53271cb3de2b02f1
SHA-256: 72d7f11da178f9bebb85cc75ee0df1ecccad796a0a0763d91a6ac696986f7b1f
rows: 159

supported-claims.tsv
Git blob: 447ce726c02b888ea929cbff1451fd0a01800207
SHA-256: 0f4443830510cc45fc24190d78135276e52488f22565275965c47c804153786e
rows: 16

candidate-claims.tsv
Git blob: 9da81d8fae8184124d06a2a50a19b0b3d83614fc
SHA-256: 9a375b6a9ee5ac3a5b5963743719f6c2b3fd844e30c1ca3c3833078e2247e122
rows: 112

claim-authorities.tsv
Git blob: 71da4dd8713a78a6afd2c500a5ed00fdd5acc768
SHA-256: ecec76cb09d6968c758d4c1b9bbfd63cbdfa5bb9490cae2760278da545ff5f1c
rows: 23

claim-locations.tsv
Git blob: 40f264c23b4bd465b358a8dc322d01095496bade
SHA-256: 44b64c548a1e004500ffbdcc2210eac50a64a252058c056ac9aefb8cf0f07da3
rows: 399

safety-exceptions.tsv
Git blob: aa3cbf1312d382fb3c4cdc39653665200c465d80
SHA-256: 853a65e4aa0d10fbda11310cfffe8d62f739e9c9c9899875698154b96375ba49
rows: 49

safety-patterns.tsv
Git blob: 41293cbf7ec401c78c7822a877d55116609332de
SHA-256: 5253b9b0b7869deb6e37b133c300006d9ba5fa7204fad855a55e54c375a8dcc3
rows: 11
```

rightsは全609 rowsでMIT、redistribution authority
`first-party-approved`、PII／customer／production dataは全て`no`である。
provenanceはfirst-party 324、project-authored synthetic 238、
accepted synthetic evidence 47である。

material claimsはsupported 16、candidate 112、hypothesis 12、
not-implemented 11、open 8である。test-only SQLite resultをSQLite一般、
production、Spannerへ一般化しない。

## Technical and Reader Evidence

```text
paired-inventory static review: ACCEPTED
successor static verifier:      ACCEPTED
successor 1+31:                 PENDING
full SQLite runtime:            PENDING
run self-test 1+19:             PENDING
session self-test 1+6:          PENDING
implementation review:          PENDING
formal EN cold reader:          NOT STARTED
formal JA cold reader:          NOT STARTED
```

preliminary implementation reviewと英日reader preflightはHigh 0、Medium 0、Low 0
だったが、上記formal terminal evidenceを代替しない。

## Owner Decision

次の全項目をowner自身が確認した後だけdecisionを記入する。

- [ ] paired inventoryの両file、blobs、digests、counts、joinを確認した;
- [ ] exact profile revision、blob、digestを確認した;
- [ ] 609-row rights／data inventoryを確認した;
- [ ] material claimsとclaim ceilingを確認した;
- [ ] safety exceptionsを確認した;
- [ ] exact candidate tree、inventory、diffsを確認した;
- [ ] technical／formal reader evidenceが全てterminal acceptedである;
- [ ] decision-time live remoteがreviewed baselineと一致する;
- [ ] 許可範囲がcopy-only local preparationとlocal commitだけだと理解した;
- [ ] public pushにはlocal-commit review後の別許可が必要だと理解した。

```text
owner:

decision UTC:

exact final private record revision:

decision:
APPROVED / REJECTED / NOT STARTED

authorization scope:
copy-only sibling local preparation and local commit only

public push authorization:
NO

notes:
```

## Correction — Profile Binding Stale after Self-test Corrections

上記draftのprofile revision／blob／SHA-256は、paired-inventory Correction直後の
`ba57cf6`を正しく記録していた。その後、fresh 1+31がself-test harness defectsを
検出し、control lock、profile、verifierをfail-closedで更新した。したがって旧profile
bindingをcurrent owner decisionへ使用してはならない。

requirementsとpaired exact inventoryは引き続き
`ba57cf671f9abdcc0053d97d508b76932438c9e0`の同一bytesである。latest executable
Correctionを含むprovisional profile bindingは次である。

```text
provisional executable/profile revision:
3512d08b14b31902140199e5706a988a81e325b0

profile Git blob:
426ee23650146e7db9b7d5ddb6974eaf8ad82cff

profile SHA-256:
1977edabaa959eecf53ea2cac5bb78a78d6f404a573ab3147672d6050d54c68f

control-lock Git blob:
6e24d6f451b38c291819f7524f37f685115ee2a7

control-lock SHA-256:
f46ef71d4457202add7e5bcb39af450994ed8966312f5b8494175a2d74a1674f
```

`provisional`はtechnical gateが進行中であることを示す。fresh 1+31と残るdynamic
gatesがterminalになった後、final record revisionからprofile bytesが同一であることを
再確認し、本draftのCurrent State、Technical and Reader Evidence、owner checklist
bindingを最終追記する。それまではowner reviewを開始せず、旧
`ACCEPTED_DRAFT`を提示可能状態と解釈しない。

```text
current draft disposition:
STALE_PENDING_TECHNICAL_FINAL

owner review:
NOT STARTED

local preparation:
NOT AUTHORIZED

public push:
NOT AUTHORIZED
```

## Correction — Technical-final Owner Presentation

全technical gatesと三formal reviewsがterminal GREENになった。current owner
presentationは次のexact recordへbindingする。

```text
technical and formal review record:
02fc2f1227ead754da73029f798103aa2bdaab61

requirements / paired-inventory revision:
ba57cf671f9abdcc0053d97d508b76932438c9e0

executable / profile revision:
3512d08b14b31902140199e5706a988a81e325b0

profile Git blob / SHA-256:
426ee23650146e7db9b7d5ddb6974eaf8ad82cff
1977edabaa959eecf53ea2cac5bb78a78d6f404a573ab3147672d6050d54c68f

control-lock Git blob / SHA-256:
6e24d6f451b38c291819f7524f37f685115ee2a7
f46ef71d4457202add7e5bcb39af450994ed8966312f5b8494175a2d74a1674f

candidate Git tree:
8643ea8ba5d42e306375edcc65a665dba3369687

canonical inventory SHA-256:
b6710248c1067dbcbffa56710927025fc686612ffd5c2985bcc4b8b7e2ff0b52

files / mode-644 / mode-755 / bytes:
609 / 346 / 263 / 3320752
```

profile／control-lockは`3512d08`からtechnical evidence／formal review recordまで
不変である。paired inventory、rights、claims、safety artifactsのblobs／digests／
countsは上記historical sectionsに記録した値から不変である。

current evidence stateは次である。

```text
successor static verifier:      ACCEPTED
positive baseline + 31 mutants: ACCEPTED
fresh full SQLite runtime:      ACCEPTED
run self-test 1 + 19:           ACCEPTED
session self-test 1 + 6:        ACCEPTED
implementation review:          ACCEPTED
formal EN cold reader:          PUBLIC_REVIEWER_V3_EN_ACCEPTED
formal JA cold reader:          PUBLIC_REVIEWER_V3_JA_ACCEPTED

formal review findings:
High 0 / Medium 0 / Low 0
```

ownerへ提示するartifact summaryは次である。

```text
paired inventory:
609-row manifest / 609-row source lock / exact first-three-field join

rights / data:
609 rows / MIT / first-party-approved / PII, customer, production all no

material claims:
159 claims / 399 locations
16 supported / 112 candidate / 12 hypothesis / 11 not-implemented / 8 open

safety:
49 exact exceptions / 11 exact patterns / no unbound sensitive material

scope:
exact test-only SQLite tuple only
SQLite product / production / Spanner not certified
Spanner UNTESTED
candidate contracts, not stable specification
```

live public mainは`2026-07-30T01:40:08+09:00`に再取得し、expected
`6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec`と一致した。public localは
`13428b5be3a6774bf49e9222f5c5deaf1dee41fa`、cleanのままである。owner decision
直前にも再確認し、drift時はapprovalを使用しない。

このCorrectionによりdraftはownerへ提示可能になったが、owner decision自体はまだ
空である。

```text
current draft disposition:
READY_FOR_OWNER_REVIEW

owner review:
NOT STARTED

requested authorization:
copy-only sibling local preparation and local commit only

local preparation:
NOT AUTHORIZED

public push:
NOT AUTHORIZED
```

ownerは上記bindingと既存Owner Decision checklistを確認し、承認する場合もpublic push
authorizationを`NO`のままにする。
