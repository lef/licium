---
Type: PLAN
Updated: 2026-07-18T00:00:00+09:00
Status: draft
Tags: licium, model, e73, retention, archive, gc, repository, sqlite
Description: Retention witnessとreclaim安全性をSQLite + POSIXシェルで分離して検証する。
---

# E73 Retention Witness and Reclaim Safety Plan

## 1. Goal

E67–E72はRepository＋Evaluation lifecycleを接続したが、`retention`（何を保持するか）と`collection`（何を物理削除するか）を同時に評価していない。  
E73はこの境界を分離して、次を実証する。

- witnessを持つobjectが誤ってreclaimされないこと。
- unresolved conflictとin-flight publicationがreclaim保護を与えること。
- バックアップ/監査保持（backup/audit hold）が有効な間は、root単位での再構成能力を保持できること。
- 未定義のGC/法的消去を暗黙に許可しないこと（claim boundaryを明示）。

この実験は、配布系合意、ネットワーク整合、暗号的消去、実物理削除性能には踏み込まない。

## 2. Tool and Claim Boundary

許可:

- `sqlite3`
- POSIX `sh`
- `sed`、`awk`、`sort`、`diff`、`LC_ALL=C`

禁止:

- Python / Perl / Rust / Node / Ruby
- 実際のクラスタ構成、リプリケーション実装、mutex queue
- 本実験での「canonical delete」API実装

使用する関係はfixture-levelの抽象名であり、Core schemaや最終APIではない。

## 3. Shared Fixture Vocabulary

fixtureはASCII tokenを前提とする。

- `object_id`: 対象の識別子
- `root_id`: source root or snapshot root
- `policy_id`: retention判断単位
- `witness_id`: 保持根拠（Current / Pinned / AuditHold / ReadGrace / BackupHold）
- `event_id`: audit/publication観測イベント

対象fixtureの列型（最小形）:

- `kind<TAB>subject_id<TAB>object_id<TAB>root_id`
- `kind<TAB>ref_id<TAB>target<TAB>witness_id`
- `kind<TAB>policy_id<TAB>object_id<TAB>decision<TAB>window`

## 4. Dependency

E73はE67–E72、ER1–ER4の結果を前提とする。

```text
E67–E72 (lifecycle) -> E73 (retention witness and reclaim safety)
```

## 5. E73 — Witness-first Reclaim Safety

### 5.1 Method Class

`Falsifiable behavioral test` + `Comparison`  
`collect eligibility`は観測で失敗を出せる構成にし、`GC semantics`は比較として扱う。

### 5.2 Question

「保持する（live）を判定する最小条件」が、`Current` だけでなく `Current + Witness + Conflict/Inflight`で一貫して再現できるか。  
また、保留中の競合や公開未完了がある場合に、未定義なpruneが走らないことを示せるか。

### 5.3 Fixtures

次を同一DB内に入れる。

1. ベースCurrent root（R1）とchild root（R2）
2. `witness`がCurrent / Pinned / ReadGrace / Backup / AuditHold
3. `conflict_root`（解決未了）
4. `publication_pending`（未完了のCurrent更新試行）
5. `forget_candidate`（witness失効シナリオ）
6. legal/backup holdが解除された後の再利用可能な再構成試験
7. policy更新（`retain`/`prune`境界）イベント

### 5.4 Predictions

- witnessありobjectは、reclaim candidate計算から除外される。
- conflictかin-flight publicationを含むrootは、`prune`候補としては安全と判定されない。
- `forget`だけで解決されない`audit-hold`相当は、少なくとも再構成可能期間中は削除不可。
- rootの再構成試験は、Current外への退行であっても、対応するwitnessがある場合は一致する。
- witnessが消えても、policy windowが許すまではreclaimしない（保守側の境界）。

### 5.5 Relations (Expected Outputs)

```text
expected-live-objects.tsv
expected-prune-candidates.tsv
expected-reclaim-denials.tsv
expected-conflict-protection.tsv
expected-availability-by-policy.tsv
```

列は次を想定する。

| file | columns |
| --- | --- |
| expected-live-objects.tsv | `object_id root_id live_reason witness_count` |
| expected-prune-candidates.tsv | `object_id root_id policy_id candidate_reason prune_blocker` |
| expected-reclaim-denials.tsv | `object_id root_id denial_reason trigger` |
| expected-conflict-protection.tsv | `root_id conflict_reason protector source_reference` |
| expected-availability-by-policy.tsv | `policy_id object_id retained_for availability_class witness_state` |

### 5.6 Negative Identities

| ID | mutation | expected marker |
| --- | --- | --- |
| E73-N1 | witnessありobjectをwitnessなし扱いに落とす | `witness-bypass` |
| E73-N2 | conflictを通常rootと同等にprune | `conflict-not-protected` |
| E73-N3 | publication pendingを完了と誤判定 | `inflight-unpublished` |
| E73-N4 | backup/archival witness解除後に即prune | `missing-reconstruction-witness` |
| E73-N5 | policy window無視 | `policy-window-ignored` |

### 5.7 Completion Evidence

- `expected-*`がfixture固定で再現すること。
- witness欠如時とconflict保護時のlive判定差を明示すること。
- `reclaim denied`が再現するケースを少なくとも1件ずつ示すこと。
- `collection`を実行する前提で、観測で決めるreclaim境界と非決定的な実装GCを分離して記述すること。

## 6. Claim Boundary

E73は以下を保証しない。

- archiveの容量設計
- 法的消去（legal erase）の実装
- network分散合意やCRDT/Gossip
- read-through cache、queue、thread、microservice連携
- 暗号化・WORM・クラウド耐久性

## 7. Deliverables

追加対象（実験実装前固定）:

- `model/PLAN-E73.md`
- `model/ACCEPTANCE-E73.md`
- `model/TDD-E73.md`
- `model/experiments/e73-retention-witness/...`（実装時）
- `docs/...`（結果時）
