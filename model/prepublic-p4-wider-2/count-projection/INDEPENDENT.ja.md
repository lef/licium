---
Type: REVIEW
Updated: 2026-12-05
Status: source-only-readback
Tags: licium, p4, tlc, state-space, prediction
Description: Peer3 と Slot3 の独立した紙上読戻し。元予測と実行記録は変更しない。
---

# Peer3・Slot3 の局所状態の積はどこまで使えるか

[元予測](ANALYSIS.ja.md)（`1bf7bc3a`）の前提を各構成の N source に照らした。固定構成では数え漏れや余分な組を見つけなかった。
projection の計算器、TLC、solver は再実行していない。

## 四つの在庫別内訳

mask は初期在庫に加えて届いた remote Root（bit 1）と remote member（bit 2）だけを表す。
表の記録形は重複フラグ一値あたり。`seen=TRUE` にできるのはその peer が remote Root を持つ時だけで、その場合は
`FALSE` / `TRUE` の二値があり、重みが 2 になる。

| 現在の mask | 重複の重み | Issue 前 | Issue 後・2 slot | Issue 後・3 slot |
|---|---:|---:|---:|---:|
| 0：未受信 | 1 | 2 | 7 | 10 |
| 1：Root のみ | 2 | 3 | 21 | 40 |
| 2：member のみ | 1 | 3 | 21 | 40 |
| 3：両方 | 2 | 5 | 95 | 252 |
| 重み付き合計 | — | `2 + 6 + 3 + 10 = 21` | `7 + 42 + 21 + 190 = 260` | `10 + 80 + 40 + 504 = 634` |

Issue 前は先頭 slot の未使用か、現在 mask の部分集合を保存した Open のみ。Issue 後は各未処理 slot について、未使用を一件、
各 Open snapshot `o` につき Open／Applied を二件、各 Resolve snapshot `r` につき両行がある場合だけ Ready を一件と数える。
各 `r` に Failed または Done のどちらか一つがあり、その terminal に限り残り slot の数を続ける。
現在 mask `m` と前 slot の Resolve `f` に対し `f ⊆ o ⊆ r ⊆ m`。同じ件数の Open／Resolve snapshot でも、行集合が違えば別記録。

## 積を組み立てられる理由

- [Peer3 Inputs](../host/cases/Peer3/P4Inputs.tla) 32–33、59–65 行／[Slot3 Inputs](../host/cases/Slot3/P4Inputs.tla) 32–33、56–62 行。
  配送元は D が E、E と Peer3 の F が D。許された remote の二行はそれぞれ配送元が Init から持つ。
  [Candidate](../host/cases/Peer3/P4Candidate.tla) 114–125、233–245 行の配送元保有は常に成立し、受信で行は増えるだけ。
  duplicate は remote Root を受け取った後なら末尾で一度実行でき、在庫や attempt は変えない。`Case = N` の特殊到着窓は不活性。
- Candidate 96–150 行。Issue が変えるのは固定 claim と検証記録だけ。未発行の直積は配送・duplicate・先頭 Open で構成できる。
  発行済みの直積は、まず Issue し、その後各 peer の許容される局所列を順に連結して構成できる。
  発行前に可能な Open を発行後に行っても、同じ在庫なら作る記録は同じ。時刻や claim 発行の観測履歴は Open に残らない。
- Candidate 152–224 行。Resolve は全ローカル在庫を保持し、N では remote borrow／partial が無効。
  Use は frozen cut を使うので、Done が必要なら Ready の直後に行え、次の Open に必要な追加配送は後から行える。
  97–101、127–129 行により後続 slot には predecessor の terminal と seal が必要で、seal はその terminal record の複写のみ。
  `Quiesce` は 272 行の `UNCHANGED vars` で別状態を足さない。異なる peer/slot を同一視する対称性も使わない。

同一発行状態で独立に到達できる局所形を掛け、発行前後の互いに素な二群を足すと、Peer3 は
`21³ + 260³ = 17,585,261`、Slot3 は `21² + 634² = 402,397` になる。

## 適用外の具体例

Peer3 の F の配送元だけを D から E に変更し、F が要求する remote 行を `r-d` / `u-d` のままとする。この場合、
「E は初期在庫のまま、F は `r-d` を受信済み」は単純な積には現れるが到達しない。F への `r-d` 配送には、その時点で E が
`r-d` を持つ必要があり、E が一度受け取れば単調な在庫からは消えないからである。この反例は元の構成への変更ではなく、積の仮定の限界を示す。

以上は source に基づく紙上の構成であり、TLC 状態と計数表の全単射を機械証明したものではない。対象は固定 N の到達 distinct。
generated、探索完了や時間、安全性、任意の配送網に関する予測・保証ではない。
