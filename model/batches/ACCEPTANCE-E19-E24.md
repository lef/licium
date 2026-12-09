---
Type: ACCEPTANCE
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, acceptance, tdd, e19, e20, e21, e22, e23, e24, distributed
Description: E19–E24のfixture実装前に、representation-given identity、monotone tombstone、finite merge paths、View selection、shared Root、uniqueness境界、逐語expected output、negative identity、回帰を固定するAcceptance契約。
---

# E19–E24 Acceptance Contract

## Recording Rule

本契約と`model/experiments/e19-*`から`e24-*`のexpected TSVはsource、manifest、evaluator、self-testより先に固定する。以後はappend-onlyとし、誤りはtimestamp付きCorrectionで追記する。実出力をexpectedへ黙って合わせない。

## Claim Boundary

このbatchが比較するのは、delivery identityとoptional occurrence identityを既に持つ表現のcapacityである。

```text
same delivery label + same payload
    replayとしてnormalize可能

different delivery/occurrence labels + same (ID, Value)
    independent occurrenceとして保持可能
```

この区別はbytesから導出されない。delivery ID、occurrence tag、Root handleのminting、collision resistance、trustを検証しない。static SQL pathは実network、実sequence、一般ACI proofではない。

## Harness Contract

既存`model/run-experiments.sh`を、experiments rootだけでなく単一experiment directoryもtargetにできるよう、fixture前にbehavior-preserving refactorする。既存132 evaluationsとerror identityを変えない。

- 共通`schema.sql`の`pairs`をsourceが再定義しない。
- multi-pathは一evaluator内のpath labelとしてfoldする。
- 全outputに明示的sort keyを置く。
- main manifest additionsは22 rowsに固定する。

```text
E19 4
E20 4
E21 4
E22 3
E23 3
E24 4
subtotal 22
old 132 + new 22 = 154
```

Negative controlsは8 identities、6 outer scriptsとする。E21とE22のouter scriptsが各二つのinner mismatchを検査する。

## TDD Gates

各Eについて次を満たす。

1. expected TSVは本contract commitで先に存在する。
2. source、manifest、target testを追加し、evaluator不在でREDを実行・commitする。
3. REDはmissing evaluatorによるinner status 2、outer status 1である。
4. expectedを変えず最小evaluatorでGREENにする。
5. GREEN後にnegative evaluatorとself-testを追加し、固有markerとinner status 1を確認する。
6. REFACTORまたは変更不要理由を記録し、targeted testをgreenに保つ。
7. command、status、actual、失敗、commit ID、判断をTDD LedgerとWORKLOGへappendする。

## E19 Acceptance — Delivery Replay Versus Independent Occurrence

### Fixture Constraints

- `case-replay`: `delivery-a/occ-a/x/y`を二receipt、`delivery-b/occ-b/x/y`を一receipt。
- `case-collision`: 同じ`delivery-c`に異なる二payload label。
- payload labelはopaque comparison tokenであり、hashまたはcanonical bytesではない。
- same occurrence tag + same bytesのintentional reuseとcollisionは観測不能と注記する。

### Expected Relations

`delivery-normalization`、sort=`case_id,delivery_id`:

```text
case-replay<TAB>delivery-a<TAB>2<TAB>1<TAB>replay-normalized
case-replay<TAB>delivery-b<TAB>1<TAB>1<TAB>distinct-delivery
```

`occurrences`、sort=`case_id,occurrence_id`:

```text
case-replay<TAB>occ-a<TAB>x<TAB>y
case-replay<TAB>occ-b<TAB>x<TAB>y
```

`semantic-set`、sort=`case_id,id,value`:

```text
case-replay<TAB>x<TAB>y
```

`collision-diagnostics`、sort=`case_id,delivery_id`:

```text
case-collision<TAB>delivery-c<TAB>collision<TAB>2
```

Negative identity:

```text
label:  e19-negative-bytes-only-collapse
target: occurrence outputを(id,value)だけでcollapse
marker: not ok e19-negative-bytes-only-collapse (output mismatch)
inner:  1
```

## E20 Acceptance — Finite Merge Algebra With Preservation

### Fixture Constraints

- A/B/Cにdelivery、add occurrence、retract-target rowsを分配する。
- `occ-a`と`occ-b`は同じ`x:y`を持つ独立occurrence。
- `occ-a`へのretractionはadditive rowで、row deletionにしない。
- 6 permutations × left/right grouping = 12 paths。
- `merge(A,A)`、`merge(B,B)`、`merge(C,C)` = 3 paths。
- correct evaluatorは15 pathsを内部foldし、reference normalized stateとの差を数える。

