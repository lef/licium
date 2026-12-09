---
Type: EVIDENCE
Updated: 2026-12-05T14:23+09:00
Status: interim
Tags: licium, multi-head, liveness, bounded-check
Description: 2 peer・2 branch で、公平な配送、複数 Head のままの一致、配送されない反例を区別した実行結果。
---

# 同じ結果になることと、勝者を一つにすることは違う

2 peer・2 branch の固定送信集合では、各 peer がすべての送信対象を受け取り、**評価結果が等しいままになる**ことを TLC で確認した。merge を送らない場合も成立する。さらに Versions/Roots の [State 9](runs/fair-01/versions-witness2/stdout) では、両者の Heads はともに `{1,2}`、strict はともに `conflict`、compatible はともに `complete`、衝突の証拠はともに `{<<1,2>>}` である。Published Known Heads の [State 5](runs/fair-01/published-witness2/stdout) でも Heads は両方 `{1,2}`、双方の診断は `concurrent-heads`。**衝突が解消されたから一致したのではなく、同じ衝突について一致した。**

検査した性質は `<>[](AllReceived /\ SameResult)`。送信済みの有限集合を最初に固定し、受信可能な peer/event ごとの配送に弱公平性を置く。[配送モデルと仮定](FAIRNESS.ja.md)・[入力のダイジェスト](runs/fair-01/input.sha256)。本番の通信、送信の再試行、無限に新しい書込みが続く系、無制限の peer や branch、特定時刻までの配達は検査していない。

## 2 peer・2 branch の実測

各行の生ログは [実行ディレクトリ](runs/fair-01/)の同名ディレクトリの stdout/stderr。終了値と計時は [dispatcher 記録](runs/fair-01/results.tsv)。深さの * は TLC 最後の progress の深さであって完了時の深さではない。— は表示なし。trace は検索深さとは別で、stutter の番号を含む。

| case | generated | distinct | queue | 深さ | trace 最終状態 | 終了 | 判定 |
|---|---:|---:|---:|---:|---:|---:|---|
| versions-fair2 | 39,346 | 3,199 | 0 | 12 | — | 0 | 全送信、時相検査完了 |
| published-fair2 | 189,423 | 12,799 | 0 | 14 | — | 0 | 同上 |
| versions-fork2 | 7,829 | 799 | 0 | 10 | — | 0 | merge なし、時相検査完了 |
| published-fork2 | 235 | 49 | 0 | 6 | — | 0 | 同上 |
| versions-witness2 | 6,798 | 769 | 87 | 9 | 9 | 12 | 複数 Head 到達、意図した禁止条件に違反 |
| published-witness2 | 100 | 35 | 15 | 5 | 5 | 12 | 同上 |
| versions-unfair2 | 39,346 | 3,199 | 0 | 12* | 12 | 13 | 公平性なし：stutter 反例 |
| published-unfair2 | 51,700 | 5,913 | 2,654 | — | 7 | 13 | 同上 |
| versions-blocked2 | 396 | 79 | 0 | 7* | 8 | 13 | 一方の新規受信を無効化：stutter 反例 |
| published-blocked2 | 955 | 159 | 0 | 8* | 9 | 13 | 同上 |

blocked は配送の一部を action レベルで無効にしたため、その配送を弱公平性で強制できない。unfair は action を無効にせず公平性だけを外す。どちらも反例だが原因は異なる。終了 12/13 の行は探索完了の件数に含めない。基準の元モデルの再実行は [baseline](runs/baseline/) に別保存。3 branch 以上の試行はこの表に含めていない。

記録の読み戻しは repo root から `sh model/prepublic-multihead-liveness/readback.sh`。JVM は起動しない。

## 追記：初回の探索幅（2026-12-05 14:30 JST）

初回の直列バッチは終了 0。これは dispatcher が予定した終了種別を認識したという意味で、全ケース成功の意味ではない。14 構成中 13 件を起動した。

| 全送信、2 peer | generated | distinct | queue | 深さ | 時間・終了 | 結果 |
|---|---:|---:|---:|---:|---|---|
| Versions / 3 branch | 316,975 | 21,631 | 0 | 14 | 165 秒・0 | 時相検査完了 |
| Published / 3 branch | 44,595 | 6,951 | 4,637 | 6 | 181 秒・124 | 上限180秒。数値は最後の progress |
| Versions / 4 branch | 85,083 | 12,849 | 8,368 | 7 | 181 秒・124 | 同上 |
| Published / 4 branch | — | — | — | — | 未起動 | この規則の直前の段が尽きず、事前規則により停止 |

初回の時間枠で尽くせた最大は Versions が 3 branch、Published が 2 branch。timeout を反例と混同しない。2 branch の反例にも中身の差がある。たとえば [Versions 公平性なし](runs/fair-01/versions-unfair2/stdout)の stutter 直前には、二番目の peer が fact 2 だけを受け取っていない。[Versions 遮断](runs/fair-01/versions-blocked2/stdout)と [Published 遮断](runs/fair-01/published-blocked2/stdout)では二番目の peer の inbox 自体が空のままである。

## 追加の時間枠：Published / 3 branch（2026-12-05）

元の 180 秒の timeout を残したまま、[同じ公平性・構成を長い枠で検査](extended/PLAN.ja.md)した。
Published は 2 peer・3 branch でも、固定の送信集合に対する `<>[](AllReceived /\ SameResult)` を満たした。
具体的には、全状態を列挙するだけでなく、[生ログ](extended/published-fair3-01/stdout)に **86,527 distinct 全体での temporal properties の検査と、その終了**がある。
1,484,268 generated / 86,527 distinct / queue 0 / 深さ 16、違反なし、child exit 0。
[外側の計時](extended/published-fair3-01/receipt.tsv)は 1,387 秒（上限 7,200）、stderr は 0 byte。
stdout SHA-256: `7f286130df6c7489bf926785fea93a97a8f998cb1ef6708310d52834f4cffa13`。

この 86,527 は safety の事前予測と同数だが、時相性質についての根拠は数の一致ではなく、上記の全グラフでの時相検査である。
公平性は仮定のまま。三つの branch があるときも、合意の対象は評価結果であって、最後の Head が一つであるとは要求しない。

## 追加の時間枠：Versions / 4 branch（2026-12-05）

[Versions の生ログ](extended/versions-fair4-01/stdout)でも、まず探索が queue 0 に達し、続いて **139,391 distinct 全体での時相検査**が完了した。2,380,204 generated / 139,391 distinct / queue 0 / 深さ 16、違反なし、child exit 0。[外側の計時](extended/versions-fair4-01/receipt.tsv)は 993 秒（上限 7,200）、stderr は 0 byte。stdout SHA-256 は `eb584770f78915998071b277bb67d78de3c9e24607f5308412adfa2eb80ea88e`。

これで第一弾の safety が完走した二つの最大構成（Versions 4 branch、Published 3 branch）では、同じ大きさで公平配送下の安定した一致も確認できた。**最大とは今回完走が記録された範囲のことで、モデルの数学的な限界ではない。** 元の 180 秒枠の二つの timeout は残し、[完走した追加試行](extended/dispatch01/summary.tsv)とは合算しない。Published 4 branch は元の階段の未起動枠であり、この二つの追加試行には含まれない。

[時間枠を長くする別試行の計画](extended/PLAN.ja.md)はこの初回の結果を置き換えない。
