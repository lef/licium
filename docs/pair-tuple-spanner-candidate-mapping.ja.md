---
Type: DESIGN
Updated: 2026-07-17T12:38:00+09:00
Status: draft
Tags: licium, pair, tuple, spanner, backend, pt4, unverified
Description: PT4のPair／TupleをSpannerのdocumented capabilitiesへ対応づける未検証candidate mapping。実Spanner実行またはadapter conformanceではない。
---

# Pair／Tuple Spanner Candidate Mapping

English version: [Pair/Tuple Spanner Candidate Mapping](pair-tuple-spanner-candidate-mapping.en.md)

## Status

本文書は`unverified candidate mapping`である。Spanner instance、emulator、client library、DDL validation、query planner、contention、latency、mutation limits、multi-region behaviorを実行していない。

公式文書が説明するcapabilityとcandidate physical schemaを比較するだけであり、「Licium contractがSpannerへmapできた」「SQLiteとSpannerがbehaviorally interchangeable」「production scaleでhotspotがない」とは主張しない。これらを更新できるのはactual Spanner adapter conformanceだけである。

## Common Semantic Boundary

Pair／Tupleのどちらでも、次はSpannerへ委譲しない。

- Entity、Assertion、Attestation、Grant、Context、Rootの意味。
- exact replayとcollisionの区別。
- targeted retractionのtarget。
- contradictionをvalid dataとして保持する規則。
- immutable Rootとmutable Current refの区別。

Spannerのread-write transactionは、expected Currentを読みnew Rootへconditional publicationするcandidate transaction boundaryである。immutable objectsの投入はpublication前に冪等化できる。Root固定readはstrong／read-only transaction候補だが、Spanner timestampをLicium Root IDと同一視しない。

## Pair Candidate

### Primary key

```text
PairRecord(
    scope_shard,
    subject_prefix,
    record_key,
    value_bytes
)
PRIMARY KEY(scope_shard, subject_prefix, record_key)
```

`record_key`は同じIDへ複数Valuesを保持するためのstorage-only discriminatorであり、semantic occurrence IDではない。canonical Pair `(ID, Value)`をSpanner rowへ置くと、unique primary keyのためにshard／prefix／record keyが物理的に増える。したがってSpanner rowが二columnsでないことをPair semantic modelの反証または証明に使わない。

### Secondary indexes

```text
PairByPredicate(predicate_shard, predicate, subject, record_key)
PairByObject(object_shard, object, predicate, subject, record_key)
PairBySource(source_shard, source, record_key)
PairByGrant(grant_shard, grant_id, field, record_key)
```

subject lookupはprimary prefix scan candidateである。predicate、reverse object、source、Grant accessにはValue decode後にderived index writesが必要になる。PT4 SQLite fixtureでPairは41 derived recordsを持ったが、この数をSpanner mutation countへ外挿しない。

### Hotspot risk

monotonic timestampをprimary key先頭へ置かない。`scope_shard`／hashed subject prefixはwrite distribution候補だが、shard count、hash、region configurationは未決定である。単一`Current(scope)` rowはpublicationの意図的contention pointになり得る。

## Tuple Candidate

### Primary key

```text
AssertionState(
    scope_shard,
    subject,
    predicate,
    value_tag,
    value_key,
    source,
    added,
    payload
)
PRIMARY KEY(scope_shard, subject, predicate, value_tag, value_key, source, added)
```

Tuple fieldsはtop-levelで、subject prefix readとpredicate validationを直接行える。`value_key`はpayloadのstorage discriminator candidateであり、canonical bytesまたはhash algorithmを決めない。

### Secondary indexes

```text
AssertionByPredicate(predicate_shard, predicate, subject, value_key, source, added)
AssertionByObject(object_shard, value_key, predicate, subject, source, added)
AssertionBySource(source_shard, source, predicate, value_key, added)
GrantById(grant_shard, grant_id, field)
```

Tupleもreverse、source、Grant queriesのためsecondary index writesを必要とする。PT4 SQLite fixtureでは57 logical index recordsだったが、Spannerのactual index storage、write amplification、optimizer behaviorを示さない。

### Hotspot risk

subjectまたはscopeを先頭にするlocalityは一subject／scopeへの集中writeをhotspotにし得る。hash prefixは分散候補だが、subject prefix scanを複数shardsへfan-outさせるtrade-offがある。time／UUIDv7を無条件にfirst keyへ置かない。

## Transaction Boundary

candidate boundariesは両modelで同じである。

1. immutable primary recordsとderived indexesをinsertする。
2. exact existing bytesならeffect-idempotent、same key／different bytesならcollisionとする。
3. read-write transactionで`Current(scope)`を読み、expected Root一致時だけnew Rootへ更新する。
4. stale expectedはactual Currentを返し、loser objectsを削除しない。
5. Root固定の複数readはconsistent read-only transaction候補とする。

transaction capabilityはsemantic atomの勝者を決めない。Pair／Tuple双方が同じnarrow publication pointを持つ。

## PT4 Judgment Boundary

Pairはprimary distribution primitiveを二field KVSとして保てるが、Spanner candidateではsubject／predicate／object／source accessのderived schemaが明示的に必要になる。Tupleはsemantic fieldsをprimary rowへ出せるが、generic KVS transportとreverse／source indexesを避けられない。

このdocument-only mappingからPair／Tuple winnerを選ばない。PT5ではSQLite executable evidenceを主に使い、本文書は「明白なcapability incompatibilityが公式文書上見つからなかった」という弱いnegative evidenceに限定する。

## References

- [PT4 Experiment Plan](../model/PLAN-PAIR-TUPLE-EPOCH.md)
- [PT4 Acceptance](../model/ACCEPTANCE-PAIR-TUPLE.md)
- [Spanner schema overview](https://docs.cloud.google.com/spanner/docs/schema-and-data-model)
- [Spanner schema design best practices](https://docs.cloud.google.com/spanner/docs/schema-design)
- [Spanner transactions](https://docs.cloud.google.com/spanner/docs/transactions)
- [Spanner reads](https://docs.cloud.google.com/spanner/docs/reads)
- [Spanner SQL best practices](https://docs.cloud.google.com/spanner/docs/sql-best-practices)
