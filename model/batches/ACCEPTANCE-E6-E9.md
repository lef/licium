---
Type: ACCEPTANCE
Updated: 2026-07-16T02:07:55+09:00
Status: draft
Tags: licium, model, experiment, acceptance, red-team, e6, e7, e8, e9, contract
Description: PLAN-E6-E9.mdに対する実装前Acceptance/red-team契約。per-E required observation、RED/GREEN、negative-control failure identity、独立照合範囲、rejectable overclaim、回帰・countersign commandを固定する。作成後はappend-only。
---

# E6–E9 Acceptance / Red-team Contract

## Status and Authority

- 作成時点: fixture実装前（Staged Workflow step 5）。対応fixture、runner拡張、self-test、WORKLOGはまだ存在しない。
- Source of truth: [PLAN-E6-E9.md](PLAN-E6-E9.md) 本文（working copy `@ = lnzvxmnw 6c0b70a1`, `Updated: 2026-07-16T02:00:00+09:00`）と [E6–E9 Plan Review](reviews/e6-e9-plan-review.md)（判定 `妥当`）。
- この契約は作成後 **append-only** に切り替える。誤りは元文を残し、timestamp付きCorrectionを追記する。
- 受け入れの意味: 本契約の充足は、破棄可能な実験batchとnarrow fixture上の観測の受け入れである。Licium Core設計、operation/Profile/envelopeのCore採用、Rust実装、backend schema、public releaseの承認ではない。semantic branchの採用権はUserのみが持つ。

## Method-class Principle (preserve this distinction)

各評価項目は次の三種を混同せずに扱う。

```text
Demonstration:
    採用したschema/query/解釈規則から構成的に必ず得られる限界または性質。
    実行結果が予測に反することはない。判定力の源ではない。

Comparison:
    複数候補の情報損失を固定出力で並べる。観測だけでは採用候補を決めない。

Falsifiable negative control:
    GREEN evaluatorの不変条件を意図的に破ったとき、harnessが固定markerで失敗する。
    E6–E9のfalsifiable判定力はこのnegative controlに置く。RED positive output
    （棄却候補が不変条件を破ることの可視化）はDemonstrationであり、negative controlと
    同一視しない。
```

RED positive output（main manifest内の固定expected TSV）とnegative control self-test（GREEN破壊の検出）を、契約上つねに別物として記録する。

## Global Required Observations

- `run-experiments.sh` 1本のPOSIX `sh` commandでE1–E9を実行でき、E1–E5の64 evaluationsが回帰しない。
- legacy `verify.sh` の3 casesが回帰しない。
- 各output relationは別evaluationとしてmanifest登録し、sort keyをSQL内に明示する。SQLiteの挿入順・`rowid`に依存しない。`LC_ALL=C`。
- E4 Selection Exclusionのnarrow invariant（non-selected sensitive Valueがselected outputへ出ない）を、E9のoutput relations（`diagnostics.tsv`, `inputs.tsv`を含む）まで含めて回帰確認する。sentinel Valueそのものをdiagnostics/inputsへ複製しない。
- 各Falsifiable negative controlは「任意の失敗」で緑にしない。inner runnerが exit `1` を返し、かつ当該negative controlに固有の evaluation名/固定markerの不一致を報告した場合のみ、outer self-testを緑とする。

## E6 — Independent Assertion and Retraction

### Required observations

1. 異なるsource（source-a / source-b）と同一source（source-aの二assertion）の両方で独立retractionを比較できる。
2. `pair` / `source count` / `assertion occurrence` / `operation target` の各候補が区別できる情報を、固定出力で列挙できる。
3. operation identityが entry identityの単なるrenameである場合と、履歴上のaction identityとして異なる場合を説明できる。
4. invalid target policy（nonexistent target、double retraction、duplicate retract、pair-only retract）を未決定のまま明示する。決定しない。
5. logical retractionを物理削除/GCと同一視しない。

### RED / GREEN (all pinned; RED positive outputs are Demonstrations)

