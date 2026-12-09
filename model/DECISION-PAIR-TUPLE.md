---
Type: DESIGN
Updated: 2026-07-17T13:25:00+09:00
Status: draft
Tags: licium, model, decision, pair, tuple, pt5, repository-kernel, assertion-contract, backend, rust
Description: PT1–PT4 evidenceからPair／Tupleの五candidateを対称評価し、Pair Repository KernelとTuple-like Identity assertion contractのprovisional layered hybridを選ぶ。
---

# Pair／Tuple Decision Record

## Selected Disposition

Selected: C1 — Layered Hybrid, Pair Kernel / Tuple assertion contract (provisional)

Repository Kernelはopaqueな`Key : canonical bytes`のPairを最小physical primitiveとする。Identity assertion contractは少なくともsubject、predicate、typed valueを明示し、source-specific support、retraction、Context selector、Grant等をtyped semantic objectsとして上位に置く。

ここでいうPair Kernelは、全repository keyがEntity IDであり、全Valueが直接Identity attributeであるという意味ではない。keyはcontent-derived Storage Object ID、stable logical ID、derived index key、またはmutable reference nameになり得る。各namespaceと型は上位contractが区別する。

Tuple-like contractも、一つのuniversal SQL row shapeをcanonical storageにするという意味ではない。Scalar assertion、Relation、Attestation、Selector、Grantは異なるtyped shapesを持ち得る。共通するのは、semantic projectionが必要なfieldをopaque Value内部へ隠したままにしないことである。

このdecisionはPT1–PT4のcheap fixtureに基づくprovisional design decisionである。ER1–ER4、E36–E40、actual scale／failure testingで反証可能である。

## Symmetric Candidate Evaluation

### A. Canonical Pair

Supporting evidence:

- PT1で二field atomからScalar／Relationを欠落なく復元できた。
- PT4でPairをgeneric KVS、SQLite、loose filesystemへmappingできた。
- external database libraryなしのpersistent implementationまで同じobject／reference contractを満たした。

Counterevidence:

- PT1では全七Valuesをdecodeし、predicate lookupにdecodeまたはderived indexが必要だった。
- PT2ではFact／Attestation reificationによりPairは8 primary logical rows、Tupleは5 rowsだった。
- PT3ではPairだけが11 structured Valuesをdecodeした。GrantとSelector reification自体はTupleでも同数だった。
- PT4ではPairが32 primary records、16 semantic IDs、14 storage-only IDsを持ち、Tupleの22、4、4より多かった。semantic queriesには41 derived recordsを必要とした。

Disposition: rejected as a single semantic and physical canonical form. Pairをphysical Kernelに残す価値はあるが、Identity semanticsまでopaque Valueだけで公開する必然性はない。

### B. Canonical Tuple

Supporting evidence:

- PT1でsubject、predicate、tag、type、payloadをtop-levelに置き、Value内semantic ID decodeを不要にした。
- PT2のsource-specific provenance、targeted retraction、contradictionを追加Attestation semantic IDなしで表せた。
- PT4ではPairよりprimary records、semantic IDs、storage-only IDsが少なかった。

Counterevidence:

- PT3のContext Selectorとn-ary GrantはTupleでもreified semantic objectsを必要とした。固定arity TupleだけではIdentity model全体を閉じられない。
- PT4でTupleは57 derived index recordsを持ち、Pairの41より多かった。top-level fieldsもreverse、source、Grant access pathsを不要にはしない。
- Tupleもgeneric KVSとloose filesystemへserializeできたため、KVS transportとの不整合はなかったが、逆にRepository KernelがTuple fieldsを理解する必要もなかった。
- checkpoint bytesはPairとbyte-identicalで、publication contractも同一だった。

Disposition: rejected as a Repository Kernel and semantic contract combined form. Tuple-like semantic contractは採用するが、opaque object storageへsubject／predicate等をmandatory kernel fieldsとして強制しない。

### C1. Layered Hybrid — Pair Kernel

Supporting evidence:

- PT1–PT3でPair／Tupleは同じlogical outputsへprojectでき、semantic shapeとphysical encodingを分けられた。
- PT4で双方が同じ`put_if_absent`、`get`、`scan_prefix`、`compare_exchange`へmappingできた。publication kernelはsemantic atomから独立していた。
- loose filesystemはopaque objectsとCurrent refだけでpersistent contractを満たし、semantic Tuple fieldsをstorage engineへ要求しなかった。
- semantic queriesはどちらでもsubject、predicate、typed value、source、Grant fieldsを必要とした。これをTuple-like assertion contractとして明示する方がdecode／validation boundaryを型へ出せる。
- Pairのderived indexesとTupleのsecondary indexesを、canonical truthではなくRootから再構築可能なaccess structuresとして同じ境界に置ける。

