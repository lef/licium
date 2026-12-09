---
Type: WORKLOG
Updated: 2026-07-18T00:00:00+09:00
Status: active
Tags: licium, model, tdd, e73, retention, witness, retention-policy
Description: E73 Retention Witness and Reclaim Safety の実装前と実行履歴を保持するledger。
---

# E73 Retention Witness and Reclaim Safety TDD Ledger

## L001 — Initial Entry

```text
status: active
goal: Add retention-witness experiment docs before fixtures/runners/tests
plan: PLAN-E73.md
acceptance: ACCEPTANCE-E73.md
```

今回の最短目的は「E73の評価項目を議論に戻さず固定し、実装実行に入れる」ことである。

## L002 — Planned Execution Contract (not yet run)

- まず`model/experiments/e73-retention-witness/`配下へ`source.sql`と`evaluate-*.sql`を作成。
- Acceptanceで固定した5 expected TSVを先に作る。
- missing-runner RED → minimal GREEN → negative → optional REFACTOR を1周期で記録。
- negative identityは各mutationで`required marker`を必須確認する。

## L003 — Risk Ledger (pre-run)

1. retention観測とGC処理は同一ではない。`collection`を実装しない前提で設計が崩れないかを要監視。
2. `conflict`表現の形状が既存repository kernelとズレるとfalse-positiveになる可能性がある。
3. `policy_id`単位のwindowはfixture内で固定し、時間依存を導入しない。
4. backup/audit witnessは実体が多くなるため、初期実装では最小集合で開始する。

## L004 — Predecessor Links

- [PLAN](PLAN-E73.md)
- [Acceptance](ACCEPTANCE-E73.md)
- [Exit boundary references](../docs/committed-state-retention-and-runtime-boundaries.en.md)

## 2026-07-18T00:00:00+09:00 — Next Required Entries

このledgerは以下を追加することが前提:

- E73 RED: 実装未在下でrunner missing
- E73 GREEN: fixture固定後、positive観測とnegative controls pass
- E73 REFACTOR: expected/runnerの観測不変保持
- E73 Results / Exit Audit:
  - 既知claim boundary、回帰状態、静的チェック、private push

## L005 — GREEN: experiment execution (2026-07-18T00:40:00+09:00)

- command:
  - `sh model/test-e73-retention-witness.sh`
- status:
  - 5 evaluations passed
- observed outputs:
  - e73-live-objects: `ok`
  - e73-prune-candidates: `ok` (initial expected order mismatch was corrected and rewritten)
  - e73-reclaim-denials: `ok`
  - e73-conflict-protection: `ok`
  - e73-availability-by-policy: `ok`

notes:
- `e73-prune-candidates` は実行順序を`ORDER BY policy_id, root_id, object_id`に合わせるため、期待TSVを更新した（過去記録は削除せず追加のみ）。