```text
CROSS-SOURCE RED:
    fixture op-1..op-4 のうち op-3（source-a が op-1 をretract）適用後のcheckpointで、
    pair-wide DELETE model のViewから x:y が消える。
    expected: x:y 不在。

CROSS-SOURCE GREEN:
    同一checkpointで operation-target model は source-b 由来の x:y を保持する。
    expected: x:y 存在（active assertion = {op-2}）。

FINAL GREEN:
    op-4（source-b が op-2 をretract）適用後のcheckpointで operation-target model の
    Viewから x:y が消える。
    expected: x:y 不在（active assertion = {}）。

SAME-SOURCE RED (single concrete observable — NOT a disjunction):
    fixtureは source-a が x:y を二回assertする（active assertion 2件）。
    pinした source-count model は retraction を (id, value, source) だけで表現し、
    per-occurrence handle を持たない。したがって単一の retract は (pair, source) 集約を
    クリアし、active-count は 2 -> 0 になり、x:y が View から消える。
    expected: active-count 0、x:y 不在（本来は1件残り x:y 存在であるべき）。
    注: active-count を 2 -> 1 へdecrementする変種は、Viewが正しく出てしまい occurrence
    識別の欠如を隠すため、この RED では採用しない。decrement変種は E6 Comparison として
    別記録し、RED expected output には使わない。

SAME-SOURCE GREEN:
    operation-target model では op(assert#1) を一意にtargetして retract し、
    active assertion = {assert#2} が残る。
    expected: active assertion 1件、x:y 存在。
```

### Negative-control failure identity

```text
self-test: model/self-test-e6-independent-retraction.sh
target:    operation-target GREEN evaluator へ pair-wide 除去挙動を混入させた control fixture
require:   inner run-experiments.sh exit 1
marker:    "not ok e6-negative-pair-wide (output mismatch)"
green iff: 上記 exit 1 かつ 上記 marker を報告したときのみ outer self-test 緑
```

### Expected-output independent-check scope

reviewerは全TSVの逐語監査は行わない。最低限、CROSS-SOURCE RED（x:y不在）とSAME-SOURCE GREEN（1件残存）の各expected TSVを、PLAN predictionから独立に導出して照合する。

### Rejectable overclaims

- operation ID / occurrence ID を Core第三列またはCore primitive採用と記す。
- E6でSet/Bag/occurrenceのいずれかを採用したと記す。
- logical retractionを物理削除の意味へ拡張する。
- SAME-SOURCE REDのdecrement変種を「independent retraction可能」の証拠として使う。

## E7 — Operation, View, and Snapshot

### Required observations

1. checkpoint c0..c5 ごとのexpected Viewと、その根拠となるactive assertionsを並置できる。
2. View equality / history equality / snapshot reference equality を別relationで比較できる。
3. replayに必要なoperation orderがfixtureの明示列で固定され、挿入順・`rowid`に依存しない。
4. snapshot reference equality は fixture checkpoint label（metadata）の比較に限定し、snapshot identity/freshness/backend transaction semantics を決めない。
5. retention/GC は replay可能性への制約として記録するだけで、実験内で物理削除しない。

### RED / GREEN

```text
RED (Demonstration):
    current-state-only fixture へ過去 c1 を要求すると、現在値を返すか復元不能になる。
    expected: 明示的 "unavailable" diagnostic か、c1≠current の可視化。
    禁止: current View を過去 snapshot として silent に返す（後述 negative control で検出）。

GREEN (constructive demonstration):
    append-only operation fixture が c0..c5 の事前expected View をすべて再構築する。
    明示順序の fold から構成的に得られる。falsifiable判定力は下の negative control に置く。

SEPARATION:
    明示した Set-collapse 下で history-a と history-b の
    current View equality = true、history equality = false。
    occurrence/multiplicity branch では別判定として残し、Licium一般へ拡張しない。
```

`Set-collapse` は fixture parameter として明示する。

### Negative-control failure identity

