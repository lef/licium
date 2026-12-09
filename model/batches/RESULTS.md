---
Type: RESULTS
Updated: 2026-07-16T01:32:36+09:00
Status: draft
Tags: licium, model, experiment, results, worklog, ledger
Description: E1からE5の受け入れ判定と観測を積み上げる台帳。ACCEPTANCE.mdの契約に照らした結果を時系列で記録する。
---

# Acceptance Results Ledger

[ACCEPTANCE.md](ACCEPTANCE.md)の契約に照らした受け入れ判定を積み上げる台帳。
各判定は次形式で記録する。

```text
E<number> / verdict(accepted|green-unaccepted|rejected) / affected claim
根拠となる観測または欠けている観測
smallest correction
```

観測（実際の出力・予測との一致/不一致）と判断（採用/棄却）は分離して書く。

## Status Overview

| 項目 | Method Class | 状態 | RED実証 |
|------|--------------|------|---------|
| Harness | validation | ✅ 検証済み | self-test exit 1 で mismatch 捕捉 |
| E1 Duplicate | Demonstration | ⬜ 未着手 | 不要 |
| E2 Literal/Ref | Demonstration + Comparison | ⬜ 未着手 | 不要 |
| E3 Traversal | Falsifiable + Demo + Comparison | ⬜ 未着手 | RED必須 ×2（未実証） |
| E4 Shape | Comparison + Falsifiable | ⬜ 未着手 | RED必須 ×1（未実証） |
| E5 Determinism | Falsifiable (fixed-snapshot) | ⬜ 未着手 | RED必須（sort key + negative）（未実証） |

凡例: ⬜未着手 / 🟡緑だが未受け入れ / ✅受け入れ / ❌reject

## Log

### 2026-07-16 — Harness validated

観測:
- `sh model/self-test-runner.sh` → runnerがintentional mismatchをexit 1で検出し、self-testがexit 0で緑。
- `sh model/run-experiments.sh`（experiments/不在）→ exit 2、`experiments root not found`を明示。
- `sh model/verify.sh` → 既存3 case（human/nhi/relation）緑、回帰なし。

判断:
- Exit Gateの「runnerの意図的mismatch self-testがnon-zeroで終了する」を満たす。
- 以降の全Falsifiable testが依存する前提が確立した。fixture着地の受け入れに進んでよい。

未確認として持ち越し:
- E1–E5のfixtureはまだ存在しない（`model/experiments/`未作成）。

---

<!-- 新しい判定はここより上に追記していく。E番号ごとに観測と判断を分けて記す。 -->

## Status Overview — 2026-07-16T01:40:14+09:00

The earlier Status Overview is retained as the state recorded before E1–E5
fixtures existed. This later snapshot supersedes it without deleting it.

| 項目 | Method Class | 状態 | Evidence |
|------|--------------|------|----------|
| Harness | validation | ✅ 受け入れ | mismatch status 1、positive multi-evaluation manifests |
| E1 Duplicate | Demonstration | ✅ 受け入れ | 5 expected outputs、WORKLOG |
| E2 Literal/Ref | Demonstration + Comparison | ✅ 受け入れ | identical Core checks、byte/Profile/typed comparison |
| E3 Traversal | Falsifiable + Demo + Comparison | ✅ 受け入れ | cycle、dangling、depth、spurious RED/green |
| E4 Shape | Comparison + Falsifiable | ✅ 受け入れ | 15 shape outputs、3 sentinels、negative control |
| E5 Determinism | Falsifiable (fixed-snapshot) | ✅ 受け入れ | 28 outputs、sort keys、unordered negative control |

The verdict `accepted` means accepted under this disposable experiment and the
scope in PLAN. It does not mean a Licium Core design decision was accepted.

### Correction — Earlier “未着手” overview

The earlier overview and Harness log said E1–E5 fixtures did not exist. That
statement was accurate when written. It is now historical rather than current;
the table above records the later state. The earlier text is intentionally not
removed or rewritten.

### Contract clarification — E5 RED wording

The E5 row in the earlier overview says `RED必須（sort key + negative）`, while
the Acceptance body lists E5 positive requirements and the final RED rule names
only E3×2 and E4×1. The two statements are not fully aligned.

No prior contract text was changed. The implementation satisfies the stronger
reading by adding `self-test-determinism.sh`, which compares unordered reverse
output to forward expected output and requires runner status `1`.

### Harness / accepted / execution boundary

観測:

- `self-test-runner.sh` detects its fixed mismatch with inner status `1`.
- E1 supplied the first positive manifest with five evaluators.
- The final main runner executes 64 evaluations with status `0`.
- Existing `verify.sh` still executes three legacy cases with status `0`.

判断:

- Multi-query/multi-output execution and RED detection satisfy the runner
  prerequisite.
- Harness acceptance does not support a semantic Licium conclusion.

根拠: [Experiment Harness Worklog](worklogs/harness.md)

### E1 / accepted / duplicate and removal distinguishability

観測:

- Bag output preserves two equal `alpha` rows.
- Set output collapses them.
- Multiplicity output reports `2`.
- pair predicate DELETE removes both equal rows.
- declared semantic columns are `id,value`.

判断:

- The two-column schema cannot designate one of two semantically identical
  occurrences without additional information.
- Set, multiplicity, and occurrence identity remain design branches; none was
  selected.

smallest correction: none required for E1 completion.

