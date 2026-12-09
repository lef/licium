---
Type: EXPERIMENT-DESIGN
Updated: 2026-12-05
Status: bounded-model
Tags: licium, p4, tlc, widening
Description: P4 通常探索を広げる軸、固定する意味、独立オラクルとの境界。
---

# 何を大きくしたか

この探索は revision-02 の配布物の `tlc/` に入っている **N** だけを対象にする。全ケースで同じ `N.cfg`（`P4Judge`、`NormalSafety`、`NormalTerminalOutput`、deadlock 検査あり）を使う。状態の削減制約、対称性、VIEW、深さ打切り、乱択・シミュレーション、成功するまで待つ guard は入れていない。H/M の構成に結果を外挿しない。

| 軸（それ以外は N のまま） | N | 試す値 | 状態が増える理由 |
| --- | --- | --- | --- |
| 独立した処理 peer | D・E | D・E・F | 在庫、到着、duplicate 観測、各自の直列 2 試行・seal とその interleaving が増える。 |
| 各 peer の直列 slot | 2・2 | 3・3 | 直前の試行終了・seal 後に次の Open が可能。前の試行記録は消さない。 |
| 受信可能な新規 row（D・E） | 2・2（全体 10 行） | 2・3（全体 11 行） | E が新規 fact を Open・Resolve・Use の前後に受け得る。 |
| 同じ remote root の duplicate 観測上限（D・E） | 1・1 | 2・1 → 3・1 → 4・1 | D の重複受信が有効な全位置で、在庫を変えずに配送回数だけを一つ進められる。 |

この表の単位は物理ノード数・物理通信回数ではなく、モデル上で識別できる peer・イベント。一つの新軸ずつ広げ、複合拡張を調べてはいない。

## 固定した、または従属する大きさ

N では claim は一つだけ。Issue は一度だけ起こり、validation trace は空か一件。各 slot の phase は unused → open → applied → failed または ready → done である。Request、open 時の在庫、resolve 時の cut、失敗内容、消費行、出力、seal は状態に残る。同じ現在在庫でも過去の cut が違えば別状態である。列ごとの型はあるが、列を独立に乱択するわけではない。受信による在庫は初期在庫と新規 row の任意の部分集合、duplicate は元の root が両側にあるときだけ可能。どのイベントをいつ起こすかは TLC が選ぶ。`Quiesce` は予定された到着、duplicate、全試行を消化し状態変更がもうないときの self-loop。無条件の自己遷移で deadlock を隠さない。fairness・期限・実時間・無限再試行の保証はない。

選択 Root は順序つき 2 件、checked definition は 4 件、選択された member は和集合 7 件。Root payload、選択規則、単一 claim、リクエスト種・checker 仮定・出力形式も分岐を決めるが、この固定 E76 fragment の**意味**であって独立な N の負荷パラメータではない。root/member の欠損と成功は行の到着時点で決まり、出力を新しい独立次元として増やさない。Normal では借用・partial-use・特殊 arrival window は起こらない。根拠のない Rule や新たな証明対象を導入してまでこれらを一般化してはいない。

## 拡張と原型の対応

- **Peer3 / Slot3。** 原型は在庫・試行・seal・duplicate flag が個別の変数なので、単に `Peers` や `Slots` の定義を増やすと新しい slot が既存の slot に化ける。ここでは peer または slot ごとの関数に置き換えた。Open, Apply, Resolve, Use は `PutAttempt` で指定キーだけを更新し、terminal ならその試行全体を seal。先行 slot が terminal かつ sealed のときだけ後続を開く。各 peer の在庫・duplicate が独立、未更新キーは保持。正常安全性の全 conjunct は残し、型・在庫の検査を全 peer、試行と出力の検査を全 slot に適用する。D/E の歴史的な H/M 観測用の名前は読取用の別名。広げた H/M モデルの適格性は主張しない。この書き換えと原型の一般的な双模倣証明はしていない。
- **F の意味。** F は E と同じ分岐側の 8 行を持って始まり、自身の独立した在庫で D から `r-d` と `u-d` を受け、F1・F2 で同じ二つの Root を評価する。配送辺は E→D、D→E、D→F。F は第三の writer・第三の Root ではなく、任意トポロジ、F からの再送・中継、三つの競合 branch をモデル化しない。
- **Row3。** 追加行は `u-x, fact, Cara, login, alice, line-login-c, -, -, -, -` の十列。在庫元は D、受信可能なのは E。両 Root はこの行を参照しない。第三の login は先の二つと同値だが他主体なので、在庫全体を誤って評価すると期待より競合が増える。追加行も open / resolve の在庫には含まれ得るが、選択・消費・出力に入ってはいけない。新しい *必須* member の同時欠損や第三の Root を調べる実験ではない。
- **Dup2–4。** D の boolean を 0 から上限までの整数にし、duplicate を一回ずつ数える。D は上限、E は従来通り一度に達して初めて仕事を終える。配送済みの root が必要という元の条件や、Open/Resolve と前後できる自由は維持した。カウンタは Core データや出力ではなく、この実験だけの配送履歴である。