```text
self-test: model/self-test-e7-snapshot-replay.sh
target:    historical checkpoint 要求へ current View を返す evaluator
require:   inner run-experiments.sh exit 1
marker:    "not ok e7-negative-current-for-historical (output mismatch)"
green iff: 上記 exit 1 かつ 上記 marker を報告したときのみ緑
```

### Expected-output independent-check scope

最低限、c3（op-3 適用後）の expected checkpoint View と、SEPARATION の history-equality=false 行を、PLANから独立に照合する。

### Rejectable overclaims

- snapshot identity/freshness/transaction/concurrency を決定したと記す。
- checkpoint fold の GREEN を falsifiable な結果と記す（negative controlがfalsifiable要素）。
- Set-collapse 下の View equality を occurrence/multiplicity branch へ一般化する。
- Liciumを event sourcing system として確定したと記す。

## E8 — Profile Identity, Version, and Replay

### Required observations

1. 同じ source snapshot で Profile version だけが結果を変える。
2. identity-only / identity+version / content 参照の情報差を固定出力で比較できる。
3. pinned identity/version 下の content substitution を required Comparison として再現できる。
4. parameters（start ID または purpose）の差を Profile version 差へ混ぜない。
5. missing / unknown version / label-content conflict を別 diagnostic として観測できる。
6. Profile registry / 署名 / trust / distribution を後続へ残す。ProfileをCore第三列へ暗黙に取り込まない。

### RED / GREEN

```text
RED (Falsifiable prediction):
    v1 result を identity-only/latest 解決で replay すると v2 result へ変化する
    （latest=v2 のとき target 到達→非到達）。
    expected: v1 expected と不一致、v2 相当の出力。

GREEN:
    recorded identity/version による replay が v1 expected result と一致する。

CONTENT-SUBSTITUTION COMPARISON (required):
    同じ Profile identity/version label のまま content を v1相当→v2相当へ差し替えると、
    identity/version 参照だけの evaluator は置換を検出できない（出力不変）。
    content bytes または fixture content identity を比較対象に加えた evaluator だけが差を観測する。
    expected: label-only 出力は substitution 前後で同一、content-aware 出力は相違。
```

### Negative-control failure identity

```text
self-test: model/self-test-e8-profile-replay.sh
target:    missing / conflict Profile を byte-equality rule へ silent fallback する evaluator
require:   inner run-experiments.sh exit 1
marker:    "not ok e8-negative-silent-fallback (output mismatch)"
green iff: 上記 exit 1 かつ 上記 marker を報告したときのみ緑
           （explicit diagnostic expected output との差として検出）
```

### Expected-output independent-check scope

最低限、RED（identity-only/latest が v2 相当へ変化）と CONTENT-SUBSTITUTION の label-only 不変行を、PLANから独立に照合する。

### Rejectable overclaims

- Profile identity/version/content のいずれかを Core採用または canonical Profile encoding 確定と記す。
- silent fallback を許容可能と記す。
- content-identity 導入を「置換検出の確定解」と記す（canonical encoding は未決定として残す）。

## E9 — Result Envelope and Completeness

### Required observations

1. 同じ selected pairs を返す complete / partial / invalid の三状態を再現する。
2. shape ごとに失われる情報を expected output で並置する（5 候補 shape）。
3. `selected` / `relations` / `diagnostics` / `status` / `inputs` を別 relation として sort できる。
4. **`status` は fixture の正解 label ではなく、E3 の dangling/cutoff signal と E8 の Profile-resolution signal から evaluator が導出する。** fixtureが与えてよいのは source / Profile / parameters / 解決条件までで、`complete|partial|invalid` label 自体を evaluator 入力にしない。
5. partial を成功/error/別typeのどれにするか決めない。result envelope と Identity View の同一性を同一視しない。
6. input references を落とすと、どの snapshot と Profile で評価したかを result 単独から復元できないことを示す。

### RED / GREEN

```text
RED (Demonstration):
    selected-only shape で complete と partial（または invalid）が byte-identical になる。
    expected: 三 fixture の selected.tsv が同一 bytes。

GREEN:
    status（導出）+ diagnostics を分けると三 class が区別される。
    GREEN は complete|partial|invalid という語彙採用を意味しない。区別保持能力のみを示す。
```

