---
Type: EXPERIMENT-RESULT
Updated: 2026-12-05T12:41+09:00
Status: draft
Tags: licium, verification, multi-head, tla, tlc
Description: E74 と E44/E45 の別々の multi-Head モデルについて、TLC の全探索、途中停止、反例を記録する。
---

# multi-Head の公開前検証 — 依頼 2

**Versions / Roots は最大 4 枝・2 peer、Published Known Heads は最大 3 枝・2 peer まで、今回の実行で探索を尽くした。** いずれも同じ入力集合からの評価が到着順に依存せず、exact 重複で結果が変わらず、途中で未受信の Head（Published では未受理の Head も）を評価の根拠にしないことを、モデル化した全到達状態で確認した。二つは異なる先端の規則であり、統一規則や default の Identity Result は選んでいない。

本試行は正常系のモデル・検査性質を弱めなかった。最初の起動はこの版にはない `-noGenerateSpecTE` option で失敗し、これを除いて再実行した。45 秒で止まった二つの構成は **同じ TLA+ と同じ cfg** を 165 秒上限で再試行し、完了した。個別枝の evidence を分けた Published の 2 枝構成は時間内に完了していない。

## 何をモデル化したか

[RULES.ja.md](RULES.ja.md) は code の対応箇所と不一致を記録する。[MultiHead.tla](MultiHead.tla) は受信・重複再配達は共通の遷移に置き、先端の計算と評価はモードごとに分ける。

| モード | 対応する code の断片 | モデルで加えた有限化と、対応しない範囲 |
| --- | --- | --- |
| Versions / Roots | E74 の `derive_heads` が保存済み `root` Object の直接 parent を隠す部分と、E76 の complete member check、compatible／strict grant–retract の二つの固定判定 | 共通 base、独立した枝 Root、別配送の二つの fact Object、明示 merge Root を使う。strict 用 fixture には一組の target／lineage 一致を置く。欠損を `incomplete` に抽象化し、`<<Root,member>>` は根拠確認用のモデル行で元コードの実出力 format ではない。merge Root に二 facts を残す合成例では一 Head でも strict Conflict は残る。unique-login、resolution 型の別 ancestry、Observation、再起動、六つの実 peer や DB はモデル化しない。 |
| Published Known Heads | E45 の availability join と Authority／Trust revision 内の transitive ancestor reduction、E44 の受理済み branch ごとの rows と `concurrent-heads` 診断 | E44 結果の粒度に合わせ、主 ladder の各枝は Root／members／Publication／受理 evidence の bundle とする。E45 に対応する merge Root／Publication／Attestation は別配送する。枝の evidence も分ける試行は別 cfg。parent edge catalog と Trust revision は固定。別 Authority の受理済み descendant を隔離の control に置く。E44 の SQL の途中行を観測するモデルではなく、E42 の不正 binding／署名検証全般でもない。診断は semantic Conflict ではなく、E51/E51R の全 Definition、E165–E169 の Semantics／Receipt 判定にも対応しない。 |

各 peer が独立に任意の次の配達を選び、許された配達単位の全ての interleaving を探索する。配送済み集合に加えて各 peer の最初の branch 到着と、最後の遷移が重複かを残す。残りの履歴は state に影響しないので同じ状態に合流する。全配送済みだけでなく、同じ途中 cut も比較した。公平な配送・いつか追いつくことを仮定していない。別 cut の同時一致も要求しない。

| 検査 | 実際に比較したもの |
| --- | --- |
| `SameCutAgreement` | 独立に進む二 peer の受信集合が等しい場合だけ、記録された結果全体（Head、評価根拠、行、診断／型付き結果）を比較。候補の純粋関数の同じ式を左右に書く検査ではない。 |
| `DuplicateStable` | cut を変えない遷移の前後で記録された結果を比較する action property。`Repeat` で重複配達自体を遷移に残す。 |
| `NoPhantom` | 結果に現れた Root がローカル受信済み（Published なら pin 済み Authority で受理済み）であり、結果行の member にローカル根拠があることを確認。 |
| `ExactFrontier`・`ResultBoundary` | candidate の ancestry 演算を呼ばない fixture 固有の membership 条件と照合し、既知の並立枝が黙って落ちないこと、未完 closure、strict／compatible の差、Publication の診断・行を検査。 |

