---
Type: REVIEW
Updated: 2026-07-18T15:00:00+09:00
Status: completed
Tags: licium, review, public, inventory, spark, evidence-package
Description: publicとprivate repoの現物差分、実行可能evidence、三段階の公開候補をSparkがread-only棚卸しした記録。
---

# Public-interest package inventory (spark)

## Scope and guardrails

- Public repo touched: none.
- Private repo edited: only this file.
- Actions: read-only inspection and inventory extraction.
- Output is inventory/差分レベル only; no design判断・採用判断・公開実施は行わない。
- Evidence is based on repository contents and runnable file contents, not README claims alone.

## 1) Public repo read-only inventory

- Public README
  - File: [$HOME/repos/licium/README.md]($HOME/repos/licium/README.md) (present)
  - Claims sections observed: `Status`, `Road to 0.1.0`, and core design statements.
- Public tree snapshot (first 300 tracked paths via `git ls-tree -r --name-only HEAD`)
  - `LICENSE`
  - `README.md`
  - `docs/DESIGN.md`
  - `docs/identity-generation-hypothesis.md`
  - `docs/licium-minimal-data-model.md`
  - `docs/references/identity-authorization-systems.md`
- Public Git status: `## main...origin/main`
- Public git log（最新12件）:
  - `f4dd8b9 Publish Licium design documentation`
  - `e088701 Define the road to Licium 0.1.0`
  - `c26d92f Reframe Licium around values and relations`
  - `2c85b0e Prepare Licium bootstrap README`
  - `5a18e91 Add Licium project overview`

## 2) Private repo evidence inventory (機械集計)

- Total Markdown files: 261 (`rg --files ... -g '*.md'`)
- Design docs (path/name contains `design`): 5
  - [$HOME/repos/licium-private/docs/DESIGN.md]($HOME/repos/licium-private/docs/DESIGN.md)
  - [$HOME/repos/licium-private/docs/identity-generation-hypothesis.md]($HOME/repos/licium-private/docs/identity-generation-hypothesis.md)
  - [$HOME/repos/licium-private/docs/licium-minimal-data-model.md]($HOME/repos/licium-private/docs/licium-minimal-data-model.md)
  - [$HOME/repos/licium-private/model/reviews/operation-history-design-evaluation.md]($HOME/repos/licium-private/model/reviews/operation-history-design-evaluation.md)
  - [$HOME/repos/licium-private/model/reviews/repository-wide-design-consistency-review.md]($HOME/repos/licium-private/model/reviews/repository-wide-design-consistency-review.md)
- PLAN / RESULTS / EXIT lifecycle docs（`.md`, filename prefix matching）
- PLAN: 17
  - RESULTS: 15
  - EXIT: 20
  - Representative:
    - [$HOME/repos/licium-private/model/PLAN.md]($HOME/repos/licium-private/model/PLAN.md)
    - [$HOME/repos/licium-private/model/RESULTS.md]($HOME/repos/licium-private/model/RESULTS.md)
    - [$HOME/repos/licium-private/model/PLAN-DOCUMENT-CONSISTENCY.md]($HOME/repos/licium-private/model/PLAN-DOCUMENT-CONSISTENCY.md) (例: E-n range plans)
    - [$HOME/repos/licium-private/model/RESULTS-E61-E66.md]($HOME/repos/licium-private/model/RESULTS-E61-E66.md) (例)
    - [$HOME/repos/licium-private/model/EXIT-AUDIT-E61-E66.md]($HOME/repos/licium-private/model/EXIT-AUDIT-E61-E66.md) (例)
- SQLite + POSIX executable models:
  - Count: 93 POSIXシェル実行ファイルで `sqlite` 参照あり（実行可能・shebangあり）。
  - `model/` 配下を主に構成、代表:
    - [$HOME/repos/licium-private/model/run-experiments.sh]($HOME/repos/licium-private/model/run-experiments.sh)
    - [$HOME/repos/licium-private/model/self-test-runner.sh]($HOME/repos/licium-private/model/self-test-runner.sh)
    - [$HOME/repos/licium-private/model/verify.sh]($HOME/repos/licium-private/model/verify.sh)
    - [$HOME/repos/licium-private/model/kernel-prototype/kernel.sh]($HOME/repos/licium-private/model/kernel-prototype/kernel.sh)
    - [$HOME/repos/licium-private/model/identity-evaluation/run-e51-multi-head-identity.sh]($HOME/repos/licium-private/model/identity-evaluation/run-e51-multi-head-identity.sh)
    - [$HOME/repos/licium-private/model/reference-slice/slice.sh]($HOME/repos/licium-private/model/reference-slice/slice.sh)
