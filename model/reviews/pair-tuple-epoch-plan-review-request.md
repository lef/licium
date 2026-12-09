---
Type: REVIEW-REQUEST
Updated: 2026-07-17T07:31:00+09:00
Status: draft
Tags: licium, model, pair, tuple, epoch, gc-free, experiment-plan, review
---

# Pair／Tuple and GC-free Epoch Experiment Plan Review Request

## Review Target

- `model/PLAN-PAIR-TUPLE-EPOCH.md`
- `model/PLAN-E36-E40.md` の `Execution-order correction`

## Context

Licium は database そのものではなく、Identity の論理モデルと状態遷移 engine を、交換可能な storage backend 上で実現することを目指している。

現在の最大の設計判断は次の二点である。

1. canonical atom を `(ID, Value)` Pair とするか、`(Entity, Attribute, Value)` Tuple とするか。
2. routine GC を core に導入せず、append-only Epoch、Cut Root、complete checkpoint、immutable sealed archive、次 Epoch への bootstrap で有限な active storage を実現できるか。

Rust 実装 E36–E40 は、この二点の cheap experiment が終わるまで延期した。

## Reviewer Instructions

read-only reviewer として計画を評価すること。対象計画や既存文書は変更しないこと。

回答全文は、画面 scrollback からの欠落を避けるため、次の新規ファイルへ CS-MD で保存すること。

`model/reviews/pair-tuple-epoch-plan-review.md`

レビューでは最低限、次を評価すること。

1. Pair と Tuple が相互 encode 可能であるにもかかわらず、PT1–PT5 が hidden complexity を比較して設計判断を変え得るか。
2. fixture が Pair に有利な語彙や構造を暗黙に前提としていないか。
3. mandatory semantic IDs、reification、index、write amplification、retraction、provenance、conflict、Identity Context、Delegation、backend mapping を十分に比較できるか。
4. PT5 の選択肢と判定条件が、先に Pair を正解と決める循環になっていないか。
5. ER1–ER4 が routine GC を別名で導入していないか。
6. sealed archive が canonical history であること、checkpoint completeness、old Epoch への hidden dependency、late operation、restore、audit を反証可能な形で検査できるか。
7. SQLite fixture から Spanner／generic KVS への portability について、実験で言える範囲を越えていないか。
8. TDD、append-only failure record、jj commit discipline、tool boundary、exit gate が実際に実行可能か。
9. 欠けている最小 counterexample、negative control、completion evidence があるか。
10. 768 行という計画の規模が実験の独立性と reviewability を損なっていないか。

## Required Review Format

冒頭に次のいずれかの総合判定を書くこと。

- `妥当`
- `条件付きで妥当`
- `要修正`
- `棄却して再設計`

各指摘は次の形式にすること。

```text
<対象ID> / <high|medium|low> / <短い題名>
問題:
反証例または根拠:
最小修正:
```

計画の価値を褒めるだけではなく、結論を変え得る欠陥を優先すること。実験で検証できない設計思想上の異論は、実験欠陥と分けて記載すること。

既存ファイルを変更していないことを末尾で明記すること。