### Negative-control failure identity

```text
self-test: model/self-test-e9-result-envelope.sh
target:    dangling/cutoff signal を無視して status 導出を壊し、
           partial fixture を complete とする evaluator
require:   inner run-experiments.sh exit 1
marker:    "not ok e9-negative-partial-as-complete (output mismatch)"
green iff: 上記 exit 1 かつ 上記 marker を報告したときのみ緑
```

### Expected-output independent-check scope

最低限、selected-only RED（三 fixture 同一 bytes）と、partial fixture の導出 status = `partial`（complete でない）を、PLAN prediction から独立に照合する。加えて reviewer は、status が fixture 入力 label ではなく E3/E8 signal から導出されていることを、evaluator SQL を読んで確認する。

### Rejectable overclaims

- `status` を fixture の宣言 label から echo して GREEN と記す（→ reject、circularity）。
- `complete|partial|invalid` 語彙を Core return type 採用と記す。
- result envelope の候補列（inputs 等）を result の正式 schema と記す。
- relation/provenance を envelope へ含めるか外部 trace へ置くかを決定済みと記す。

## Exit-level Acceptance Requirements

次をすべて満たしたとき E6–E9 batch を受け入れる。

1. Opus 等による実装前 plan review と再評価が記録されている（[review](reviews/e6-e9-plan-review.md) = `妥当`）。
2. 本 Acceptance 契約が fixture 実装前に固定されている（本ファイル）。
3. `sh model/run-experiments.sh` 1本で E1–E9 を実行、status 0、E1–E5 の 64 evaluations が回帰しない。
4. `sh model/verify.sh` の 3 legacy cases が回帰しない。
5. 各 E に CS-MD WORKLOG があり prediction / actual / observation / judgment が分離されている。
6. E6: cross-source と same-source の独立 retraction、pair-wide RED、SAME-SOURCE RED（active-count 2→0 の pinned observable）が再現されている。
7. E7: 全 checkpoint 再構築、View/history/snapshot-reference equality の分離が再現されている。
8. E8: identity-only/latest RED、recorded version GREEN、content-substitution comparison、missing/conflict diagnostic が再現されている。
9. E9: 同一 selected data の complete/partial/invalid が区別され、**`status` が E3/E8 signal から導出され（fixture 宣言 label ではない）**、partial-as-complete negative control が失敗する。この derive-not-declare は Exit-level 要件であり、body だけでなくこの gate で明示的に検査する。
10. E4 Selection Exclusion narrow invariant が E9 output relations を含めて回帰していない。
11. 4 つの negative control（E6/E7/E8/E9）が、各固有 marker と inner status `1` で失敗を検出している（任意失敗は不可）。
12. reviewer が fresh process で全 command を独立再実行し、`RESULTS-E6-E9.md` へ countersign を追記している。
13. `EXIT-AUDIT-E6-E9.md` が各 gate を command / output / WORKLOG へ対応づけている。
14. operation log / Profile version / result envelope を Core 採用決定と誤記していない。canonical bytes / content identity / real concurrency / retention / GC は未決定なら次 batch へ残っている。

## Regression Commands (E1–E5 must not regress)

```sh
sh model/run-experiments.sh          # 期待: (64 + E6–E9 分) evaluations passed, status 0
sh model/verify.sh                   # 期待: 3 cases passed, status 0
sh model/self-test-runner.sh         # E1–E5 harness self-test, 緑
sh model/self-test-selection-exclusion.sh   # E4 negative control, 緑
sh model/self-test-determinism.sh    # E5 negative control, 緑
```

E1–E5 分の回帰確認として、`run-experiments.sh` の manifest 行のうち E1–E5 subset を `awk` で独立計数し、`64` を維持していることを確認する（総数は 64 + E6–E9 分）。

## Independent Reviewer Countersign Commands

reviewer は fresh process から少なくとも次を実行し、command / status / 主要 RED/GREEN の直接観測 / 未確認範囲を記録する。

