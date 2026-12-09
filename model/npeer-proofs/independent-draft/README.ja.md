---
Type: DESIGN
Updated: 2026-12-05
Status: proposed-source-only
Tags: licium, arbitrary-peers, independent-histories
Description: 任意 peer の別履歴について何を言いたいのかを、同一履歴の命題と区別する。未検証草案。
---

# 両側の履歴を分けた一致とは何か

[既存の設定](../../prepublic-multihead-to-p4/source/p4/proofs/P4IndependentHistories.tla)では、同じ D/E 固定 fixture を使い、左と右にそれぞれ別の変数を用意する。新しい[二命題の草案](P4IndependentClaimsN.tla)では、固定名 D1/E1 でなく、異なる任意の peer `p,q` とそれぞれが所有する slot `s,t` を選ぶ。左側の実行で `s` が返した成功レコードと、**右側の別の実行**で `t` が返した成功レコードを比べる。[同一履歴の草案](../P4StatementsN.tla)の二つの slot を単に改名したものではない。

- 左右で共有するのは peer/slot 集合、所有者と slot 順序、初期在庫の割当、配送元の規則、N の解釈、sentinel、fixture の値。**二つの deployment の設定まで異なる場合の一致ではない。**
- inventory、attempts、seals、duplicate の観測、claim、validationTrace、arrivalWindowSeen の七変数はすべて分ける。結合した behavior の論理ステップの添字は一つだが、片方だけが新規受信し、もう片方は stutter してよい。二つの `<>` は異なる時点を許す。両者が必ず成功するとは言わない。
- 全入力比較と effective cut 比較は別にする。前者はローカル在庫を含む既存の `EqualInputs`、後者は `EqualEffectiveInputs` を使う。結論の `Agree` は同じであり、先に出力の一致を仮定しない。

**将来の証明で必要なもの。** 任意の slot に対し、実際に観測した done レコードが完全なローカル消費とその出力を持つことを片側の全遷移から示す。それを右のインスタンスにも適用し、左右で scan・projection・消費完全性の定義が同じであることを示してから独立した二つの観測を比較する。これらは今回の前提として追加していない。

非空振りの候補は、3 peer の fixture で第三の peer を比較対に含め、左だけで先に受信・評価し、右では異なる順で対象 slot を成功させる実行である。単一履歴の trace を二回読むだけでは履歴の分離を弁別しない。逆に、同じ順序をたどれたことを独立性の反例とはみなさない。

まだ SANY・TLC・TLAPS は起動していない。gate を通すための source、追加の proof receipt、証明済み定理のいずれでもない。[E の実行結果](../RESULT.ja.md)が現在の判定である。

## 左右の仮定と、二履歴を見分ける最小の観測（ソース点検）

`IndependentHypotheses` に `Right!NormalPremises` が別掲されていないのは、右の正常性を左から推測するためではない。
現版で `NormalPremises` を展開すると (1) 有限な集合・所有・順序・配送の `FixtureShape`、(2) `Mode = "N"`、
(3) 各 peer の可能な在庫集合と sentinel の分離だけになる。右で置換した四定数・七変数はどれにも現れない。
`InventoryDomain(p)` も実行中の `inventory[p]` ではなく、初期行と受信可能行だけからできる集合である。
従って現在の二つの前提は同じ式に展開される。将来この前提に `Case` や live inventory を加えたら、この読替えは再点検が要る。

具体的な未実行の弁別例は [3 peer fixture](../three-peer-draft/P4N3.tla) の C1（左）と B1（右）。
両側を通常の N に固定し、一方が動く間は他方が stutter する次の順を考える。

| 履歴 | その側だけで行う順序 | 後で確かめたい違い |
|---|---|---|
| 左 | C が B から RowRE → RowUE を受信、Issue → Open(C1) → Apply → Resolve → Use | C1 が sealed/done の時点で右 B1 はまだ unused、右 claim も absent |
| 右 | Open(B1) → Issue、B が A から RowUD → RowRD を受信、Apply → Resolve → Use | 左 C1 は変わらず、今度は右 B1 が sealed/done |

初期状態で配送元に必要な行があり、両 slot とも第1 slot なので、先行 slot は要らない。最後に左右の消費行と出力を独立 literal と比較する。
この案が区別するのは**履歴の独立性**であり、異なる全在庫での effective-cut 一致ではない（この二つの成功時は全在庫も一致する）。
また [既存の三者 witness 草案](../three-peer-draft/P4N3Witness.tla) は単一履歴の全 owner を見るため、これを実行しても上の二履歴の実行証拠には数えない。
