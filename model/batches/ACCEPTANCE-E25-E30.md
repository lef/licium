---
Type: SPEC
Updated: 2026-07-16T17:20:00+09:00
Status: draft
Tags: licium, model, acceptance, e25, e26, e27, e28, e29, e30
Description: E25–E30 source実装前にfixture constraints、24 expected relations、11 negative identities、review gatesを固定するappend-only contract。
---

# E25–E30 Acceptance Contract

## Recording rule

本fileと24 expected TSVはsource、manifest、evaluator、self-testより先に固定する。以後はappend-onlyとし、誤りはtimestamp付きCorrectionで残す。actual outputへexpectedを黙って合わせない。

## Batch contract

```text
main additions: E25 4 + E26 5 + E27 3 + E28 4 + E29 4 + E30 4 = 24
pre-batch main: 154
expected main total: 178
negative identities: 11 in 6 outer scripts
```

全expectedは`LC_ALL=C`、明示的sort keysで比較する。`-`はこのTSVでnullable typed columnsを可視化するfixture placeholderであり、Core Valueまたはwire encodingではない。

GREENのうちE26 set union、E27 fixture-given equality、E29 trace order、E30 physical indirectionはDemonstration／true-by-constructionである。falsifiable weightはnon-empty preservation relationsと11 negative controlsに置く。

## Result envelope restrictions

`Result.detail_key`に置けるのはopaque object ID、occurrence ID、Root IDだけである。bare `(id,value)` tupleをscalarへencodeして置かない。bare missing memberはtyped `Diagnostic.id,value`で表す。本batchのE30 missing memberはoccurrenceなので`Diagnostic.occurrence_id`を使う。

E28の`object-a2`は`[RK] Object`であり、`encoding-v2`を保持する別immutable objectである。単なるphysical repackは`[PO] StoredObject`だけを変え、Kernel Objectを増やさない。本fixtureはrepackをmodel化しない。

Root labelsはexperimentごとにprefixを付け、E26=`e26-*`、E27=`e27-*`、E29=`e29-*`とする。

## E25 Acceptance — Conditional Semantic Identity

Fixture constraints:

- bare storage rows `storage-locale-a/b`は同じ`alice/locale:ja`。
- occurrences `occ-a/occ-b`は同じ`alice/role:operator`。
- `retract(occ-a)`。
- Root `e25-r1` inventoryはbare一tuple、occurrences二件、retract一件。

`normalized-bare`、sort=`id,value`:

```text
alice<TAB>locale:ja
```

`retained-occurrences`、sort=`occurrence_id`:

```text
occ-a<TAB>alice<TAB>role:operator<TAB>inactive
occ-b<TAB>alice<TAB>role:operator<TAB>active
```

`root-inventory`、sort=`kind,occurrence_id,id,value`:

```text
e25-r1<TAB>bare<TAB>-<TAB>alice<TAB>locale:ja
e25-r1<TAB>occurrence<TAB>occ-a<TAB>alice<TAB>role:operator
e25-r1<TAB>occurrence<TAB>occ-b<TAB>alice<TAB>role:operator
e25-r1<TAB>retract<TAB>occ-a<TAB>-<TAB>-
```

`preservation-counts`、sort=`measure`:

```text
active-occurrences<TAB>1
normalized-bare<TAB>1
root-bare<TAB>1
root-occurrences<TAB>2
root-retractions<TAB>1
semantic-bare-pairs<TAB>1
storage-bare-rows<TAB>2
stored-occurrences<TAB>2
```

Negative: `e25-negative-storage-id-as-occurrence`、inner 1、marker `not ok e25-negative-storage-id-as-occurrence (output mismatch)`。

## E26 Acceptance — Merge-DAG Materialization

Fixture constraints:

```text
e26-r0: bare alice/locale:ja
e26-ra parent e26-r0: occurrence occ-a alice/role:operator
e26-rb parent e26-r0: occurrence occ-b alice/role:operator
e26-rm parents e26-ra,e26-rb: retract occ-a
```

full manifestは上記ancestor-fact closure、deltaは各Rootのlocal additionsからresolveする。両expectedはこのtextから独立にderiveする。

`resolved-facts`、sort=`layout,kind,occurrence_id,id,value`:

```text
delta<TAB>bare<TAB>-<TAB>alice<TAB>locale:ja
delta<TAB>occurrence<TAB>occ-a<TAB>alice<TAB>role:operator
delta<TAB>occurrence<TAB>occ-b<TAB>alice<TAB>role:operator
delta<TAB>retract<TAB>occ-a<TAB>-<TAB>-
full<TAB>bare<TAB>-<TAB>alice<TAB>locale:ja
full<TAB>occurrence<TAB>occ-a<TAB>alice<TAB>role:operator
full<TAB>occurrence<TAB>occ-b<TAB>alice<TAB>role:operator
full<TAB>retract<TAB>occ-a<TAB>-<TAB>-
```