Counterevidence:

- Pair encoding、namespace、canonical bytes、index rebuild correctnessはproduction形式で未検証である。
- actual distributed KVS、Spanner、large dataset、concurrent crash recoveryを実行していない。
- Pair Kernelと呼ぶことで、元の`Entity ID : Value` semantic Pairとopaque repository object Pairを混同するriskがある。

Disposition: selected provisionally. 文書とRust type boundaryでsemantic Pairとphysical object Pairを別名・別型にし、混同を禁止する。

### C2. Layered Hybrid — Tuple Kernel

Supporting evidence:

- top-level semantic fieldsはvalidationとquery planningを直接化できる。
- PT2ではsource-specific supportをTuple fieldsで表し、追加semantic IDsを減らした。
- SQLite／Spanner型backendがfield-aware indexesを提供する場合、Tupleをprimary layoutへ近づける実装は自然である。

Counterevidence:

- PT4のgeneric KVSとloose filesystemはTuple-aware Kernelを要求せずにTuple bytesを保存できた。
- KernelへTuple fieldsを要求しても、Context Selector、Grant、Root、Attestation等の複数object shapesは消えない。
- storage adapterがfield-awareであることと、Repository Kernelのlogical contractがfield-awareであることは別である。
- SQLite／Spannerに適した一physical layoutをKernelにすると、backend portabilityよりbackend schemaを先に固定する。

Disposition: rejected for now. actual scale evidenceがTuple-aware atomic validationまたはtransactionをKernel invariantとして要求した場合は再評価する。

### D. Neither

Supporting evidence:

- Context Selector、Grant、Attestation、Rootは単純Pairまたは固定E/A/V Tupleだけで意味論を尽くせず、reified objectsを必要とする。
- Identity modelは単一atomic recordだけでなく、typed object algebraとstate transitionを持つ。

Counterevidence:

- reified objectsはPair Kernel上のcanonical bytesとTuple-like typed contractsで表現できた。
- PT1–PT4のsurviving requirementで、第三のphysical atomic primitiveだけが保持できる情報は見つからなかった。
- n-ary objectの存在はPair／Tuple layer separationを反証せず、semantic typeの追加で扱える。

Disposition: rejected on current evidence. 新しいprimitiveは、Pair Kernel＋typed semantic objectsで保存または検証できない最小反例が出た場合だけ導入する。

## Surviving Invariants

- literalとEntity referenceはexplicit tagで区別する。byte equalityからedgeを推測しない。
- duplicate Valuesとsource-specific supportsを保持できる。content idempotencyとoccurrence provenanceをcollapseしない。
- targeted retractionはsource-specific supportへ作用し、他supportを消さない。
- contradictionはvalid repository stateであり、deterministic Viewがdiagnosticを返す。LWWで隠さない。
- Contextはtrusted selector＋anchorであり、tenant IDまたはcaller self-labelへ固定しない。
- Delegationはactor、principal、action、resource、scope、caveat、intervalを持つtyped Grantである。Relationだけからauthorityを導出しない。
- stable logical lineage ID、revision Storage Object ID、Operation ID、Entity ID、delivery／support identityを区別する。全entryへjj Change-ID型IDを付与しない。
- immutable objectsとnarrow mutable Current publication pointを分離する。stale publicationはloser objectを削除しない。
- derived indexes／Views／directory interfacesはcanonical truthではなく、Rootから再構築可能である。

## Falsified Assumptions

- 「普通のKVSは常に一key一valueなのでPairはmulti-valueを表せない」は前提にしない。record key encoding、duplicate-key stores、derived indexesで複数Valuesを表現できる。
- 「Pairならsemantic field decode／indexが不要」はPT1とPT4で支持されなかった。
- 「TupleならRelation／Grant reificationまたはderived indexesが不要」はPT3とPT4で支持されなかった。
- 「Pairだけがgeneric KVSへportable」はPT4で支持されなかった。Tupleも同じcontractへserializeできた。
- 「全entryにstable semantic IDが必要」はPT2／PT3で支持されなかった。作用対象またはlogical lineageが必要な境界に限定される。
- 「backend schemaがsemantic modelのwinnerを決める」は支持されなかった。Pair／Tupleは同じpublication kernelへ載った。

## Backend-specific Observations

SQLiteは別Pair／Tuple DBで同じ八query contractsを満たした。small fixtureの両filesは69632 bytesだったが、page granularityのため性能または効率の同等性を意味しない。

POSIX loose filesystemはSQLiteよりdependency／deployment surfaceが小さいpersistent reference candidateとして成立した。ただし`mkdir` lockを使い、fsync、power loss、stale lock recovery、NFS、multi-hostを証明しない。SQLiteはdurabilityとtransactionを含めると依然として有力な標準embedded backendである。

