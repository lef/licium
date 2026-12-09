---
Type: EVIDENCE
Updated: 2026-12-06
Status: reported-with-evidence-exception
Tags: licium, p4, tlc, tlaps, wider, pin
Description: 依頼 C の追試。完走した探索、ランタイム障害、pin の意味、まだ結果のない対照を分ける。
---

# C：増やした行と、異なる pin のどちらが評価を変えるか

**最終更新：各2 slotのPeer3は17,585,261状態で完走した。** TLCが12月6日22:23 JSTに返したのは45,723,048 generated（再開後のカウンタ）、17,585,261 distinct、queue 0、深さ35、エラーなし。TLC・外側とも終了0。対称性や追加制約は使わず、通常の `NormalSafety`、`NormalTerminalOutput` とデッドロック検査を維持した。実行前の[ローカル状態からの予測](count-projection/ANALYSIS.ja.md)と件数が一致したが、それだけで全単射や一般のpeer数での正しさを証明するものではない。

成功したのはJDK 17の04:21のcheckpointをJDK 21・C1のみで復元した継続試行で、最終試行のTLC表示時間は14時間51分。TLCのfingerprint衝突推定値はoptimistic 2.7E-5、actual fingerprintsに基づく値1.4E-5。[保管先・SHA-256・読戻し手順](host/recovery-peer3-jdk21/C1-RECEIPT.md)。時間切れ（124）とJDK 17・21通常設定のSIGSEGV（各134）はそのまま残す。今回のPeer3のrawは保存済み。**別件の旧JDK 21 Row3のstdout本文欠落は解消していない。**

**Row3 は二つの GC 設定で正常系を尽くせた。** 増やしたのはどちらの Root にも属さない、同じ login の別主体の行。一方の peer だけがその行を随時受信できるようにしても、固定した二つの Root の評価について、`NormalSafety` と `NormalTerminalOutput` に違反はなかった。全在庫から答えを作ってよいという結論ではない。過去の JVM 障害も、今回の完走で取り消さない。

## C1–C4：確定した対照

各行は最初から独立に実行した。TLC の完了表示、queue 0、child exit 0 がすべて揃った行だけを完走とした。JDK 17.0.20.1+1、1 worker、対称性・状態制約なし、deadlock 検査あり。時間は外側の実測。

|入力 / GC / 最大 heap|generated|distinct|残り|深さ|秒 / 上限|exit|fingerprint 推定（optimistic / actual）|
|---|---:|---:|---:|---:|---:|---:|---|
|[N / Serial / 512 MiB](host/runs/batch-02/baseline/stdout)|203,441|68,041|0|24|277 / 600|0|5.0E-10 / 2.5E-10|
|[Row3 / Serial / 512 MiB](host/runs/batch-02/serial512/stdout)|1,043,359|335,037|0|25|1,493 / 1,800|0|1.3E-8 / 7.6E-9|
|[Row3 / Parallel / 512 MiB](host/runs/batch-02/parallel512/stdout)|1,043,359|335,037|0|25|1,029 / 1,800|0|1.3E-8 / 7.6E-9|
|[Row3 / Parallel / 768 MiB](host/runs/batch-02/parallel768/stdout)|1,043,359|335,037|0|25|835 / 1,800|0|1.3E-8 / 7.6E-9|
|[Dup3 / Parallel / 768 MiB](host/runs/batch-02/dup3-long/stdout)|410,499|128,697|0|26|295 / 10,800|0|2.0E-9 / 1.4E-8|
|[Row3 長時間枠 / Parallel / 768 MiB](host/runs/batch-02/row3-long/stdout)|1,043,359|335,037|0|25|794 / 10,800|0|1.3E-8 / 7.6E-9|
|[Peer3 長時間枠 / Parallel / 768 MiB](host/runs/batch-02/peer3-long/stdout) **時間切れ・最後の進捗**|19,788,651|4,729,466|1,292,503|20|10,800 / 10,800|124|未表示|
|[Slot3 長時間枠 / Parallel / 768 MiB](host/runs/batch-02/slot3-long/stdout)|1,203,505|402,397|0|32|1,174 / 10,800|0|1.7E-8 / 5.1E-8|