`layout-difference`:

```text
full-vs-delta<TAB>0
```

`merge-parents`、sort=`root,parent`:

```text
e26-rm<TAB>e26-ra
e26-rm<TAB>e26-rb
```

`active-view`、sort=`layout,occurrence_id`:

```text
delta<TAB>occ-b<TAB>alice<TAB>role:operator
full<TAB>occ-b<TAB>alice<TAB>role:operator
```

`resolution-counts`、sort=`layout`:

```text
delta<TAB>4<TAB>1<TAB>2<TAB>1
full<TAB>4<TAB>1<TAB>2<TAB>1
```

numeric columns=`fact_count,bare_count,occurrence_count,retract_count`。

Negatives: `e26-negative-first-parent-only`と`e26-negative-one-level-only`、各inner 1／固有`output mismatch` marker。

## E27 Acceptance — Handle and State Equivalence

Fixture constraints:

- `e27-ra`と`e27-rb`は異なるhandles／parentsだが同じ二semantic facts。
- `e27-rc`は一fact異なる。

`state-comparison`、sort=`left_root,right_root`:

```text
e27-ra<TAB>e27-rb<TAB>0<TAB>0
e27-ra<TAB>e27-rc<TAB>0<TAB>1
```

numeric columns=`handle_equal,state_difference_count`。

`retained-roots`、sort=`root`:

```text
e27-ra
e27-rb
e27-rc
```

`provenance-counts`、sort=`root`:

```text
e27-ra<TAB>1
e27-rb<TAB>1
e27-rc<TAB>1
```

Negatives: `e27-negative-handle-is-state`、`e27-negative-state-collapse-provenance`、各inner 1／固有marker。

## E28 Acceptance — Exact Representation and Semantic Projection

Fixture constraints:

- first `object-a/encoding-v1` accepted、retry same exact representation。
- `object-a/encoding-v2`は同じsemantic Sでもsame immutable IDへのdifferent representationなのでmismatch。
- `object-a2/encoding-v2`は別`[RK] Object`としてaccepted、semantic S。
- `object-c/encoding-c`はaccepted、semantic T。

`put-results`、sort=`step`:

```text
1<TAB>object-a<TAB>accepted<TAB>-
2<TAB>object-a<TAB>already-present-same<TAB>object-a
3<TAB>object-a<TAB>id-representation-mismatch<TAB>object-a
4<TAB>object-a2<TAB>accepted<TAB>-
5<TAB>object-c<TAB>accepted<TAB>-
```

`accepted-objects`、sort=`object_id`:

```text
object-a<TAB>encoding-v1
object-a2<TAB>encoding-v2
object-c<TAB>encoding-c
```

`semantic-comparison`、sort=`left_object,right_object`:

```text
object-a<TAB>object-a2<TAB>0
object-a<TAB>object-c<TAB>1
```

`collision-diagnostics`:

```text
object-a<TAB>encoding-v1<TAB>encoding-v2<TAB>id-representation-mismatch
```

Negatives: `e28-negative-representation-lww`、`e28-negative-semantic-storage-collapse`。

## E29 Acceptance — Publication Result Classification

`publication-results`、sort=`trace,step`:

```text
a-first<TAB>1<TAB>a<TAB>e29-ra<TAB>published<TAB>e29-ra
a-first<TAB>2<TAB>b<TAB>e29-rb<TAB>stale-expected<TAB>e29-ra
a-first<TAB>3<TAB>a<TAB>e29-ra<TAB>stale-expected<TAB>e29-ra
a-first<TAB>4<TAB>b<TAB>e29-rb<TAB>stale-expected<TAB>e29-ra
b-first<TAB>1<TAB>b<TAB>e29-rb<TAB>published<TAB>e29-rb
b-first<TAB>2<TAB>a<TAB>e29-ra<TAB>stale-expected<TAB>e29-rb
b-first<TAB>3<TAB>b<TAB>e29-rb<TAB>stale-expected<TAB>e29-rb
b-first<TAB>4<TAB>a<TAB>e29-ra<TAB>stale-expected<TAB>e29-rb
```

`final-current`:

```text
a-first<TAB>scope-main<TAB>e29-ra
b-first<TAB>scope-main<TAB>e29-rb
```

`retained-roots`、sort=`trace,root`:

```text
a-first<TAB>e29-r0
a-first<TAB>e29-ra
a-first<TAB>e29-rb
b-first<TAB>e29-r0
b-first<TAB>e29-ra
b-first<TAB>e29-rb
```