### Expected Relations

`path-mismatches`、sort=`path`:

```text
abc-left<TAB>0
abc-right<TAB>0
acb-left<TAB>0
acb-right<TAB>0
bac-left<TAB>0
bac-right<TAB>0
bca-left<TAB>0
bca-right<TAB>0
cab-left<TAB>0
cab-right<TAB>0
cba-left<TAB>0
cba-right<TAB>0
idempotent-a<TAB>0
idempotent-b<TAB>0
idempotent-c<TAB>0
```

`normalized-state`、sort=`kind,occurrence_id`:

```text
add<TAB>occ-a<TAB>x<TAB>y
add<TAB>occ-b<TAB>x<TAB>y
retract<TAB>occ-a<TAB>x<TAB>y
```

`active-occurrences`、sort=`occurrence_id`:

```text
occ-b<TAB>x<TAB>y
```

`preservation-counts`、sort=`measure`:

```text
distinct-occurrences<TAB>2
retraction-targets<TAB>1
semantic-pairs<TAB>1
```

Negative identity:

```text
label:  e20-negative-bytes-only-merge
target: order-independentだが(id,value)でoccurrenceをcollapseするmerge
marker: not ok e20-negative-bytes-only-merge (output mismatch)
inner:  1
```

## E21 Acceptance — Pending Targeted Retraction

### Fixture Constraints

- pathは`add-first`、`retract-first`、`duplicate-retract`。
- 全pathに`occ-old: x:y`と独立`occ-new: x:y`が最終的に届く。
- `retract-first`では対象add未到着の時点で`retract(occ-old)`を保持する。
- duplicate pathは同じretractionを二receipt持つが一targetへnormalizeする。

### Expected Relations

`retained-occurrences`、sort=`path,occurrence_id`:

```text
add-first<TAB>occ-new<TAB>x<TAB>y<TAB>active
add-first<TAB>occ-old<TAB>x<TAB>y<TAB>inactive
duplicate-retract<TAB>occ-new<TAB>x<TAB>y<TAB>active
duplicate-retract<TAB>occ-old<TAB>x<TAB>y<TAB>inactive
retract-first<TAB>occ-new<TAB>x<TAB>y<TAB>active
retract-first<TAB>occ-old<TAB>x<TAB>y<TAB>inactive
```

`retraction-normalization`、sort=`path,target`:

```text
add-first<TAB>occ-old<TAB>1<TAB>1
duplicate-retract<TAB>occ-old<TAB>2<TAB>1
retract-first<TAB>occ-old<TAB>1<TAB>1
```

`active-occurrences`、sort=`path,occurrence_id`:

```text
add-first<TAB>occ-new<TAB>x<TAB>y
duplicate-retract<TAB>occ-new<TAB>x<TAB>y
retract-first<TAB>occ-new<TAB>x<TAB>y
```

`order-equivalence`、sort=`path`:

```text
add-first<TAB>1<TAB>occ-new
duplicate-retract<TAB>1<TAB>occ-new
retract-first<TAB>1<TAB>occ-new
```

Negative identities:

```text
label:  e21-negative-pair-wide-retract
marker: not ok e21-negative-pair-wide-retract (output mismatch)
inner:  1

label:  e21-negative-add-must-precede-retract
marker: not ok e21-negative-add-must-precede-retract (output mismatch)
inner:  1
```

## E22 Acceptance — Contradictory Attributes as View Inputs

### Fixture Constraints

- `occ-sales/authority-a/alice/department:sales`。
- `occ-engineering/authority-b/alice/department:engineering`。
- Profile predicatesはauthority signalだけを読み、Value bytesを読まない。
- `profile-require-single`は両authorityをdomainに含める。
- ambiguityはcandidate countから導出する。

### Expected Relations

`repository-associations`、sort=`id,occurrence_id`:

```text
alice<TAB>occ-engineering<TAB>authority-b<TAB>department:engineering
alice<TAB>occ-sales<TAB>authority-a<TAB>department:sales
```

`selected-values`、sort=`profile,id,value`:

```text
profile-engineering<TAB>alice<TAB>department:engineering
profile-sales<TAB>alice<TAB>department:sales
```