- Rust code:
  - Count: 0 (`rg --files ... -g '*.rs'`)
  - Rust-related documentation exists (e.g., [`docs/rust-type-safety-and-backend-boundary.en.md`]($HOME/repos/licium-private/docs/rust-type-safety-and-backend-boundary.en.md)) but no source/skeleton (`.rs`) is present.

## 3) Public README claims vs private evidence

| Public README section | private evidence | ギャップ |
|---|---|---|
| `Status`: design/model-validation stage, discussion draft | `model/PLAN.md` is `Type: PLAN`/`Status: draft`; `model/RESULTS.md` records acceptance/rerun entries and is also draft-stage ledger | 一貫している。READMEの曖昧語を実装済み宣言と誤読しうるため注意 |
| `Start with ... design documentation` (`docs/DESIGN.md`) | 同名ファイルは private でも存在し、他の設計ドキュメント群とリンクされる | publicへ同一名前を公開する場合、private由来リンク先を同梱しないと断絶する |
| `Road to 0.1.0`の最初のマイルストーン: Identity generation | 実験系 (`model/experiments/*`) と `model/RESULTS.md` の受入結果/RED-GREEN観測でこの軸が扱われている | public READMEの説明は設計方針としては整合するが、public上での実行再現手順は現状不足 |
| Protocol server/認証/認可は初期段階で対象外 | `PLAN.md` と複数ドキュメントに「実験/プロトコル実装分離」方針が明示 | 現在privateの公開可能証跡上にも本実装は確認しづらく、`Not implemented` 側に偏ると読者誤解が起きる |

## 4) 三段階パッケージ比較（採用判断なし）

### A) docs-only
- 今あるもの
  - `docs/DESIGN.md`
  - `docs/licium-minimal-data-model.md`
  - `docs/identity-generation-hypothesis.md`
  - `docs/references/identity-authorization-systems.md`
- 不足
  - 実行証跡 (`manifest.tsv` / `expected-*` / runner実行履歴) は未含有
  - 証跡の大半が private internal リンク依存
- 誤解risk
  - 「設計がある＝実装済み」に誤読される可能性
- 再現command
  - `sed -n '1,260p docs/DESIGN.md`
  - `rg -n "claim|goal|hypothesis" docs/identity-generation-hypothesis.md`
- 公開前 redaction/review
  - `docs/DESIGN.md` 内の `../model/...` リンクが切れる可能性を除外・修正
  - 公開文体上「設計文書」であることを明示

### B) docs + one executable reference model
- 今あるもの
  - A + `$HOME/repos/licium-private/model/run-experiments.sh`
  - A + 1実験フォルダ例: `$HOME/repos/licium-private/model/experiments/e5-determinism/manifest.tsv`
  - A + `$HOME/repos/licium-private/model/schema.sql`
- 不足
  - 実験同梱時は最小1セット分の証跡だけに絞る必要がある（`model/experiments` は巨大）
  - publicのみで完結するため、結果ログの最小添付が必要
- 誤解risk
  - `run-experiments.sh` がハブ機能のみで、モデル実体を完全説明しないと誤解される
- 再現command
  - `sh model/run-experiments.sh model/experiments/e5-determinism`
  - `sh model/self-test-runner.sh`
- 公開前 redaction/review
  - 実行出力の差分（出典）を説明文から分離
  - 実行環境前提 (`sqlite3` / `sh` / PATH) を明記

### C) docs + executable model + Rust skeleton
- 今あるもの
  - A + B
  - `$HOME/repos/licium-private/model/kernel-prototype/kernel.sh`
  - `$HOME/repos/licium-private/model/kernel-prototype/schema-normalized.sql`
  - `$HOME/repos/licium-private/model/kernel-prototype/schema-packed.sql`
- 不足
  - Rustソース（`.rs`）が 0、したがってRust skeleton は現状未存在
  - `rust-type-safety...`は方針論としてのみ存在
- 誤解risk
  - "Rust骨格がある"と誤記する危険が高い（docsのみ根拠）
- 再現command
  - `rg --files model/kernel-prototype`
  - `sh model/kernel-prototype/kernel.sh` 系operationはヘルプ（usage）確認後のみ実行推奨
- 公開前 redaction/review
  - Rust欠如を明示し、公開パッケージのレベルを C で誤解させない記載が必要

## 5) 第三者が AI slop でなく「検証中設計project」を判断する現物 checklist

