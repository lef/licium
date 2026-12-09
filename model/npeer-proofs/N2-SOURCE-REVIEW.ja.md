---
Type: REVIEW
Updated: 2026-12-05
Status: source-only-readback
Tags: licium, p4, npeer, n2, correspondence
Description: 固定の Normal 2 peer/4 slot を有限添字版 N2 に写したときの独立した紙上読戻し。
---

# 固定 N と N2 の source 対応

**固定 Normal 2 peer/4 slot の到達域について、source の対応に食い違いは見つからなかった。**
比較対象は [revision-02 配布物](../../publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz)の
具体版 `tlc/` と、[P4N2](P4N2.tla)・[N2.cfg](N2.cfg)（対象 source は `4aaaeb704f3ecc225b82250f54a6cb795af7d385`）。
[凍結コピー](../../publication/pre-rust-89-candidate/nonvacuity/base/tlc/)の `P4Inputs`、`P4Candidate`、`P4Expected`、`P4Judge`、`N.cfg` は
配布物の対応する全5 file と byte 一致を確認した。proof 用の三演算子 overlay はこの比較に使わない。
状態数は比較していない。SANY/TLC/TLAPS の起動、E1・E3・E4 のゲート通過、機械的な精密化証明を意味しない。

## 定数、初期状態、往復写像

`N2.cfg` の `Case` / `Mode` は `"N"`、`FaultPeer` / `TargetSlot` / `DuplicatePeer` は `NoRecord`、
`NoRecord` は同じ model value。[P4N2](P4N2.tla) 4–9 行で D/E、D1/D2/E1/E2、各 slot の owner、
各 owner 内の rank 1・2、D が E から・E が D から受ける規約を固定する。
[P4InputsN](P4InputsN.tla) 52–73 行の `FixtureShape` を満たし、`Previous` は 1 位では自己、2 位では同 owner の唯一の 1 位。
したがって「D2 の前が D1、E2 の前が E1」であり、D/E をまたぐ slot 順序を足さない。

[旧 Candidate](../../publication/pre-rust-89-candidate/nonvacuity/base/tlc/P4Candidate.tla) 8–18、57–73 行の15変数を、
[N2 Candidate](P4CandidateN.tla) 8–25、54–61 行の7変数にまとめる。在庫 D/E は `inventory[p]`、duplicate フラグは `seen[p]`、
四つの試行と四つの seal は `attempts[s]` と `seals[s]`。`claim`、`validationTrace`、`arrivalWindowSeen` は値ごと維持する。
逆は同じキーを読むだけで、関数の domain が `Peers` / `Slots` なら余分な成分はない。alias はこの射影であって別の状態変数ではない。
`Init` は同じ二つの初期在庫、同じ全 field を持つ `UnusedAttempt` 四つ、未設定 seal、未観測 duplicate、未発行 claim、空の検証列、
`arrivalWindowSeen=NoRecord` に対応する。関数の更新は全て選択された既存キーの `EXCEPT` または `UNCHANGED` なので、
domain は invariant を前提にせず `Init` と遷移から保持される。

## 遷移の対応