## 期待値をどこから取るか

`P4Expected` は他の三つのモジュールを import しない。元の配布物中の独立 literal（root テキスト、選択 member、完了時の二行・89 バイト、失敗時の stderr・終了 status）が基準。Peer3 / Slot3 / Dup2–4 の期待モジュールは N と byte 同一。judge は slot ごとに実際に保存した `localAtResolveRows` を引き渡し、違う cut・phase に同じ答えを決め打ちしない。

Row3 では仕様上の新規十列 literal 一つだけをオラクル側の有効在庫に手書きで追加した。Root/member 表、期待する関係・バイト列・エラー分類は一切変更していない。Candidate の parser、projection、serializer、実行出力を使って期待値を生成していない。同じ人が書いた合成 fixture の仕様を共有しており、独立した人による仕様の正しさの保証ではない。

## 探索境界を決める手順

基準 N は wall 上限 600 秒で、終了 0・既知の最終件数・深さ・完了表示の全てが一致しなければ以降を動かさない。Peer3、Slot3 は各 100 秒。Row3 は実行前に、N の実測を踏まえて約 4 倍の 900 秒を確保した。D の duplicate 階段は各 420 秒。各ケース heap 512 MiB、worker 1、幅優先、fp 0、seed 1。一つずつ実行。階段は上限内で尽きた場合だけ次へ進め、最初の時間切れまたは事前に定めた 4 回で終える。有限の予算・有限の候補における観測最大であり、絶対最大ではない。不変条件違反・予期しない終了はその場で全体を止める。

## 記録と再実行

Row3 の 900 秒到達後、反例・モデルエラーがないことを確認し、追加の探索を **1 回だけ** 実施した（`Row3-long`）。別ディレクトリに一から再開し、同じ N 再現ログと Row3 の入力ハッシュを照合した。事前に wall 上限を 1800 秒とし、ほかの入力・invariant・JVM・worker は同じ。元の時間切れの記録は消さない。実測時はこの追加枠だけ duplicate 階段と同時に走らせ、合計最大 2 JVM。空きメモリ 1 GiB 未満・空きディスク 2 GiB 未満または並走する探索のモデルエラーを検知したら追加枠を停止する。`suite.sh` の再現時は資源を節約するために直列で行う。途中の progress と実行秒数は再現の同値条件ではない。

Linux ARM64、user namespace を利用できる bubblewrap、GNU timeout・sha256sum・tar、POSIX shell/awk を使用。事前に同じリリースの JAR・JRE を用意する。探索前に、固定した full14 の search-tools manifest のハッシュを**全件**照合する（マシン固有の prefix だけを照合時に取り除く）。TLC の表示名は 2.19、アーカイブのリリース名は tla2tools 1.7.4 である。

次はすべて repository root からのコマンド。再探索用の出力先には未使用の名前を渡す。

```sh
sh model/prepublic-p4-wider/suite.sh model/prepublic-p4-wider/replay-01
sh model/prepublic-p4-wider/summary.sh model/prepublic-p4-wider/replay-01
sh model/prepublic-p4-wider/check.sh
```

最後のコマンドは保存済み `runs` と配布物・各ソースを読み戻すだけで、新しい探索ではない。`runs/ケース/stdout` と `stderr` は無加工。ホストのパス・アカウント名・ホスト名や環境を JVM に渡さず、入力・一時領域を合成名だけの namespace に置いた。TLC 自身の `Parsing file` 行には namespace 内のルート起点表記が残るが、実機・checkout の絶対パスではない。生出力を相対表記に書き替えたものを原本と呼んではいない。各 `inputs.sha256` はケース相対。wall 秒は起動前後の整数秒差で、TLC 自身の終了時刻とは測定境界が違う。
