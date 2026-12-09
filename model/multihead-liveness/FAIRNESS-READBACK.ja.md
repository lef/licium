---
Type: REVIEW
Updated: 2026-12-05
Status: source-only-readback
Tags: licium, multi-head, liveness, fairness
Description: 固定送信集合に対する公平性の十分性と Repeat の効果を、実測と分けて読む。
---

# 固定送信集合では、どこまでの弱公平性で足りるか

**遮断なし・`Fault="none"` の固定 `Sent` なら、初回配送全体の弱公平性だけでも `Stable` に十分。**
これは [Delivery](source/Delivery.tla) 6–18 行と [MultiHead](source/MultiHead.tla) 61–116 行からの紙上の読戻し。
正常構成の TLC が使った公平性は `FairSpec` の `∀ p ∈ Peers, e ∈ Sent : WF_vars(Deliver(p,e))`。以下の代替条件を設定したり、検査したりはしていない。

## 初回配送の残数

`M = Σ_{p∈Peers} Cardinality(Sent \ inbox[p])` とする。Init の inbox は空、`Sent` と `Peers` は有限かつ固定。
`DeliveryNext` は `Sent` 以外を加えない。遮断なしなら、どの未受信ペアも初回配送 `Deliver(p,e)` が可能で、実行すると `M` が一つ減る。
`Repeat` と stutter では `M` は変わらない。したがって `First ≜ ∃ p ∈ Peers, e ∈ Sent : Deliver(p,e)` に
`WF_vars(First)` を課せば、未配送を残して `M>0` のまま留まる suffix はあり得ない。その suffix では非 stutter の `First` が常に可能なのに一度も実行されないからである。
`M=0` になれば全 inbox が `Sent` に等しいまま留まる。

個別の `WF_vars(Deliver(p,e))` も十分：当該ペアを未配送のまま残せば、その初回配送は継続して可能になる。
ただし個別の条項の列挙という**書き方**が必要なのではない。この正常系では、全配送済みになればすべての初回配送が無効になるので、
`UnfairSpec` 上で、個別 WF の連言と初回配送全体への WF はともに「全員が全受信する」振る舞いをちょうど選ぶ。
逆に、個別 WF の連言から一つだけ削って他に進捗条件を置かないなら、そのペアだけを残し、他を配送して stutter する反例が作れる。

## `Repeat` は一回状態を変えられるが、それだけでは待ち続けられない

`WF_vars` が数えるのは `vars` を変える action。正常系では `ChooseBasis` が `firstBranch` や重複フラグで結果を変えない。
Init、`New`、`Repeat` を通じて `result[p]` はその inbox の決定的な評価であり、`Repeat` が変え得るのは共有の `replay` の `FALSE→TRUE` だけ。
`New` の間に非 stutter の `Repeat` が何度も続くわけではない。具体的には `2*M + (IF replay THEN 0 ELSE 1)` が全ての非 stutter の
`DeliveryNext` で減る：`New` は `M` を一つ減らし replay の項を高々一つ増やす。状態を変える `Repeat` は replay の項を一つ減らす。

したがって、**この正常・遮断なしモデルに限れば `WF_vars(DeliveryNext)` も十分**。`M>0` で永久に留まるなら、
残る初回配送で `DeliveryNext` は継続して可能だが、自然数の上の減少により非 stutter の action は有限回しか起きない。
無限の重複で公平性だけ満たせる、という反例はここには当てはまらない。一方、最後の `New` 直後に `replay=FALSE` のまま stutter する実行は
`Stable` と初回配送の WF を満たすが、受信済み event の非 stutter `Repeat` が可能なので `WF_vars(DeliveryNext)` は満たさない。
後者は必要ではない。この議論は cfg が許す `DeliveryNext` が対象であり、例えば fork で `Sent` 外の action まで含む元の `MultiHead.Next` の WF とは別。

## 何が一致し、何を実際に検査したか

`Fault="none"` なら、同じ `Sent` を評価した `result` は同じまま。全送信の Versions では `heads=basis={Merge}`、strict は `conflict`、
compatible は `complete`。Published では merge の Root・publication・attestation が揃い、`heads=basis={Merge}`、診断は `none`。
`Foreign` の bundle は Published の採択対象外。merge を送らない fork では両規則とも `heads=basis=Branches` のまま一致し、
Versions の conflict と Published の `concurrent-heads` が残る（MultiHead 27–86 行）。
順序を表す `firstBranch` は peer ごとに違い得る。`replay` も最後の初回配送の後で変わり得る。
`Stable` は同じ受信集合と**評価結果**を保つことで、全状態変数の一致や固定を要求しない。

- [個別 WF の正常結果](RESULT.ja.md) は両規則の 2 branch（全送信と fork）と、追加枠を含め Versions 4 branch／Published 3 branch までの有限結果。
  [Versions](runs/fair-01/versions-witness2/stdout)／[Published](runs/fair-01/published-witness2/stdout) の witness は複数 Head の一致を記録した。
- [公平性なし](source/cfg/versions-unfair2.cfg)では未配送が継続して可能でも待てる。
  [Versions の反例](runs/fair-01/versions-unfair2/stdout) は fact 2 を一方に残し、State 11 で `replay` が真になってから State 12 で stutter する。
  [遮断](source/cfg/published-blocked2.cfg)では最後の peer の初回配送を無効にするので、`M>0` でも `First` が常に有効とは限らず、WF で強制できない。
  [Published の反例](runs/fair-01/published-blocked2/stdout) ではその inbox が空のまま。両方の対照を両規則で実行済み（[終了記録](runs/fair-01/results.tsv)）。

この説明は正常・有限・追加入力なしのモデルに限る。現実の network の公平性、期限つき配送、TLC の追加完走や探索上限は主張しない。
機械証明・再実行は行わず、既存の cfg、検査の受入条件、Published 4 branch の保留は変更しない。
