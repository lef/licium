---
Type: DESIGN
Updated: 2026-07-17T12:38:00+09:00
Status: draft
Tags: licium, pair, tuple, spanner, backend, pt4, unverified
Description: An unverified candidate mapping from the PT4 Pair and Tuple models to documented Spanner capabilities, not a Spanner execution or adapter conformance result.
---

# Pair/Tuple Spanner Candidate Mapping

Japanese version: [Pair／Tuple Spanner Candidate Mapping](pair-tuple-spanner-candidate-mapping.ja.md)

## Status

This document is an `unverified candidate mapping`. It did not execute a Spanner instance, emulator, client library, DDL validation, query planner, contention test, latency test, mutation-limit test, or multi-region test.

It compares candidate physical schemas with capabilities described by official documentation. It does not claim that the Licium contract has been mapped to Spanner, that SQLite and Spanner are behaviorally interchangeable, or that the candidates avoid production hotspots. Only actual Spanner adapter conformance can upgrade those claims.

## Common Semantic Boundary

Neither the Pair nor Tuple candidate delegates these meanings to Spanner:

- Entity, Assertion, Attestation, Grant, Context, or Root semantics;
- exact replay versus collision;
- the target of a retraction;
- contradictions as valid retained data;
- immutable Roots versus a mutable Current reference.

A Spanner read-write transaction is a candidate boundary for reading an expected Current and conditionally publishing a new Root. Immutable objects can be inserted idempotently before publication. Strong or read-only transactions are candidates for Root-pinned reads, but a Spanner timestamp is not a Licium Root ID.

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

`record_key` is a storage-only discriminator for retaining multiple Values under one ID; it is not a semantic occurrence ID. Mapping canonical `(ID, Value)` pairs to unique Spanner rows introduces a shard, prefix, and record key. A Spanner row not having exactly two columns neither proves nor falsifies the Pair semantic model.

### Secondary indexes

```text
PairByPredicate(predicate_shard, predicate, subject, record_key)
PairByObject(object_shard, object, predicate, subject, record_key)
PairBySource(source_shard, source, record_key)
PairByGrant(grant_shard, grant_id, field, record_key)
```

The primary prefix is a candidate subject lookup path. Predicate, reverse-object, source, and Grant access require derived index writes after Value decoding. PT4 observed 41 derived records in its SQLite Pair fixture; this is not a Spanner mutation count.

### Hotspot risk

A monotonic timestamp should not be the first primary-key component. A `scope_shard` or hashed subject prefix is a distribution candidate, but shard count, hash, and regional configuration remain undecided. A single `Current(scope)` row can be an intentional publication contention point.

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

Tuple fields are top-level, enabling direct subject-prefix reads and predicate validation. `value_key` is a candidate payload discriminator; this note does not select canonical bytes or a hash algorithm.

### Secondary indexes

```text
AssertionByPredicate(predicate_shard, predicate, subject, value_key, source, added)
AssertionByObject(object_shard, value_key, predicate, subject, source, added)
AssertionBySource(source_shard, source, predicate, value_key, added)
GrantById(grant_shard, grant_id, field)
```

Tuple still needs secondary-index writes for reverse, source, and Grant queries. PT4 counted 57 logical index records in SQLite; this does not establish actual Spanner index storage, write amplification, or optimizer behavior.

### Hotspot risk

Leading with subject or scope improves locality but can concentrate writes for a hot subject or scope. A hash prefix can distribute writes at the cost of fan-out across shards for subject scans. Time or UUIDv7 is not automatically suitable as the first key component.

## Transaction Boundary

Both candidates have the same candidate transaction boundaries:

1. Insert immutable primary records and derived indexes.
2. Treat exact existing bytes as effect-idempotent and the same key with different bytes as a collision.
3. In a read-write transaction, read `Current(scope)` and update it only if the expected Root matches.
4. Return the actual Current for a stale expectation and retain loser objects.
5. Use a consistent read-only transaction candidate for multiple Root-pinned reads.

Transaction capability does not select the semantic atom. Pair and Tuple share the same narrow publication point.

## PT4 Judgment Boundary

Pair can retain a two-field KVS primary distribution primitive, but its Spanner candidate needs explicit derived schemas for subject, predicate, object, source, and Grant access. Tuple exposes semantic fields in primary rows, but cannot avoid generic-KVS serialization or reverse/source indexes.

This document-only mapping does not choose a winner. PT5 must weigh executable SQLite evidence more heavily. This note contributes only weak negative evidence: no obvious capability incompatibility was found in the cited official documentation.

## References

- [PT4 Experiment Plan](../model/PLAN-PAIR-TUPLE-EPOCH.md)
- [PT4 Acceptance](../model/ACCEPTANCE-PAIR-TUPLE.md)
- [Spanner schema overview](https://docs.cloud.google.com/spanner/docs/schema-and-data-model)
- [Spanner schema design best practices](https://docs.cloud.google.com/spanner/docs/schema-design)
- [Spanner transactions](https://docs.cloud.google.com/spanner/docs/transactions)
- [Spanner reads](https://docs.cloud.google.com/spanner/docs/reads)
- [Spanner SQL best practices](https://docs.cloud.google.com/spanner/docs/sql-best-practices)