## 実行と数字

各 case は `cfg/` の同名ファイル。`bNN` は独立枝数、`pNN` は peer 数、`split` は枝の配達単位も分離した構成。TLC の jar は 1.7.4、起動バナーは TLC2 2.19 rev `5a47802`。同一の Java 17.0.20.1、BFS、worker 1、`-fp 0`、heap 上限 384 MiB、deadlock check 有効。時間は呼び出しの wall 秒。`†` は timeout 前に TLC が出した **最後の progress の数字**で、打切時の最終状態数や到達最大深度ではない。`—` は出力なし。反例で止まった実行は queue が 0 と印字されても全探索ではない。

| 正常構成 | 上限 秒 | wall 秒 | generated | distinct | queue | depth | exit / 判定 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Versions 2 枝・2 peer、最初の起動 | 30 | 0.152 | — | — | — | — | `1` option 拒否、未開始 |
| Versions 2 枝・2 peer | 30 | 6.067 | 31,991 | 3,199 | 0 | 12 | `0` 全探索 |
| Versions 3 枝・2 peer | 45 | 19.482 | 259,573 | 21,631 | 0 | 14 | `0` 全探索 |
| Versions 4 枝・2 peer、初回 | 45 | 45.121 | 31,142† | 7,532† | 5,307† | 6† | `124` 時間切れ |
| Versions 4 枝・2 peer、延長 | 165 | 124.343 | 1,951,475 | 139,391 | 0 | 16 | `0` 全探索 |
| Versions 5 枝・2 peer | 45 | 45.468 | 12,554† | 4,252† | 3,467† | 5† | `124` 時間切れ |
| Versions 2 枝・3 peer | 45 | 45.082 | 19,013† | 4,581† | 3,313† | 6† | `124` 時間切れ |
| Published 2 枝・2 peer | 45 | 14.944 | 153,589 | 12,799 | 0 | 14 | `0` 全探索 |
| Published 3 枝・2 peer、初回 | 45 | 45.703 | 12,275† | 3,330† | 2,460† | 6† | `124` 時間切れ |
| Published 3 枝・2 peer、延長 | 165 | 112.672 | 1,211,379 | 86,527 | 0 | 16 | `0` 全探索 |
| Published 4 枝・2 peer | 45 | 45.041 | 8,386† | 2,895† | 2,371† | 5† | `124` 時間切れ |
| Published 5 枝・2 peer | 45 | 45.065 | 8,860† | 3,393† | 2,905† | 5† | `124` 時間切れ |
| Published 2 枝・2 peer、split | 45 | 45.043 | 14,744† | 4,671† | 3,934† | 5† | `124` 時間切れ |

枝数を `B` とすると、一 peer に対し Versions は `B+3`、Published の bundle 版は `B+4`、split 版は `3B+4` 個の配達単位を持つ。peer 数に対しローカル状態の積が増え、枝数に対し cut と最初の branch の組合せが増える。したがって上の最大は今回の実測であり、長時間や別資源での限界値ではない。

## 壊した版と到達証拠

`Fault` を変える cfg は正常 cfg と同じ遷移を通り、評価根拠の選び方だけを変える。到達証拠の cfg は `Fault = "none"` のまま、狙った状態が「存在しない」とする意図的に偽の invariant に替える。下表の counterexample exit は検査失敗を見逃さなかった・または実際に witness に到達した記録であり、正常系の合格数には含めない。