`transition-counts`:

```text
a-first<TAB>1<TAB>3
b-first<TAB>1<TAB>3
```

numeric columns=`published_count,stale_count`。Negatives: `e29-negative-unconditional-lww`、`e29-negative-winner-only-storage`。

## E30 Acceptance — Layout Completeness

Required inventory for all cases:

```text
bare alice/locale:ja
occurrence occ-a alice/role:operator
occurrence occ-b alice/role:operator
```

`resolution-results`、sort=`case_id`:

```text
corrupt-packed<TAB>unavailable<TAB>3<TAB>2<TAB>1
normalized<TAB>complete<TAB>3<TAB>3<TAB>0
packed<TAB>complete<TAB>3<TAB>3<TAB>0
```

`resolved-facts`、sort=`case_id,kind,occurrence_id,id,value`:

```text
normalized<TAB>bare<TAB>-<TAB>alice<TAB>locale:ja
normalized<TAB>occurrence<TAB>occ-a<TAB>alice<TAB>role:operator
normalized<TAB>occurrence<TAB>occ-b<TAB>alice<TAB>role:operator
packed<TAB>bare<TAB>-<TAB>alice<TAB>locale:ja
packed<TAB>occurrence<TAB>occ-a<TAB>alice<TAB>role:operator
packed<TAB>occurrence<TAB>occ-b<TAB>alice<TAB>role:operator
```

`layout-difference`:

```text
normalized-vs-packed<TAB>0
```

`diagnostics`:

```text
corrupt-packed<TAB>missing-member<TAB>occurrence<TAB>occ-b<TAB>-<TAB>-
```

Negatives: `e30-negative-partial-as-complete`、`e30-negative-missing-as-empty`。

## Review and regression gates

- Acceptance reviewerは24 filesをfixture textからhand-deriveし、E26 layoutsを互いからderiveしない。
- manifest rowsは独立recountし24、main total 178と照合する。
- 11 negative identitiesはvalid SQLのinner status 1と固有markerを要求する。
- Spanner notesはcountsへ含めない。
- E4 Selection Exclusionを回帰し、本batchはmust-not-leak sentinelを追加しない。
- pre-E25 main 154、legacy 3、standalone self-tests 20、state checks 4、E19–E24 suiteを回帰する。
- CS-MD 0 MUST、Git whitespace clean、semantic `rowid`なし、全query明示的sort。

## References

- [Revised Plan](PLAN-E25-E30.md)
- [Independent Plan Review](reviews/e25-e30-plan-review.md)
- [Repository Kernel design](../docs/repository-kernel-and-backend-contract.ja.md)

## Correction 1 — 2026-07-16T23:55:00+09:00

Independent Acceptance reviewのF-A1–F-A10を全て採用する。以下はfixture実装前にこのcontractをsupersedeし、既存本文と初回expectedは履歴上のpre-review oracleとして残す。

### Global relation schemas and ordering

24 relationsのcolumnsとsort keysを次のように固定する。`count`／`*_count`／`step`／`ordinal`はinteger、他はtextである。

```text
E25 normalized-bare: id,value; sort=id,value
E25 retained-occurrences: occurrence_id,id,value,activity; sort=occurrence_id
E25 root-inventory: root,kind,occurrence_id,id,value; sort=kind,occurrence_id,id,value
E25 preservation-counts: measure,count; sort=measure
E26 resolved-facts: layout,kind,occurrence_id,id,value; sort=layout,kind,occurrence_id,id,value
E26 layout-difference: comparison,difference_count; sort=comparison
E26 merge-parents: root,parent; sort=root,parent
E26 active-view: layout,occurrence_id,id,value; sort=layout,occurrence_id
E26 resolution-counts: layout,fact_count,bare_count,occurrence_count,retract_count; sort=layout
E27 state-comparison: left_root,right_root,handle_equal,state_difference_count; sort=left_root,right_root
E27 retained-roots: root; sort=root
E27 provenance-counts: root,parent_row_count; sort=root
E28 put-results: step,object_id,result,detail_key; sort=step
E28 accepted-objects: object_id,exact_representation; sort=object_id
E28 semantic-comparison: left_object,right_object,semantic_difference_count; sort=left_object,right_object
E28 collision-diagnostics: object_id,retained_representation,presented_representation,result; sort=object_id
E29 publication-results: trace,step,writer,new_root,result,detail_root; sort=trace,step
E29 final-current: trace,scope,current_root; sort=trace
E29 retained-roots: trace,root,retained_fact_count; sort=trace,root
E29 transition-counts: trace,published_count,stale_count; sort=trace
E30 resolution-results: case_id,result,required_count,present_count,missing_count; sort=case_id
E30 resolved-facts: case_id,kind,occurrence_id,id,value; sort=case_id,kind,occurrence_id,id,value
E30 layout-difference: comparison,difference_count; sort=comparison
E30 diagnostics: case_id,code,member_kind,occurrence_id,id,value; sort=case_id,member_kind,occurrence_id,id,value
```