```sh
sh model/run-experiments.sh
sh model/verify.sh
sh model/self-test-e6-independent-retraction.sh
sh model/self-test-e7-snapshot-replay.sh
sh model/self-test-e8-profile-replay.sh
sh model/self-test-e9-result-envelope.sh
```

self-test 名が実装で変わった場合、本契約への Correction 追記でのみ変更を確定する（PLAN 本文ではなく Acceptance が self-test 名の source of truth）。

## Ledger Append Rule (RESULTS-E6-E9.md)

- `RESULTS-E6-E9.md` は常に時系列で **末尾（chronological-at-bottom）** へ append する。insert-above marker を置かない。過去 entry を移動・削除しない。
- implementation verdict を先に追記し、reviewer countersign は必ずその後の独立した timestamp entry にする。
- 誤りは元 entry を残し、timestamp 付き Correction を末尾へ追記する。

## Rejectable Overclaims (global)

- experiment batch 受け入れを Licium Core / Rust / backend schema / protocol / public release の承認と記す。
- narrow fixture 上の観測を Licium 一般へ無限定に拡張する。
- Demonstration（構成的 GREEN, RED positive output）を falsifiable な結果と記す。falsifiable 要素は negative control。
- TSV を canonical Licium encoding と記す。
- private repository 外への移動 / 公開 commit への copy / public remote への push を、User の明示許可と公開手順なしに行う。

## Implementation Handoff Checklist (author later; do NOT implement here)

この契約を満たすために実装役が後で作る成果物（本タスクでは作成しない）。

- [ ] `experiments/e6-independent-retraction/` … source（op log 明示列）、pair-wide / source-count / occurrence / operation-target の各 evaluator、CROSS-SOURCE と SAME-SOURCE(2→0) の expected TSV、manifest（per-relation sort key）。
- [ ] `experiments/e7-operation-view-snapshot/` … c0..c5 checkpoint evaluator、history-a/b と Set-collapse parameter、View/history/snapshot-reference equality の別 relation、expected TSV、manifest。
- [ ] `experiments/e8-profile-version-replay/` … v1/v2 profile fixture、identity-only/latest・recorded・content の各 evaluator、content-substitution fixture、expected TSV、manifest。
- [ ] `experiments/e9-result-envelope/` … complete/partial/invalid の三 source、5 候補 shape evaluator、E3/E8 signal から `status` を **導出** する evaluator（label 入力禁止）、selected/relations/diagnostics/status/inputs の別 TSV、manifest。
- [ ] negative-control fixtures と self-test scripts:
      `self-test-e6-independent-retraction.sh` (marker `e6-negative-pair-wide`),
      `self-test-e7-snapshot-replay.sh` (marker `e7-negative-current-for-historical`),
      `self-test-e8-profile-replay.sh` (marker `e8-negative-silent-fallback`),
      `self-test-e9-result-envelope.sh` (marker `e9-negative-partial-as-complete`)。各 inner status `1` + 固有 marker。
- [ ] `run-experiments.sh` を後方互換で拡張（E1–E5 の 64 evaluations と legacy 3 cases を継続実行）。
- [ ] `worklogs/e6..e9` … Method Class、expected の実行前根拠、actual/status、RED/GREEN/negative-control 対応、支持/非支持 claim、E1–E5 から解消した項目と残る分岐、`Status: archived`。
- [ ] `RESULTS-E6-E9.md`（chronological-at-bottom）に implementation verdict、続いて reviewer countersign。
- [ ] `EXIT-AUDIT-E6-E9.md` で Exit-level 要件を command / output / WORKLOG へ対応づけ。
- [ ] Expected-output authorship: 各 expected を evaluator 初回実行前に PLAN prediction / Acceptance invariant から導出し、WORKLOG に根拠・sort key・除外行を記録。出力の copy 禁止。prediction が外れたら silent 修正せず RED として記録。

このチェックリストは実装役への handoff であり、本タスクでは実装しない。

## References