`diagnostics`、sort=`profile,id`:

```text
profile-require-single<TAB>alice<TAB>ambiguous<TAB>2
```

Negative identity:

```text
label:  e22-negative-storage-lww
target: storageで一associationを捨て、片方Profileのselectionを失う
marker: not ok e22-negative-storage-lww (output mismatch)
inner:  1
```

## E23 Acceptance — Shared-root Frontier Normalization

### Fixture Constraints

- `ra`と`rb`は`r0`のchildren、`rm`は`ra`と`rb`のchild。
- `rm`は両replicaが同じdeliveryから受け取るshared opaque handle。
- independent merge-root creation、content-derived handle、agreement mechanismは対象外。
- `a-replay`と`b-replay`は`rm` receiptを二回含む。

### Expected Relations

`frontier-by-observation`、sort=`observation,root`:

```text
a-after-merge<TAB>rm
a-local<TAB>ra
a-replay<TAB>rm
b-after-merge<TAB>rm
b-local<TAB>rb
b-replay<TAB>rm
```

`ancestor-reduction`、sort=`observation,root`:

```text
a-after-merge<TAB>r0<TAB>ancestor
a-after-merge<TAB>ra<TAB>ancestor
a-after-merge<TAB>rb<TAB>ancestor
a-after-merge<TAB>rm<TAB>frontier
b-after-merge<TAB>r0<TAB>ancestor
b-after-merge<TAB>ra<TAB>ancestor
b-after-merge<TAB>rb<TAB>ancestor
b-after-merge<TAB>rm<TAB>frontier
```

`receipt-normalization`、sort=`observation`:

```text
a-after-merge<TAB>4<TAB>4<TAB>1
a-local<TAB>2<TAB>2<TAB>1
a-replay<TAB>5<TAB>4<TAB>1
b-after-merge<TAB>4<TAB>4<TAB>1
b-local<TAB>2<TAB>2<TAB>1
b-replay<TAB>5<TAB>4<TAB>1
```

Negative identity:

```text
label:  e23-negative-naive-head-append
target: ancestor reductionをせずra/rb/rmを全てHeadとして返す
marker: not ok e23-negative-naive-head-append (output mismatch)
inner:  1
```

## E24 Acceptance — Single-owner Enrollment Boundary

### Fixture Constraints

- `id-a`と`id-b`が同じopaque Value `login:shared@example.test`を持つ。
- 別relationの`unique_scope=scope-login`がsingle-owner invariantを宣言する。
- evaluatorは`login:` prefixまたはemail syntaxを判定に使わない。
- repository unionは両associationを保持する。

### Expected Relations

`merged-associations`、sort=`id,value`:

```text
id-a<TAB>login:shared@example.test
id-b<TAB>login:shared@example.test
```

`owner-candidates`、sort=`scope,value,id`:

```text
scope-login<TAB>login:shared@example.test<TAB>id-a
scope-login<TAB>login:shared@example.test<TAB>id-b
```

`uniqueness-diagnostics`、sort=`scope,value`:

```text
scope-login<TAB>login:shared@example.test<TAB>2<TAB>uniqueness-conflict
```

`safe-owner`:

```text
```

Negative identity:

```text
label:  e24-negative-arbitrary-owner
target: conflict時にMIN(id)をsafe ownerとして返す
marker: not ok e24-negative-arbitrary-owner (output mismatch)
inner:  1
```

## Selection Exclusion and Static Gates

E22 department ValueとE24 login Valueは正規outputであり、secret sentinelではない。本batchは新しいmust-not-leak Valueを導入しないため、E4 Selection Exclusionの新規falsifiable caseを主張しない。既存E4 self-testを回帰する。

- semantic `rowid`を使わない。
- 全evaluatorに明示的`ORDER BY`を置く。empty outputもqueryに`ORDER BY`を持つ。
- annotation定数をGREEN evidenceに使わない。
- Python、Perl、Ruby、Node、Rustを実行しない。
- runtime temporary以外のgenerated artifactを残さない。

## Regression Gates

```text
main runner: 154 evaluations passed
legacy: 3 cases passed
pre-E19 standalone self-test scripts: 14 passed
state-contract suite: 4 checks passed
new negative identities: 7 detected by 6 outer scripts
CS-MD: 0 MUST errors
git diff --check: clean
```

pre-E19 standalone 14はE1–E15の13 scriptsとE18 self-testである。state-contract suiteもE18 self-testを含むため、実行check数とunique script数を混同しない。

