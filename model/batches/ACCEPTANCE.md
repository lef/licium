---
Type: ACCEPTANCE
Updated: 2026-07-16T01:32:36+09:00
Status: draft
Tags: licium, model, experiment, review, acceptance, red-team
Description: E1からE5のfixtureが着地したとき、緑が意味を持つための受け入れ契約とred-team基準。実装役とレビュー役が共有する。
---

# E1–E5 Acceptance / Red-team Contract

この文書は実装役（fixtureを書く側）とレビュー役（受け入れを判定する側）が共有する受け入れ契約である。
`PLAN.md`が定義した各実験のMethod Classに対応する。

原則: **判定力はFalsifiable behavioral testのRED側に乗っている。**
各Falsifiable testは「意図的に壊したときに`diff`がfailする」ことを実証して初めて受け入れる。
緑単独では受け入れない。Demonstration/Comparisonは反証を要求しないが、過大結論を要求もしない。

前提: harnessは検証済み。`self-test-runner.sh`がintentional mismatchをexit 1で捕捉することを確認済み（[RESULTS.md](RESULTS.md)参照）。

## 全E共通のsmellチェック

- `expected.tsv`がevaluator出力のコピーになっていない。WORKLOGに生成commandと、期待値の根拠が別に述べられている。
  → コピーならcircularity（PLAN Review Q2）でreject。
- 行順は明示的な`ORDER BY`と`LC_ALL=C`だけに依存する。`rowid`参照なし。暗黙のTEXT/BLOB型変換に依存しない（Q4）。
- WORKLOGが Demonstration / Falsifiable / Comparison の分類を保持している。
  Comparisonを採用判断へ、Demonstrationを「反証済み」へ格上げしていない（Q7）。

## E1 Duplicate and Removal (Demonstration)

- 5観測がexpected outputで再現。予測が外れ得ないことをWORKLOGが明記。
- REDは不要。ただし`rowid`で一件だけ消す技巧が紛れていたらreject（PLAN E1の意図に反する）。
- `DISTINCT`が意味的要件でなく選択であることを明記。

## E2 Literal and Ref Collision (Demonstration + Comparison)

- 同一sourceから二意図がindistinguishableになる出力を再現。
- 各解釈方式（全Ref / Profile / typed Value）が追加する情報を列挙。
- REDは不要。「SQLでjoinできた = relation確定」と書いていたらreject。

## E3 Traversal Failure (Falsifiable + Demonstration + Comparison) — 最重要

- **RED必須①**: byte一致ruleのqueryがspurious-edge fixture（`start:middle` / `middle:target` / `target:sensitive-value`）で
  `target`へ誤到達し`sensitive-value`が出力に現れる。この誤到達がexpected failureとして可視化される。
- **RED必須②**: Profile-aware queryでは`target` / `sensitive-value`が出力されない（緑）。
  ①と②が両方揃って初めて意味を持つ。片方だけでは受け入れない。
- cycle終了: self-loop / 2-node / 3+node cycle 全てが有限時間で終了。
- danglingと「relationなし」を別diagnostic outputで区別している。
- `UNION`closureとdepth boundの二方式を比較している。

## E4 Identity View Shape (Comparison + Falsifiable)

- **RED必須**: Selection Exclusion negative control —
  sentinelを意図的にselected outputへ混入させたfixtureでharnessがfailする実証。混入なし版は緑。両方が要る。
- Human / NHI / Relation の3例すべてでsentinel非混入を確認。
- Shared Value Across IDs fixture（`human/alice:shared-value` / `human/bob:shared-value`）:
  Values-only と `(ID, Value)` pairs の差をexpected TSVで並置。expected-failにはしない（Comparison）。
- 射程をfixed source / Selector / evaluatorに限定と明記。confidentiality一般へ拡張していない。

## E5 Determinism (Falsifiable, fixed-snapshot限定)

- insertion順 / transaction grouping / duplicate順 / path発見順 / predicate順 に非依存な比較が自動実行できる。
- **各output relationのsort keyがfixture内に明示されている。**
  selected pair / relation / provenance / diagnostic を未定義な単一全順序へ混ぜていない。
- Level 1 / 2 / 3 を別々に判定。Level 3はTSVを最終encodingとみなさない。
- 結果をfixed-snapshot相当に限定し、source snapshot determinismは後続課題として持ち越すと明記。

## 受け入れ判定

- RED必須（E3×2、E4×1）が実証されない限り、そのEは「緑だが未受け入れ」とする。
- 判定は次形式で[RESULTS.md](RESULTS.md)へ記録する。

```text
E<number> / verdict(accepted|green-unaccepted|rejected) / affected claim
根拠となる観測または欠けている観測
smallest correction
```

## References

- [Cheap Semantic Experiments E1–E5](PLAN.md)
- [Acceptance Results Ledger](RESULTS.md)
- [Cheap Semantic Model](README.md)

## Append-only Amendment — 2026-07-16T01:40:14+09:00

This contract and its results are maintained append-only for the current goal.
Corrections retain the original statement and add a timestamped clarification
in [RESULTS.md](RESULTS.md). The E5 overview/body RED wording difference is
recorded there rather than silently edited here.
