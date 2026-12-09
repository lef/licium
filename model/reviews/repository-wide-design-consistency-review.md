---
Type: REVIEW
Updated: 2026-07-17T21:57:01+09:00
Status: active
Tags: licium, architecture, review, consistency, gemini
Description: Geminiによるリポジトリ全体を通した設計文書の論理的整合性・無矛盾性の調査結果。
---

# Repository Design Consistency Issues

本ドキュメントは、Geminiエージェントによるリポジトリ内の設計ドキュメント群（`README.md`, `docs/*.md`, `model/PLAN-*.md`, `model/RESULTS-*.md` 等）の全横断的なセマンティックレビュー結果を記録したものです。

形式的なエラー（リストの漏れや日付の古さ等）を除外した、純粋な「システム設計・仕様・アーキテクチャの論理的な整合性」の観点から、以下の5つの重大な矛盾点や設計上の競合リスクが発見されました。

## 1. 「Change-ID」型継続IDの採用方針の完全な逆転

- **E61-E66 での原則**: `PLAN-E61-E66.md` および `RESULTS-E61-E66.md`（Evaluation Kernel実験）では、「jj Change-IDに相当する第四の継続identityはfixtureが要求しない限り棄却する」とし、KISS原則に基づいて不要なIDロールを増やさないと結論づけています。
- **PAIR-TUPLE での矛盾**: しかし、その後の実験（`RESULTS-PAIR-TUPLE.md` 等）において、「Grant stable IDとrevision Storage Object IDを分離した。前者はjj Change-IDのように論理系列を指すcandidate」と再定義され、SelectorやGrant等に対して突如として **Change-ID型の論理的永続IDが導入** されています。「継続identityは棄却する」という基本方針が、後の拡張で無自覚に破綻・逆転しています。

## 2. 「Evaluation（評価）の純粋性」と「副作用（Effect）」の境界矛盾

- **原則**: `evaluation-kernel-experiments-e61-e66.ja.md` では、Kernelは純粋な評価（pure Evaluation）と任意の副作用（optional Effect）に分かれ、「ordinary readはwriteを必要としない」と規定しています。
- **矛盾**: 同実験のレビュー文書（`e61-e66-acceptance-rereview.md`）において、Effect適用が拒否されるケース（stale/incomplete）の挙動について、「`result_write_count=1`（ResultをDBに永続化する）」という **明確な副作用（Write）をEvaluation段階で発生** させています。その上で「Effect適用段階は別だから、evaluationがstateを変更しないことと矛盾しない」と論理を正当化しており、純粋であるべき評価フェーズと副作用の境界・責務が概念的に破綻しています。

## 3. トランザクション境界とSpanner対応の「オーバークレーム」

- **原則**: `repository-kernel-and-backend-contract.ja.md` などで、Repository Kernelは「Spannerの強いトランザクションやexternal consistencyを利用可能」とし、分散マルチライター環境でのアトミック性を前提とした抽象化を行っています。
- **矛盾**: しかし独立監査文書（`e25-e30-plan-review.md`）では、「SQLiteによるE29実験でコンカレンシーやマルチライターアトミック性を実証した」という主張は **OVERCLAIM（過大な主張）として明確に棄却** されています。実際の検証がSQLite単体に留まるにもかかわらず、基本設計の文脈では「Spannerの分散トランザクションで解決可能」という未検証の前提が事実であるかのように扱われており、アトミック性保証の証明に重大な飛躍が生じています。

## 4. 「Canonical Identity Data（正本）」の所在における概念の消失

- **原則**: `semantic-experiments-e1-e15.ja.md` では、「DirectoryやGraphQLなどはMaterialized Viewであり、canonical Identity Dataではない」と定義し、システムのどこかに正本となるアイデンティティデータが存在することを前提としています。
- **矛盾**: しかし `licium-minimal-data-model.md` において、「CoreはIdentityを概念として持たない（単なる多値二項構造）」とされ、さらに「Protocol components SHALL NOT own canonical identity data」とも規定されています。CoreもIdentityの正本を持たず、Protocol側も持てない仕組みであるため、アーキテクチャ上 **「Identityの正本」が存在し得る場所がシステムから完全に消失** しています。

## 5. GC（物理削除）のライフサイクル方針の衝突

- **原則**: 初期プロトタイプであるE31-E35実験（`PLAN-E31-E35.md` 等）では、「retention/backup/GCをTDDする」としており、競合に敗れた敗者Root（loser Root）の物理削除をRepository Kernelの要件として組み込み実装しています。
- **矛盾**: しかし、後に修正された `repository-kernel-and-backend-contract.ja.md` では方針が一転し、「通常operationはcanonical GC-freeとする」「conflict Rootはvalidな状態であり保持してarchive/restoreできる」と再定義されています。初期の「積極的な物理削除」の設計と、後付けの「競合Rootも削除せず保持する（GC-free）」というライフサイクル方針が、仕様全体の中で整理・統合されずに衝突したまま残存しています。