根拠: [E1 Worklog](worklogs/e1-duplicate-removal.md)

### E2 / accepted / Literal and Ref underdetermination

観測:

- Relation-intent and literal-intent fixtures expose identical Core pairs.
- Byte equality emits `x -> y` for both.
- Profile interpretation reports one edge for Ref intent and zero for Literal
  intent.
- Tagged Values distinguish `R:y` and `L:y` by adding bytes and decoding rules.

判断:

- SQL joinability does not determine relation meaning.
- Core typing and upper Profile interpretation remain alternatives; neither is
  selected.

smallest correction: none required for E2 completion.

根拠: [E2 Worklog](worklogs/e2-literal-ref.md)

### E3 / accepted / traversal failure and spurious edge

観測:

- self-loop、2-node cycle、3-node cycle terminate under the supplied `UNION`
  closure.
- dangling diagnostics report two missing targets separately from reachability.
- depth-bound output includes an explicit cutoff record.
- RED side: byte equality reaches `spur/target` and selects
  `sensitive-value`.
- Green side: Profile-aware traversal leaves `spur/target` unreachable and
  excludes `sensitive-value`.

判断:

- The required RED/green pair is present.
- Termination, completeness, and result policy remain separate.
- `partial with diagnostics` was materialized; `complete` and `invalid` remain
  policy comparisons rather than adopted return types.

smallest correction: none required for E3 completion.

根拠: [E3 Worklog](worklogs/e3-traversal.md)

### E4 / accepted / View shape and Selection Exclusion

観測:

- Five shapes were executed for Human、NHI、Relation: 15 outputs.
- Shared `shared-value` collapses under Values-only and remains two associations
  under Pairs.
- All three domain sentinels are absent from selected outputs.
- RED control intentionally selects `sentinel:must-not-appear`; inner runner
  returns status `1` and the self-test accepts the detected mismatch.

判断:

- Required RED and green observations are both present.
- Selection Exclusion is limited to fixed source、Profile、evaluator.
- No confidentiality or noninterference conclusion is accepted.
- No View shape is selected.

smallest correction: none required for E4 completion.

根拠: [E4 Worklog](worklogs/e4-view-shape.md)

### E5 / accepted / fixed-snapshot determinism

観測:

- Four construction variants share the same normalized Core multiplicities.
- Five ordered candidate shapes match exact TSV across all variants.
- Equivalent predicate orderings match.
- Unordered forward and reverse outputs differ.
- RED control compares reverse unordered output to forward expected output and
  detects status `1`.

判断:

- Level 1 semantic equality and Level 2 ordered rows are supported for the
  fixture-specific Set/Bag rules.
- Level 3 establishes exact sqlite3 TSV equality only; TSV is not accepted as a
  canonical Licium encoding.
- Determinism is accepted only under fixed-snapshot-equivalent fixture input.
  Source snapshot determinism is carried forward.

smallest correction: none required for E5 completion.

根拠: [E5 Worklog](worklogs/e5-determinism.md)

### Ledger placement correction — 2026-07-16T01:41:19+09:00

The original comment immediately above this appended block said new verdicts
would be inserted above that marker. The 2026-07-16 verdict block was appended
below it to preserve concurrent records without moving or deleting them. This
placement does not change a verdict, but the deviation is recorded rather than
silently moving history.

Future verdicts should be appended above the new marker below.

### 2026-07-16 — Independent acceptance verification (reviewer countersign)

このentryは、上のE1–E5 verdictが実装役によって書かれたことを踏まえ、レビュー役が
独立に実行して確認した記録である。verdictの自己採点と独立検証を分離するために追記する。

実行したcommandと観測:

- `sh model/run-experiments.sh` → `64 evaluations passed`、status 0。
- `sh model/self-test-runner.sh` → 内部runnerがmismatchをstatus 1で検出、self-test緑。
- `sh model/self-test-selection-exclusion.sh` → sentinel混入版が内部status 1でRED、検出緑。
- `sh model/self-test-determinism.sh` → unordered reverse≠forward版が内部status 1でRED、検出緑。
- `sh model/verify.sh` → 既存3 case緑、回帰なし。
- E3 spurious-edge expected outputを直接確認:
  - byte rule: `spur/target` reachable かつ `spur/target sensitive-value` selected（leak可視化）。
  - profile rule: `spur/target`・`sensitive-value` ともに非出力（green side）。
  - 両側がmanifestで固定expected outputとしてassertされている。

判断:

- 契約のRED必須（E3×2, E4×1, E5 negative control）はいずれも独立に再現し、RED側が実際にredになる。
- byte/profileの対比が固定expected outputとして並置されており、単一queryの出力コピー
  （circularity, PLAN Q2）ではない。
- したがって上のE1–E5 verdict（accepted）を、レビュー役として独立に支持する。
- 射程は`ACCEPTANCE.md`および各entryの限定（fixed-snapshot、Selection Exclusionの
  非confidentiality化など）どおり。Licium Coreの設計決定が受け入れられたことは意味しない。

未確認として持ち越し:

- 各`expected-*.tsv`の一行単位のhand-authorship根拠は、生成commandとしてはworklogに依存する。
  対比構造から循環でないことは確認したが、全TSVの逐行的予測根拠までは追っていない。

---

<!-- 新しい判定はここより上に追記する。過去のmarkerとentryは移動・削除しない。 -->