| action | N の到達域での読戻し |
|---|---|
| `Issue` / `Apply` | 旧 100–125、160–179 行 → 新 89–113、132–151 行。未発行時に一度だけ固定 `ClaimBody` と一件の `ValidationEvent` を記録する。Open と Apply が別 step であること、Apply は **open・claim あり・seal なし・Applicability** を要求して同じ claim を保存することも同じ。Definition rows、source pins、command、profile 等の照合条件を変えない。 |
| `Open` / `PutAttempt` | 旧 109–113、141–173 行 → 新 98–102、128–145 行。2 位だけが predecessor の terminal と seal を要求する。同じ request を作り、実際の owner のその時点の全 row 集合と ID 集合を記録する。旧の四分岐は新の指定キー更新に対応し、terminal の初回だけ record を seal にコピー、既存 seal と他のキーは不変。 |
| `ReceiveNew` / `DuplicateRoot` | 旧 127–138、262–281 行 → 新 115–126、234–246 行。指定された remote Root/fact、未受信 ID、配送元保有という guard を残し、受信先の在庫だけに同じ row を union する。duplicate は両側での Root 保有・未観測を検査し、対象フラグのみを真にする。`Case=N` なので特殊 duplicate 条件と arrival window は不活性。 |
| `Resolve` | 旧 76–99、181–223 行 → 新 65–88、153–195 行。固定列 `<<"r-d","r-e">>` で owner のローカル cut を scan し、Root ローカル性と第9列の member 解釈、Root 欠落・member 欠落・ready の三分岐は同じ。`localAtResolveRows/Ids`、scan 途中の値、held/missing 行を同じ field に保持する。相手在庫の引数も対応するが N では borrow/partial が偽で、remote/borrowed の記録は `NoRecord` のまま。 |
| `Use` | 旧 224–253 行 → 新 196–225 行。ready・claim/適用済み claim の境界を維持。現時点の在庫を再読せず、凍結した Root/members だけを消費する。`ResultInputBody`・`UsedAttempt` とその byte 表現を作る演算は同じで、claim や request、消費行、result relation、stdout/stderr/status を取り落とさない。`receiptBeforeUse` は N では `NoRecord`。 |
| `Quiesce` / `Next` / `Spec` | 旧 282–316 行 → 新 248–282 行。N2 の全 peer の到着・重複消化は D/E の旧二条件と同値。claim、全 slot の終端と seal、他の action が有効でないことを要求し、Quiesce は自己ループのみ。`Next` の action 選択は同じ。`[][Next]_vars` の stutter も、往復写像で全成分不変の場合に対応する。`vars` の tuple 形状が変わっても無条件の `Next` 辺、fairness、並行性制約を足していない。 |

scan と Use の入力は ID の件数だけでなく具体的な ten-column row 値が同じ。
[旧 Inputs](../../publication/pre-rust-89-candidate/nonvacuity/base/tlc/P4Inputs.tla) と [新 Inputs](P4InputsN.tla) は、固定 row literal、Root の列・集合・
`pinText`、`ClaimBody` / `ValidationEvent`、`RequestBody` の field、`CommaTokens`、字句順、衝突行の投影と直列化が同じ。
成功時の 4 列 relation と tab/newline を持つ期待 `stdout` は独立 oracle [P4Expected](P4Expected.tla) 54–66 行にあり、この file も byte 同一。

## 二つの invariant と境界

- `NormalSafety` は旧 362–464 行／新 328–432 行。追加の `FixtureShape` は N2 の定数では真。
  `TypeOK` の map domain/Boolean と `InventoryIntegrity` の map 型は射影の表現条件であり、同じ各 peer の `InventoryDomain` 判定が残る。
  同じ `AttemptType`、claim/validation、request と seal、local Resolve の `open ⊆ resolve ⊆ current`、凍結消費、失敗時の結果無し、
  成功時のローカル完全性を全4 slot に適用する。これらを `Next` の guard や状態空間の削減に移していない。
- `NormalTerminalOutput` は [旧 Judge](../../publication/pre-rust-89-candidate/nonvacuity/base/tlc/P4Judge.tla) 13–74 行から
  [新 Judge](P4JudgeN.tla) 13–74 行へ。各 slot の判定本体は同じで、旧4変数の連言が全4キーの量化になった。
  非終端の `NoRecord` と終端の空文字を区別し、Failed は同じ独立 oracle の欠落分類・stderr・status と結果無し、Done は同じ
  result relation と stdout/stderr/status を検査する。両 cfg は同じ二 invariant と `CHECK_DEADLOCK TRUE`。`VIEW`、対称性、state constraint はない。

集合外に `Rows("unknown")` や `Attempt("unknown")` を適用すると、旧の `ELSE` は E/E2 の値を返すが、新の関数適用はそう定義していない。
この差は実在する一方、N2 の `Init`・有効な action・設定された invariant は D/E と4 slot の domain 内を使うため、到達域の反例ではない。
異常な map domain、H/M の alias を使う試行、任意個数の peer/slot をここでは比較していない。E1 と正式な N2 gate、以後の検査は別に残る。
