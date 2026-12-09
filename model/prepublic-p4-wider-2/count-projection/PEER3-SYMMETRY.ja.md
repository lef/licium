---
Type: REVIEW
Updated: 2026-12-05
Status: source-only-readback
Tags: licium, p4, tlc, peer3, symmetry
Description: 固定 Peer3 Normal の到達グラフに対する E/F 交換と条件付き軌道数。縮約実行ではない。
---

# Peer3 Normal：E/F 交換は到達グラフで成り立つか

固定 [Peer3 N.cfg](../host/cases/Peer3/N.cfg) の範囲では、**E/F を交換する到達状態の自己同型**が紙上で成り立つ。
ただし状態に埋め込まれた request の名前も対応させる必要がある。`OtherPeer` 自体は交換と可換ではなく、TLC の `SYMMETRY` 設定を正当化しない。
対象は `7edfceed` の [Inputs](../host/cases/Peer3/P4Inputs.tla)、[Candidate](../host/cases/Peer3/P4Candidate.tla)、
[Judge](../host/cases/Peer3/P4Judge.tla) と [Expected](../host/cases/Peer3/P4Expected.tla)。モデル・設定・既存の実験計画は変更していない。

## 状態の交換と成立条件

交換 `σ` は `E↔F`、`E1↔F1`、`E2↔F2`。D、D1、D2 は不変。`inventory` と `seen` の peer キー、`attempts` と `seals` の slot キーを移す。
移した試行本体と seal の `request.peer`／`request.slot`、および既存の `resultInput.request` の同じ二 field を書き換える。
存在しない `NoRecord` はそのまま。行、`rootD`/`rootE` の役割、`r-d,r-e` の順序・ID・pin 文字列、在庫 snapshot、消費・出力の byte、
共有 claim・その検証列・arrival 値は置換しない（Inputs 19–42、43–69、126–149、Candidate 26–44、195–219 行）。
この区別が必要で、たとえば Init の次に `Open(E1)` した状態を **map のキーだけ**で交換すると、F1 に E/E1 の request が入り、
F1 の正規の `Open` では作れない。完全な `σ` は二回適用すると元に戻る。

初期状態では `InitialRows(E)=InitialRows(F)`。E/F の `RowRE` と `RowUE`、D の `RowRD` と `RowUD` は Init にあり、
`ReceiveNew` が行を加える以外に在庫の更新がないため常に残る（Inputs 28–33、59–67、Candidate 53–60、233–245 行）。
したがって到達域では D への受信・重複 guard の送信元項は、E/F どちらを参照しても真。ただし E/F の**在庫全体**が同じとは限らない。
E/F への受信・重複 guard の送信元はどちらも D で、固定の remote 二行も同じ。
この単調性は `Init` と `Next` から従い、検査する invariant を仮定していない。

| 遷移・検査 | 固定 N で保存される理由 |
|---|---|
| `Issue` / `Open` / `Apply` | 固定 claim と一件の検証履歴は peer 名を含まない。owner と predecessor は slot と一緒に移り、先行 terminal/seal 条件は同じ。Open の full 在庫 snapshot は移動先の owner に対応し、request の残りの全 field と Apply の `Applicable` は同じ（Inputs 54–58、126–149、Candidate 88–112、127–150 行）。 |
| `ReceiveNew` / `DuplicateRoot` | 送信元項は上記の不変な行の保有のみ。受信先と remote 行の guard が対応し、受信先への union またはフラグ更新だけを移す。H の duplicate 窓と M の到着窓は無効（Candidate 114–125、226–245 行）。 |
| `Resolve` / `Use` | Resolve は同じ局所 rows・Root 順序を scan。`Mode="N"` では borrow/partial は偽で、異なり得る D の相手在庫全体は記録されない。Use は同じ凍結行から同じ stdout/stderr/status を作り、`resultInput` 内の request だけ前述の置換に従う。`receiptBeforeUse` は `NoRecord` のまま。terminal の seal は同じ試行 record のコピー（Candidate 127–129、152–224 行）。 |
| `Quiesce` / stutter | 全 slot の終端、全 peer の到着、duplicate の観測、claim、状態を変える action が残らないことが対応。D 専用 `MissedPartialWindow` は N では偽。Quiesce は自己ループ、`Spec` の stutter も保存（Candidate 247–281 行）。 |
| `NormalSafety` / `NormalTerminalOutput` | E/F の inventory domain は同じ。request の一致・seal・局所 Resolve・凍結消費は移した slot で同じ判定。oracle は名前ではなく同一の `localAtResolveRows` から同じ結果を得て全 slot に適用する（Candidate 305–430、Judge 54–74 行）。 |

よって `Init` を保ち、到達状態の action 辺を両方向に保存する。ラベルを付けるなら cfg の action が受ける slot または受信先を `σ` で移し、
固定行を保つ。**送信元を独立の観測ラベルにした別グラフ**では、D の送信元として固定された E は F に読み替えられない。
同様に cfg が採用しない D/E 指名の `CompletePairWitness` 等（Candidate 458–475 行）は保存対象ではない。

## 条件付きの Burnside 計数と反例の境界

[局所状態の積の独立読戻し](INDEPENDENT.ja.md) の到達形を条件とする。発行前／後の局所形数は各 peer でそれぞれ 21／260。
恒等置換では全 `21³+260³=17,585,261` 状態。`σ` の固定点では D の形は自由で、E と F は**名前を対応させた上で**同一の局所形に限られる。
seal と埋め込まれた request まで同じ対応で決まるので、固定点は `21²+260²=68,041`。二元の交換群による軌道数は
`(17,585,261+68,041)/2 = 8,826,651`。これは上記の到達形の積が正しい場合の数学的な distinct 軌道数であり、generated 件数でも TLC の測定値でもない。

`σ(OtherPeer(D))=F` だが `OtherPeer(σ(D))=E`。たとえば Init に反して E だけから `RowRE` を除いた構成では、
D の `ReceiveNew(D, RowRE)` の可否が交換で変わる。この構成は N の到達域外。別モードにも延長できない：仮に M-global-D（`FaultPeer=D`）にすると、
E は初期のまま、F だけ `RowRD` を取得した後、D が `RowRE` を受け取るが `RowUE` は未受信という切断を作れる。
D の Resolve は借用時に相手 E の**全**在庫を `remoteAtResolveRows` に保存するため、E/F 交換後には保存行に `RowRD` が加わり可換でない。

固定の文字列リテラルは TLC `SYMMETRY` の交換可能な model value ではない。cfg に交換を追加してよいとは言えず、
machine proof・縮約版の実行・既存の実行ゲート変更・任意の peer／モードへの主張はしていない。