| case（`raw-controls` は raw 再取得または追加） | 上限 秒 | wall 秒 | generated | distinct | queue | depth | exit / 判定 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `mutant-arrival` | 45 | 5.819 | 783 | 289 | 209 | 5 | `12` 順序反例 |
| `mutant-published-arrival`（raw） | 45 | 5.282 | 4,353 | 1,183 | 819 | 5 | `12` 順序反例 |
| `mutant-duplicate` | 45 | 3.323 | 12 | 12 | 9 | 3 | `13` 重複反例 |
| `mutant-duplicate`（raw） | 45 | 2.617 | 12 | 12 | 9 | 3 | `13` 重複反例 |
| `mutant-phantom` | 45 | 2.698 | 2 | 2 | 0 | 2 | `12` 未受信 Root 反例 |
| `mutant-phantom`（raw） | 45 | 2.501 | 2 | 2 | 0 | 2 | `12` 未受信 Root 反例 |
| `witness-versions-opposite` | 45 | 7.638 | 21,791 | 2,759 | 579 | 9 | `12` 健全到達 |
| `witness-published-opposite` | 45 | 16.982 | 95,857 | 16,162 | 9,314 | 7 | `12` 健全到達 |
| `witness-published-foreign` | 45 | 4.780 | 1,284 | 474 | 366 | 5 | `12` 健全到達 |
| `witness-published-unattested`（split） | 45 | 45.092 | 23,819† | 6,806† | 5,616† | 5† | `124` witness 未到達 |
| `witness-published-unattested-bundle`（raw） | 45 | 4.014 | 1,306 | 485 | 375 | 5 | `12` bundle 構成のみ健全到達 |

中心的な[到着順反例](runs/raw-controls/mutant-published-arrival.log)では、両 peer が同じ `{bundle(1),bundle(2)}` を受信したとき、最初の枝が `1` と `2` で異なった。HeadSet はともに `{1,2}` だが、壊した評価の結果行はそれぞれ `{<<1,1>>}`／`{<<2,2>>}` になり、`SameCutAgreement` が深さ 5 で失敗した。[Versions の健全 trace](runs/bounded/witness-versions-opposite.log) は逆順でも厳格 Definition の Conflict と compatible の complete が一致する状態を、[Published の健全 trace](runs/bounded/witness-published-opposite.log) は 3 枝全部で結果と診断が一致する状態を示した。別 Authority の受理済み descendant は同じ Authority の merge Head を隠さなかった。merge Root と Publication を既に持っていても、Attestation 前に二枝が残る witness は bundle 構成で到達した。split 構成の時間切れをこの witness で置き換えていない。

## 再現と証拠の境界

repo root から実行する。`run-raw.sh` は cache の jar と Java executable を [tools.sha256](tools.sha256) で照合し、別 namespace、固定の仮想 alias、空の継承環境で TLC を起動する。`raw-controls` のログは namespace 内の stdout＋stderr を結合した原バイトで、`.status.tsv` の SHA-256 と一致する。ログに見える固定 alias は隔離内のもので、実際の checkout、tool cache、ユーザー、host の識別値ではない。`initial`、`syntax`、`bounded` は [run-one.sh](run-one.sh) で採取した path 正規化済み transcript であり、raw と区別する。元ストリームの digest を採取しなかった先行ケースは `NA` のまま残した。timeout も起動拒否も [全実行の集計](runs/SUMMARY.tsv) から除外していない。

```sh
sh model/prepublic-multihead/run-raw.sh published-b03-p02 165 model/prepublic-multihead/runs/recheck
sh model/prepublic-multihead/run-raw.sh versions-b04-p02 165 model/prepublic-multihead/runs/recheck
sh model/prepublic-multihead/run-raw.sh mutant-published-arrival 45 model/prepublic-multihead/runs/recheck
sh model/prepublic-multihead/summarize.sh
sha256sum -c model/prepublic-multihead/SHA256SUMS
```

検証用 shell 3 本は `sh -n` と ShellCheck を通過した。文書 2 本の `cs-lint` は 0 MUST、43 SHOULD（相対リンクを blob 参照にする推奨）。raw ログの記録済み digest と、このディレクトリの manifest を照合した。

言えるのは fixed cut／fixed pins／互換な immutable fixtures における、二つの有限モデルの safety。配送されない peer が追いつくこと、広域収束、常時同じ Head、合意・鮮度、unbounded な DAG や peer 数は検証していない。E178–E185 が比較した same-ID／different-bytes、信頼判定と認証の正しさ、Result union、Conflict の一般的表現と default、実 backend／Rust の実装の正しさ、また TLAPS proof や安定仕様を意味しない。元の code 実験は規則の出典であり、この作業で再実行していない。

## References

- [検証依頼 2](../../publication/pre-publication-verification-requests/REQUEST.ja.md)
- [規則と実験対応](RULES.ja.md)
- [TLA+ モデル](MultiHead.tla)
- [全実行の集計](runs/SUMMARY.tsv)