## Completion Evidence

- PLAN draft、independent plan review、Revision Record、Acceptance、Acceptance review、expected-output reviewがfixtureより前のGit commitsにある。
- 各EのRED、GREEN、negative、REFACTORがsquashされず到達可能。
- TDD LedgerとWORKLOGが全command、status、actual、failure、commit ID、supported／unsupportedを持つ。
- fresh Opus processがmain count、全expected TSV、negative mechanisms、layer boundaryを独立再確認する。
- RESULTS、日英design results、Completion Snapshot、Exit Auditがある。
- public repository operationを行わない。

## References

- [E19–E24 Plan](PLAN-E19-E24.md)
- [Independent Plan Review](reviews/e19-e24-plan-review.md)
- [Distributed Attribute／Relation Repository](../docs/distributed-attribute-repository.ja.md)
- [E16–E18 Exit Audit](EXIT-AUDIT-E16-E18.md)

## Correction 1 — 2026-07-16T10:30:00+09:00 — Acceptance review findings

Authoritative review: [E19–E24 Acceptance Review](reviews/e19-e24-acceptance-review.md)、commit `417a34e8`。Verdictは`VALID AFTER CHANGES`。元のexpected rowsにbyte誤りはなかったが、F-1／F-2と三LOW clarificationを全て採用する。

### C1.1 E23 receipt multiset and columns

`receipt-normalization`の三numeric columnsは順に`receipt_count | distinct_root_count | frontier_size`である。normative receipt multisetを次に固定する。

```text
a-local:       a-r0=r0, a-ra=ra
a-after-merge: a-r0=r0, a-ra=ra, a-rb=rb, a-rm=rm
a-replay:      a-r0=r0, a-ra=ra, a-rb=rb, a-rm-1=rm, a-rm-2=rm
b-local:       b-r0=r0, b-rb=rb
b-after-merge: b-r0=r0, b-rb=rb, b-ra=ra, b-rm=rm
b-replay:      b-r0=r0, b-rb=rb, b-ra=ra, b-rm-1=rm, b-rm-2=rm
```

したがって既存expectedの2/4/5 receipt counts、2/4/4 distinct roots、frontier size 1は変更しない。Rootをparent pointerで知ることとreceiptとして受信することを混同しない。

### C1.2 E22 authority-keyed selection is now falsifiable

元の`profile-sales`／`profile-engineering` expected rowsはこのCorrectionでsupersededとする。association rowsは変更しない。normative Profile mappingをValue bytesと無関係なopaque labelsへ変更する。

```text
profile-one -> authority-b -> department:engineering
profile-two -> authority-a -> department:sales
profile-require-single -> authority-a + authority-b -> ambiguous
```

Normative `selected-values` rows:

```text
profile-one<TAB>alice<TAB>department:engineering
profile-two<TAB>alice<TAB>department:sales
```

Value substringまたはProfile suffixで選ぶbroken evaluatorはこのrowsを生成できない。既存storage-LWW controlに加えて次を固定する。

```text
label:  e22-negative-value-keyed-selection
target: authority mappingを読まずProfile labelとValue bytesから選択する
marker: not ok e22-negative-value-keyed-selection (output mismatch)
inner:  1
```

E22 outer scriptが二controlsを検査するため、batch totalは8 negative identities in 6 outer scriptsへ訂正する。main 22／total 154は不変。

### C1.3 Relation scopes and PLAN divergence

- E19 `delivery-normalization`、`occurrences`、`semantic-set`は`case-replay`だけをdomainとする。`collision-diagnostics`は`case-collision`だけをdomainとする。
- PLANの三receipt storyをAcceptanceで二receiptへ単純化したのは意図的である。E19はcross-replica receipt countではなく、同じdeliveryのduplicate receiptとdistinct deliveryの表現差を検査する。
- E22 `selected-values`はsingleton Profiles `profile-one/two`だけをdomainとし、`diagnostics`は`profile-require-single`だけをdomainとする。
- E23 `ancestor-reduction`は`a-after-merge`と`b-after-merge`だけをdomainとする。local/replay observationsは`frontier-by-observation`と`receipt-normalization`で評価する。

### C1.4 Corrected regression count

```text
new negative identities: 8 detected by 6 outer scripts
```

他のAcceptance、22 expected files、154 main count、E20 15 paths、E21 two controlsは変更しない。