BDB、LMDB、dbm等はloose filesとSQLiteの間に置けるunverified adapter candidateである。特にBDB型duplicate keysはmulti-value Pairの一physical realizationになり得るが、locking、recovery、transaction、binding、operational costをPT4で比較していない。selection evidenceへ数えない。

Spanner mappingはunverified candidate mappingである。公式capabilityとの明白な不整合を発見しなかっただけで、actual schema、latency、hotspot、mutation、multi-region behaviorを検証していない。

## Unresolved Questions

- Pair Kernelのcanonical binary encoding、hash algorithm、namespace separation。
- derived indexがRootから完全かつdeterministicに再構築できることのproof／test boundary。
- large datasetでのPair decode costとTuple index write amplificationのcross-over。
- crash-safe、lock-freeまたはsingle-writer publication implementationの選択。
- stable lineageのrewrite、concurrent revisions、retract後reassert semantics。
- Root-pinned historical projection、Epoch Rotation、archive restore、late operation handling。
- Context taxonomy、Context selector revision、multi-tenant partitionとの独立性。
- Grant chain、revocation propagation、multi-hop delegation closure。
- schema／type definition自身のversion pinningとunknown type behavior。
- SQLite、BDB／LMDB、Spanner等のadapter conformance suite。

## Implementation Consequence

Coreを二層に分ける。

```text
Repository Kernel
  immutable Put(Key, Bytes)
  Get(Key)
  ScanPrefix(Prefix)
  conditional Publish(Ref, ExpectedRoot, NewRoot)

Identity Model
  decode and validate typed objects
  Assertion(subject, predicate, typed value)
  source-specific support and retraction
  Context Selector and Identity projection
  Grant and Delegation envelope
  deterministic View and diagnostics
```

backend adapterはopaque bytesを保存できればよく、Identity semanticsを実装しない。field-aware backendはderived indexesまたはoptimized physical layoutを提供できるが、observable contractは同じにする。

LDAP、OIDC、SAML、REST、gRPC、GraphQL等はこの二層の外に置く。directoryはIdentity Viewから構築するcache／interfaceであり、canonical repositoryではない。

## Rust Type Plan Boundary

E36–E40では少なくとも次を別typesとして検討する。

```text
StorageObjectId != EntityId
StableLineageId != RevisionObjectId
OperationId != SourceSupportId
OpaqueBytes != ValidatedObject
ScalarValue != EntityRef
Assertion != Attestation
ContextSelector != TenantId
GrantCandidate != AuthorizationDecision
RootHandle != MaterializedState
```

backend traitはopaque key／bytes／reference publicationを扱い、Identity layerはvalidated typed objectsを扱う。ORMがbackend rowからdomain typeへ直接暗黙変換しない境界が必要である。

concrete Rust structs、trait signatures、error enums、serialization crates、async runtimeはPT5で決めない。ER4後にE36–E40を改訂し、SQLiteの弱いtypingまたはKVS bytesからinvalid stateをdomain typeへ侵入させないtestを先に固定する。

## Falsification Conditions

C1は次のいずれかが再現可能に成立した場合、C2、B、またはDへ再検討する。

- correctnessに必要なmulti-field invariantがsemantic layerでは遅すぎ、Repository Kernelのatomic Tuple validationなしでは保持できない。
- canonical objectsからderived semantic indexesを完全かつdeterministicに再構築できない。
- Pair codec／decode boundaryが、Tuple primary contractより情報損失、validation ambiguity、または許容不能なscale costを生む。
- actual backend conformanceでPair Kernelだけが必要operationをportableに表現できず、Tuple Kernelが複数backendで同じcontractを満たす。
- Context、Grant、Attestation、未知typeの最小反例がtyped objectとして保存できず、第三primitiveを必要とする。
- opaque Kernelがauthorization-relevant corrupted bytesをpublished Rootへ入れることを防げず、pre-publication validationだけではatomicityを保証できない。

単にSQLite、BDB、LMDB、Spannerの一つが特定layoutを高速に処理するだけではC1を反証しない。semantic correctnessと複数backendにまたがるcontract consequenceが必要である。

## References

- [Experiment Plan](PLAN-PAIR-TUPLE-EPOCH.md)
- [Acceptance Contract](ACCEPTANCE-PAIR-TUPLE.md)
- [PT1–PT4 Results](RESULTS-PAIR-TUPLE.md)
- [PT4 Exit Audit](EXIT-AUDIT-PAIR-TUPLE-PT4.md)
- [Repository Kernel and Backend Contract](../docs/repository-kernel-and-backend-contract.ja.md)
- [Spanner Candidate Mapping](../docs/pair-tuple-spanner-candidate-mapping.ja.md)