- [Cheap Semantic Experiments E6–E9](PLAN-E6-E9.md)
- [E6–E9 Plan Review](reviews/e6-e9-plan-review.md)
- [E1–E5 Plan](PLAN.md)
- [E1–E5 Acceptance Contract](ACCEPTANCE.md)
- [E1–E5 Results Ledger](RESULTS.md)
- [E1–E5 Exit Audit](EXIT-AUDIT.md)
- [Cheap Semantic Model](README.md)

## Correction 1 — 2026-07-16T02:13:39+09:00 — E6 SAME-SOURCE RED re-pin (supersedes)

Independent red-team review [reviews/e6-e9-acceptance-review.md](reviews/e6-e9-acceptance-review.md) accepted a high-severity objection:
the previously pinned SAME-SOURCE RED `active-count 2 -> 0` is not entailed by the source-count model
(candidate 2). A count model naturally decrements `2 -> 1` and preserves the `x:y` View; erase-both is a
candidate-1-style behavior and algorithm-dependent, so it violated the Demonstration discipline and
contradicted PLAN E6's own prediction (`count`は同一sourceの二assertionを個別に指定できない). The
original SAME-SOURCE RED text above is retained but SUPERSEDED by the following.

```text
SAME-SOURCE RED (re-pinned; occurrence-identity capacity, entailed by missing column):
    fixture: source-a asserts x:y twice (assert#1, assert#2); a retract targets assert#1.
    Two output relations are compared for BOTH the source-count model (candidate 2) and the
    operation-target model (candidate 4), using the same query intent:

    (a) same-source-active-count.tsv
        count-only  -> x  y  source-a  1
        op-target   -> x  y  source-a  1
        IDENTICAL. Demonstration: after retracting one assertion the View survives in both; the
        count is CORRECT (2 -> 1), so the count model is NOT wrong about the View. Count alone
        cannot distinguish the two models' capacity.

    (b) same-source-active-occurrence.tsv   (the discriminating relation)
        op-target   -> assert#2            (assert#1 inactive, assert#2 active)
        count-only  -> (empty)             (no assertion-identity column exists to select)
        RED = the count-only occurrence relation cannot produce assert#2 under any algorithm,
        because the (id,value,source,active-count) schema stores no per-assertion identity. This is
        the entailed information-capacity limit that E6's Question targets.

SAME-SOURCE GREEN (unchanged in intent):
    operation-target model returns same-source-active-occurrence.tsv = assert#2 and marks assert#1
    inactive; the View retains x:y.

Fixture constraint to keep (b) a clean, non-gameable Demonstration:
    the count-only fixture MUST NOT carry any per-operation ordering, timestamp, or sequence that
    would let the count evaluator reconstruct which assertion survived. The two same-source
    assertions must be symmetric in the count schema, so that any assert-id the count evaluator
    emitted would be a fabrication, not a derivation. The faithful count-only output for relation
    (b) is empty.
```

Exit-level requirement 6 is amended: replace `SAME-SOURCE RED（active-count 2→0 の pinned observable）`
with `SAME-SOURCE RED（same-source-active-occurrence.tsv: op-target=assert#2, count-only=empty; かつ
same-source-active-count.tsv が両model=1 で一致）`.

E6 Rejectable overclaims is amended. The earlier rejection of the decrement variant is superseded;
decrement-to-1 plus correct View is now the honest baseline, not a rejectable trick. Add instead:

- `count=1`（View survival）を同一source内independent retractionのcapacity充足の証拠と記す（View survivalとoccurrence identificationを混同）。
- count-only evaluatorが`assert#2`を出力する（識別できないはずのoccurrenceをfabricateする）fixtureをGREENとして受け入れる。

E6 Expected-output independent-check scope is amended: reviewer independently checks CROSS-SOURCE RED
(`x:y` absent) and the re-pinned `same-source-active-occurrence.tsv` (`op-target=assert#2` versus
`count-only=empty`).

Implementation handoff checklist E6 is amended: expected TSVs are the two relations
`same-source-active-count.tsv` (both models = `1`) and `same-source-active-occurrence.tsv`
(`op-target=assert#2`, `count-only=empty`), NOT an active-count `2 -> 0` output.