**別 JDK の比較も完走。** 同じ Row3、Parallel GC、768 MiB、1 worker、対称性なしで、JDK 21.0.13.1+2-LTS は 690 秒 / 上限1,800秒、終了0。1,043,359 generated / 335,037 distinct / queue 0 / 深さ25。衝突推定は 1.3E-8 / 7.6E-9 であり、JDK 17 の parallel768 と同じ。今回の一対の測定から速度の優劣や、第一弾のクラッシュの原因は推定しない。[JDK 21 の抽出記録](jdk-compare/runs/jdk21-01/search.evidence)・[終了値](jdk-compare/runs/jdk21-01/search.exit)・[両 stream の長さとハッシュ](jdk-compare/runs/jdk21-01/search.streams)。設計どおり JDK 21 の生 stream 自体は永続保存していない。

**JDK 17 バッチの決着：8試行を照合し、7件完走、Peer3 のみ時間切れ。** Slot3 は事前の[構造からの予測](count-projection/INDEPENDENT.ja.md) 402,397 と独立に、TLC が 402,397 distinct を報告し、両不変条件の検査を完了した。この一つの固定構成での一致であり、任意数の peer/slot の証明ではない。[全8件の実行表](host/runs/batch-02/summary.tsv)を `sh model/prepublic-p4-wider-2/read-batch.sh` で各 stdout・終了記録と照合した。JDK 21 はこの8試行に含めない。

[第一弾の同じ Row3 / Serial / 512 MiB](../prepublic-p4-wider/RESULT.ja.md) は 956 秒で JVM fatal SIGSEGV、終了 134。今回は同一入力・同じ GC と最大 heap でも再現しなかった。原因や確率は特定できない。二つの完走で件数が一致したことは、GC の優劣や内部状態の byte 同一性の証明ではない。

[実行順・対称性を使わない理由](host/PLAN.ja.md)と[終了済み六件の集計原本スナップショット](host/checkpoints/batch-02-six-final.tsv)（実行中の `host/runs/batch-02/summary.tsv` と保存時に byte 一致、残る二件は未収録）。D/E の初期行・受信元、slot の順序、Row3 が届く向きは区別される。交換しても全遷移・不変条件が保存されるとは示していないので、対称性で小さくした N を通常の N に代えていない。新しい制約を加えた測定もこの表にはない。Parallel/768、四つの長時間比較、[別 JDK の対照](jdk-handoff/HANDOFF.ja.md)は、それぞれの child receipt を確認してから追記する。

追記：上記の Parallel/768 も終了した。JDK 17 の三対照はすべて同じ入力・同じ探索集計で完走。最大 heap を増やさなければ完走できない、あるいは特定の GC でだけ完走するという結果ではない。実行時間は順に 24分53秒、17分09秒、13分55秒。並走負荷を統制した反復ベンチマークではない。次は Dup3 の別モデルを同じ表の三行に合算せず調べる。

### C2：重複が三回になる場合

**集計の範囲に関する注記（2026-12-05）。** batch-02 の[自動集計器](host/report.py)が書く「手元に別版がなく未実行」は、JDK 17 専用の元キューを準備した時点の固定文で、別途準備済みの JDK 21 の現在状態ではない。JDK 21 は[専用の引き継ぎ](jdk-handoff/HANDOFF.ja.md)とその出力で判定する。[JDK 21 の記録仕様](jdk-compare/PREP.ja.md)では数値・終了値・stream のサイズとハッシュ等を保存し、生の JVM stream は一時領域限りである。後からそのハッシュだけで全文を読み戻せるとは扱わない。どちらの JDK でも、時間切れまでに TLC が fingerprint 衝突確率を表示しなければ「未表示」であり、確率 0 ではない。

