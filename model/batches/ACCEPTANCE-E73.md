---
Type: SPEC
Updated: 2026-07-18T00:00:00+09:00
Status: active
Tags: licium, model, e73, acceptance, retention, archive, gc
Description: E73 Retention Witness and Reclaim Safety のfixture・negative・claim境界を実装前に固定する。
---

# E73 Retention Witness and Reclaim Safety Acceptance

## 1. Recording Rule

このfileをAcceptance第一段にし、`model/experiments/e73-*`配下のfixture、expected、runnerはその後で実装する。  
修正が必要な場合は旧項目を削除せず、revision付きで追記する。

## 2. Shared Boundaries

- `sqlite3`、`sh`、`sed`、`awk`、`sort`、`diff`のみを使用。
- Python/Perl/Rust/Node/Rubyを追加しない。
- `rowid`/`wall clock`をsemantic判定に使わない。
- `Current`/`Pinned`/`Backup`/`AuditHold`/`Conflict`/`inflight`は論理witnessの語彙であり、最終Core schemaではない。
- 物理削除（canonical prune実装）を要求しない。reclaim判定のロジックだけを観測する。

## 3. E73 Source Requirements

以下を必ず含める。

1. `R0`（基底）と`R1`（派生）root
2. Current root witness（`current`）
3. pinned root witness（`pinned`）
4. read grace witness（`read_grace`）
5. backup witness（`backup_hold`）
6. audit hold witness（`audit_hold`）
7. unresolved conflict root（single-valued矛盾candidateを保つ）
8. in-flight publication event（未完了）
9. policy transition (`forget`イベント、policy_id単位でのwindow変更)
10. policy違反を露骨に見るための否定case（witness欠如）

期待値は以下の5ファイルを実装前に固定する。

- `expected-live-objects.tsv`
- `expected-prune-candidates.tsv`
- `expected-reclaim-denials.tsv`
- `expected-conflict-protection.tsv`
- `expected-availability-by-policy.tsv`

## 4. E73 Relations

### 4.1 expected-live-objects.tsv

列:

- `object_id`
- `root_id`
- `live_reason`
- `witness_count`

### 4.2 expected-prune-candidates.tsv

列:

- `object_id`
- `root_id`
- `policy_id`
- `candidate_reason`
- `prune_blocker`

### 4.3 expected-reclaim-denials.tsv

列:

- `object_id`
- `root_id`
- `denial_reason`
- `trigger`

### 4.4 expected-conflict-protection.tsv

列:

- `root_id`
- `conflict_reason`
- `protector`
- `source_reference`

### 4.5 expected-availability-by-policy.tsv

列:

- `policy_id`
- `object_id`
- `retained_for`
- `availability_class`
- `witness_state`

## 5. Negative Identities

| ID | Mutation | Required marker |
| --- | --- | --- |
| E73-N1 | witnessありobjectをreclaim対象に含める | `witness-bypass` |
| E73-N2 | conflict rootをprotected扱いにしない | `conflict-not-protected` |
| E73-N3 | in-flight publicationを完了扱いでreclaim | `inflight-unpublished` |
| E73-N4 | backup/audit witnessを失効処理と同時にdrop | `missing-reconstruction-witness` |
| E73-N5 | policy windowの境界を無視 | `policy-window-ignored` |

## 6. Completion Conditions

- live判定とprune判定の差分が期待通りであること。
- `current`/`pinned`/`conflict`/`inflight`/`backup`/`audit`の保護条件を最低1件ずつ再現すること。
- 物理削除命令自体の有無を変えても、観測されるreclaim eligibilityは同一であること。
- 6項目は実装成果から`RESULTS-E73.md`へ移行し、`EXIT-AUDIT-E73.md`でclaim boundaryを再確認すること。

## References

- [E73 Plan](PLAN-E73.md)
- [Pair/Tuple and GC-free Epoch Conclusion](../docs/pair-tuple-gc-free-epoch-conclusion.en.md)
- [Committed State, Retention, and Runtime Boundaries](../docs/committed-state-retention-and-runtime-boundaries.en.md)