Root prefix ruleはE25=`e25-*`、E26=`e26-*`、E27=`e27-*`、E29=`e29-*`である。E30は`case_id`をoutputしRoot labelをoutputしない。

11 negative controlsは全てglobal gateに従い、valid SQLのinner status 1と`not ok <negative-identity> (output mismatch)`という固有markerを要求する。初回E25 markerはこの共通templateの例であり特別扱いではない。

### E27 pinned fixture and measure

- `e27-ra`と`e27-rb`は、bare `alice/locale:ja`とoccurrence `occ-a alice/role:operator`の同じ二factsを持つ。
- `e27-rc`は同じ二factsにoccurrence `occ-b alice/role:operator`を加えた三factsを持つ。
- `state_difference_count = |left EXCEPT right| + |right EXCEPT left|`。したがって`ra/rb=0`、`ra/rc=1`である。
- `e27-ra` parent `e27-pa`、`e27-rb` parent `e27-pb`、`e27-rc` parent `e27-pc`であり三parent handlesは相異なる。各比較対象Rootに`RootParent` rowが一件ある。
- `retained-roots`は比較対象`ra/rb/rc`だけを返しparent handlesを含めない。`provenance-counts`は実`RootParent` rowsをRootごとに数える。

### E28 pinned semantic projection

- `object-a/encoding-v1`と別`[RK] Object`である`object-a2/encoding-v2`は、semantic S={`bare alice/role:operator`}へprojectする。
- `object-c/encoding-c`はsemantic T={`bare alice/role:operator`, `bare alice/locale:ja`}へprojectする。
- `semantic_difference_count = |left EXCEPT right| + |right EXCEPT left|`。したがって`object-a/object-a2=0`、`object-a/object-c=1`である。

E28のsame／mismatch result分類はfixture labelsへのfinite conformance demonstrationである。判定力は二negative controlsと、拒否されたstep 3後も`object-a/encoding-v1`が保持される`accepted-objects` relationに置く。

### E29 complete fixture and fact retention

- `Current(scope-main)`の初期値は`e29-r0`。
- `e29-r0`のresolved factsはbare `alice/locale:ja`一件。`e29-ra`はそれにoccurrence `occ-a alice/role:operator`を加え、`e29-rb`はそれにoccurrence `occ-b alice/role:operator`を加える。
- 全stepの`expected_root`は`e29-r0`。writer `a`は`e29-ra`、writer `b`は`e29-rb`を提案する。
- `a-first` stepsは`a,b,a,b`、`b-first` stepsは`b,a,b,a`。これはfixture-givenな二serializationsであってscheduling／concurrencyの実測ではない。
- `retained_fact_count`はannotationでなく、保持された各Rootからresolveしたfact rowsを数える。winnerにかかわらず`r0=1`、`ra=2`、`rb=2`を返す。

このCorrectionにより`retained-roots` expectedを次へ訂正する。

```text
a-first<TAB>e29-r0<TAB>1
a-first<TAB>e29-ra<TAB>2
a-first<TAB>e29-rb<TAB>2
b-first<TAB>e29-r0<TAB>1
b-first<TAB>e29-ra<TAB>2
b-first<TAB>e29-rb<TAB>2
```

### E30 complete physical fixture

- required inventoryは既存本文のbare一件、occurrences二件である。
- `normalized`は三memberをlayout固有の三storage objectsへ直接写像する。
- `packed`はlayout固有の`pack-a`とordinals 1=bare、2=`occ-a`、3=`occ-b`の三`PackMember` rowsを介して同じ三memberを写像する。normalized側とstorage IDsを共有しない。
- `corrupt-packed`は同じrequired inventoryを持つがordinal 3の`PackMember`だけを欠く。したがってpresent 2、missing 1でmissing memberはoccurrence `occ-b`である。
- corrupt caseは二present membersをsemantic rowsとして返さず、typed diagnostic一件だけを返す。

### Review consequence

E27／E28の数値を決めるfact sets、E29のpublication premisesとfact retention、E30のindirection／corruption mechanismがfixtureより先に固定された。初回24 expected files中、E29 `retained-roots`だけをCorrection 1へ合わせて訂正する。relation file count 24、planned manifest additions 24、planned main total 178は変わらない。