D の同じ Root の追加配送を三回まで許した Dup3 は 295 秒で完走し、両不変条件に違反なし。
第一弾の短い試行が終了 124 だったこととは矛盾しない。完走前に固定した[回数層からの予測](DUP3-PREDICTION.ja.md)（commit `d02c3450`）は、N と Dup2 の差 30,328 がもう一層加わり、98,369 + 30,328 = **128,697 distinct** というものだった。実測と一致した。回数を監査用の状態に残すので状態数は増えるが、その回数を Identity の意味や結果に混ぜなくてよい、という固定 fixture の読みを支持する。任意回数についての帰納証明ではないし、distinct が一致しただけで個々の状態が対応したとは言えない。

### C2：まだ探索していない二構成の見通し

Row3 の長時間枠は初期状態からの別実行。先の Parallel/768 と `jvm-arguments` は byte 同一で、上限は 1,800 秒から 10,800 秒に変わった。外側 794 秒（13分14秒）で、先の 835 秒の実行と generated・distinct・queue・depth が一致した。安定して同じ固定探索を完走できた観測であり、二つの行を足して探索範囲が広がったとは数えない。

[局所状態の組合せから計算した予測](count-projection/ANALYSIS.ja.md)は、Peer3 が 17,585,261 distinct、Slot3 が 402,397 distinct。いずれも本追試の case 起動前の値で、完了状態数ではない。三時間で完走するには、仮にその予測が正しくても、それぞれ平均 **毎分約97,700件**、**約2,240件**の distinct を発見する必要がある。これは必要な平均速度であって、実行時間の予報ではない。モデルの一状態あたりのコストや探索中の速度は異なる。

差の理由は、三つ目の peer は他の二者と独立した進行履歴を持つ一方、追加 slot は同一 peer の直前の terminal/seal を待つためである。途中で止まっても「第三の peer の意味論が間違っている」とは言えない。結果の記述に使う件数は、予測でなく stdout の最終行または最後の進捗行から取る。

## C3：Peer3 の E と F は交換可能か

通常の Peer3 は3時間で尽きなかった。上表の件数は18:32:23 JST の最後の TLC 進捗で、[外側の終了記録](host/runs/batch-02/peer3-long/samples.tsv)は18:33:01 JST。完了表示なし、最終的な全状態数は不明。終了124はこの試行の時間切れであって、反例でも証明でもない。
18:03 JST の [checkpoint の退避](host/checkpoints/PEER3-RECOVERY.ja.md)は、将来同じ探索を続ける候補を残しただけで、この行の測定や判定を変更しない。

固定 Normal の**到達状態だけ**を対象にすると、E と F の名前を、slot・seal・結果入力内の request まで一緒に付け替える交換は、紙上では各遷移と両不変条件を保存する。D の配送元は E を名指しするが、D が要求できる二行は E と F が最初から共に持ち、Normal は配送元の全在庫を結果に記録しないためである。[独立読戻しと適用外の反例](count-projection/PEER3-SYMMETRY.ja.md)。借用を許して配送元の全在庫を保存する M-global-D ではこの議論は成り立たない。

局所状態の計数が正しいなら、名前の違いをこの交換だけでまとめた後の状態数は **8,826,651**。これは紙上の値で、TLC の distinct ではない。固定した具体的な文字列はそのままでは TLC の交換可能な model value ではなく、cfg を変更して縮約を実行したわけでもない。通常探索と別の結果として扱う。

## C5：pin を変えると、定理の適用範囲は変わるか


**この fixture では、pinText は対象を選択する演算ではなくラベルだった。** [比較結果と raw](pin/RESULT.ja.md)。
E1 の文字列だけを変えた N でも 203,441 generated / 68,041 distinct / queue 0 / 深さ 24、終了 0。
D1/E1 の成功同士は pin が異なり、元の比較前提は偽。pin 比較だけを除いた前提では真で、同じ二行・89 byte を返した。ラベルが同じ D1/E2 は元の前提でも比較できた。
元の定理・pin 比較を一項除いた定理はそれぞれ 111/111、同じ拡張入力での依存 LocalSuccess は 217/217。**解決された Root や行集合が異なる場合にも同じ結果になるとは言っていない。** 実際に別の Root を選ぶ演算子単体の対照では結果は一行であり、それはこの固定 N の到達例ではない。