- 証跡が `plan -> 実行 -> 判定 -> 受け入れ/保留` の順で残っているか（例: `model/PLAN.md` + `model/RESULTS.md`）
- 実行系に固定予測（expected）との照合があり、RED/GREEN の対照があるか（例: `self-test-*`）
- 実験ハンドラが外部前提を明記し、実行条件が簡潔（`sqlite3`, `sh`, manifest）が再現可能か（例: `model/run-experiments.sh`）
- 失敗モードの観測が意図的に含まれ、`exit 1` 期待検知の自己検査があるか（例: `self-test-runner.sh`）
- 実装決定の根拠と未決事項を分離しているか（PLAN/RESULTSの体裁）

## 6) 候補 public候補ファイル（source path: 理由）

- [docs/DESIGN.md]($HOME/repos/licium-private/docs/DESIGN.md) — 公開README中核の設計起点
- [docs/licium-minimal-data-model.md]($HOME/repos/licium-private/docs/licium-minimal-data-model.md) — coreモデル説明の実体
- [docs/identity-generation-hypothesis.md]($HOME/repos/licium-private/docs/identity-generation-hypothesis.md) — 0.1.0に向けた成立要件の具体化
- [docs/references/identity-authorization-systems.md]($HOME/repos/licium-private/docs/references/identity-authorization-systems.md) — 比較文脈の参照先
- [model/PLAN.md]($HOME/repos/licium-private/model/PLAN.md) — ライフサイクル計画
- [model/RESULTS.md]($HOME/repos/licium-private/model/RESULTS.md) — エビデンスledger（リンク先worklog含み）
- [model/run-experiments.sh]($HOME/repos/licium-private/model/run-experiments.sh) — 実行系参考モデルの入口
- [model/self-test-runner.sh]($HOME/repos/licium-private/model/self-test-runner.sh) — RED検出検証の固定例
- [model/kernel-prototype/kernel.sh]($HOME/repos/licium-private/model/kernel-prototype/kernel.sh) — shellベースの repository kernel prototype（Rust未導入）
- [model/kernel-prototype/schema-normalized.sql]($HOME/repos/licium-private/model/kernel-prototype/schema-normalized.sql) — schema実装実体（prototype）
- [model/kernel-prototype/schema-packed.sql]($HOME/repos/licium-private/model/kernel-prototype/schema-packed.sql) — schema実装実体（prototype）
- [model/experiments/e5-determinism/manifest.tsv]($HOME/repos/licium-private/model/experiments/e5-determinism/manifest.tsv) — 実行再現最小ケースの1例
- [model/experiments/e5-determinism/manifest.tsv]($HOME/repos/licium-private/model/experiments/e5-determinism/manifest.tsv) — 期待結果は `expected-*.tsv` 系（例: [expected-relations]($HOME/repos/licium-private/model/experiments/e5-determinism/expected-relations.tsv))

## 7) publication safety checks

- Dead links（候補ドキュメント/スクリプト対象の静的抽出）
  - candidate set内の相対リンクは既知範囲で存在確認され、対象外絶対リンクは `docs/` と `model/` への内部リンクが主。未参照の broken path は検出なし。
- Private-only links / internal provenance
  - `../model/...` / `model/...` 参照は private 内部の実運用資料へのリンクが多く、docs-only公開では切れる。
  - [model/RESULTS.md]($HOME/repos/licium-private/model/RESULTS.md) は ACCEPTANCE/worklogs へ参照を持つため「レビュー運用履歴の公開有無」を分離して扱う必要がある。
- Internal agent/review provenance
  - `model/reviews/*` および `model/RESULTS.md` の受入履歴は設計実務プロセスの可視化であり、公開用途では監査文脈を別枠注記する必要がある。
- Secret/path-like risk
  - ローカルパス（`/home/...`）・トークン（`sk-`, `ghp_`）・PEM/公開鍵断片などの高信頼シークレット文字列は検出なし。
  - `token` 表記は関数名/語義上の一般語のため、実際の資格情報ではない（内容は抽出しない）。

## 8) Non-conclusions

- 本レポートは「公開前候補」のみを示す。採択可否・公開可否の最終判断はしない。
- 「実装完成」や「本番可用性」は結論付けない。
- 外部ベンダ仕様や本番運用での品質保証（性能・耐障害・セキュリティ）は、今回対象外。

### Curator boundary

- `design` file countはfilename heuristicであり、CS-MD `Type: DESIGN` inventoryではない。
- E5 candidateはSparkのinventory例であり、公開代表実験として採用されていない。manifest単体のexact executable closureも未検証である。
- public package levelの採用、Rustを待つか、どのResultsを公開するかは本reviewの権限外である。
- 後続の設計判断ではE67–E72 reference sliceを一個のexecutable evidence candidateとして別途評価する。

FINAL_SPARK_PUBLIC_INTEREST_PACKAGE_INVENTORY_COMPLETE
