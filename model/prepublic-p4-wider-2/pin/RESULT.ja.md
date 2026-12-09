---
Type: EVIDENCE
Updated: 2026-12-05
Status: private
Tags: licium, p4, pin, tlaps, tlc, request-2
Description: REQUEST-2 C5。slot ごとの異なる要求文字列、到達可能な成功、合意定理の前提を照合する。
---

# C5　pinText の異なる二つの成功

**公開用の一文。** 固定した二つの Root と評価条件を共有する P4 モデルでは、slot の pinText が異なる成功試行が実際に到達でき、pinText 一致の前提を外しても、同じ確定在庫からの消費と結果の一致が証明できた。

元の定理は strict 111/111、pin 一致だけを外した定理も strict 111/111、依存モジュールは検査対象 217/217 で閉じ、いずれも終了0。具象の無制約 N は 68,041 distinct、queue 0、終了0。途中で閉じなかった試行も下表に残した。

**元の主張。** 同一の正常な履歴で、D と E の成功試行をそれぞれ観測し、確定したローカル在庫、順序付き Root、Root ID 集合、pinText、残りの要求条件と適用 claim が一致すれば、両方がローカルで完備な入力を消費し、消費した Root・member、結果 relation、stdout、status、stderr が一致する。観測時刻は異なってよい。

**広げた主張。** 上記の前提から `a.request.pinText = b.request.pinText` の一項だけを外し、同じ結論を要求する。両方の定理に `Mode = "N"`、`SentinelSeparated`、同一の `Spec`、D/E の slot 所属、二つの done 観測が残る。弱めた結論はない。[元の定理](source/proof/P4Agreement.tla)・[一項削除版](source/drop/P4Agreement.tla)

## 入力変更と具体的な到達

以前は全 slot の要求ラベルが `r-d,r-e` であった。今回は E1 だけを `label-e1` とし、D1、D2、E2 は元の文字列を保持した。具象用・証明用の `RequestBody(s)` に同じ一行の変更を適用した。候補、独立 oracle、judge、N.cfg を以前の N とバイト照合した。正規化器や pin パーサの追加はない。固定 evaluator の `ScanLocal` は別フィールドの `request.rootOrder` を読む。[入力生成](prepare.sh)・[N 設定](source/tlc/N.cfg)・[以前の非空振り判定](../../../publication/pre-rust-89-candidate/nonvacuity/RESULT.ja.md)

| TLC 検査 | generated | distinct | queue | depth | 時間 | 終了 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [無制約の N](n01/log)　NormalSafety、NormalTerminalOutput、deadlock 検査 | 203441 | 68041 | 0 | 24 | 4分57秒 | 0 |
| [指定した witness 経路](path01/log)　各辺を元の時間的 action 条件でも検査 | 19 | 18 | 0 | 18 | 3秒 | 0 |
| [同じ経路で witness の到達を否定](witness01/log)　NoWitness 違反 | 18 | 18 | 0 | 18 | 22秒 | 12 |

N は追加制約・対称性・状態射影を使わず完了した。以前の N と generated / distinct / queue / depth がすべて一致した。指紋衝突の推定確率は楽観値 5.0E-10、実指紋による値 7.4E-10。指定経路の完了行はその経路だけを数え、終了12は目的の反例による停止である。全行で TLC 1.7.4 配布 jar（表示 2.19）、固定 Temurin JRE 17.0.20.1、Serial GC、heap 上限256 MiB、1 worker、fp 0、seed 1。N の時間上限900秒、経路は各60秒。[実行器](run-tlc.sh)

経路は元の Init から Issue、各 peer への実際の Root と fact の受信、D1、E1、E2 の順に各 Open・Apply・Resolve・Use を実行する。D1 は pc=9 で done、E1 は pc=13、E2 は pc=17 で done。最後は stutter でき、公平性を課さない元の Spec に延長できる。肯定検査では `[][Next]_vars` を経路のガードから独立に検査した。到達否定の生ログは全18状態を収録する。[経路・観測定義](PinWitness.tla)・[証明式から抜いた比較条件](PinFacts.tla)

| 同じ履歴の成功ペア | pinText | 元の EqualInputs | pin 一項削除 | 元の Agree |
| --- | --- | --- | --- | --- |
| D1 と E1 | `r-d,r-e` と `label-e1` | 偽 | 真 | 真 |
| D1 と E2 | 両方 `r-d,r-e` | 真 | 真 | 真 |

したがって元の含意は D1/E1 の観測について前提が偽であり、このペアに一致を要求しない。D1/E2 が元の前提の充足例で、D1/E1 が広げた前提を真にする追加の例である。D1/E1 は結果2行・89バイトまで一致し、各 resultInput はそれぞれの要求を保持するため記録全体は異なる。両方の成功は同じ10行の確定在庫と同じ順序付き Root を使った。

**異なる Root を選ぶ場合。** 別の演算対照では、同じ10行を与え、順序付き入力を `<<r-d,r-e>>` から `<<r-d,r0>>` に変更した。後者の実際の ScanLocal は u-e を選ばず、ProjectConflictRows は compatible の1行を返す。前者は u-d と u-e の conflict を含む2行である。この対照は既存の演算子への入力で、後者の要求が今回の Spec で発行されたという witness ではない。どちらの合意定理にも rootOrder と rootIds の一致が残る。pinText を解釈して Root を選ぶ実装、別履歴、任意の入力や実 backend には適用範囲を広げない。

## 証明の範囲

| strict TLAPS の試行 | 生成 | 当該モジュールの検査結果 | 終了 |
| --- | ---: | --- | ---: |
| [元の P4Agreement、異なるラベルを持つ入力](proof-with-04/stderr) | 111 | 111 件すべて閉じた | 0 |
| [pin 一項削除、初回](proof-without-04/stderr) | 111 | 2 件未解決（初期出力の field domain、Fail 後の OutputOK） | 10 |
| [pin 一項削除、同じソースの再試行](proof-without-05/stderr) | 111 | 111 件すべて閉じた | 0 |
| [依存 P4LocalSuccess、仮想アドレス上限 512 MiB](proof-local-03/stderr) | 218 | 検査対象 217 のうち 6 件未解決。stdout に minor heap 予約失敗 | 10 |
| [依存 P4LocalSuccess、プロセス群のメモリ上限 512 MiB](proof-local-04/stderr) | 218 | 検査対象 217 のうち 5 件未解決 | 10 |
| [依存 P4LocalSuccess、同じソースの再試行](proof-local-05/stderr) | 218 | 検査対象 217 件すべて閉じた。従来と同じ内部 SUFFICES 1件は生成のみ | 0 |

証明は毎回新しい作業場所と cache で、strict、nofp、1 worker。通常は180秒、内部タイムアウト倍率1。再試行は420秒、倍率6とし、512 MiB の cgroup 制限と swap 上限0を維持した。with/without とも証明本文は同じで、失敗時にも定理を修正していない。前二つのツール候補はそれぞれ14項目のうち4個・3個の hash が一致せず、いずれも事前照合が終了1で停止した。これらは証明器の実行に含めない。[事前照合1](proof-local-01/tool-check)・[事前照合2](proof-local-02/tool-check)・[成功時の照合](proof-without-05/tool-check)

`CutEquality` が参照する比較対象は確定時のローカル行集合と `request.rootOrder` である。両側の完備な消費と `Output` を合わせて `Agree` を導く。異なる peer、slot、要求ラベルは resultInput 全体に残る。定理の結論は resultInput 全体の一致を含まない。

proof 側は従来どおり CommaTokens、AsciiLess、SerializeConflictRows の3演算子を抽象定数とする。同一の演算子、等しい引数に対する置換以外にこれらの意味論を仮定していない。具象 witness は3演算子を実定義で評価した。証明に追加の公理や OMITTED はない。証明文の局所的 ASSUME は各補題・定理の明示前提であり、到達性を与えるものではない。[既存の3箇所の対応](../../../publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/lineage/three-spans.diff)

## 再照合と再実行

repo root から保存物を検査する。再実行の各出力先には未使用の名前を渡す。TLC はピン一致の JRE と jar、TLAPS は successor の14項目に一致する tool directory を使う。以下の tool はローカルの相対パス例。実行時の絶対パスは記録していない。

```sh
p=model/prepublic-p4-wider-2/pin
sh "$p/verify.sh"
TLC_CACHE=tool/tlc sh "$p/run-tlc.sh" N replay-n
TLC_CACHE=tool/tlc sh "$p/run-tlc.sh" path replay-path
TLC_CACHE=tool/tlc sh "$p/run-tlc.sh" witness replay-witness  # 期待する終了は12
TLAPS_TOOL=tool/tlaps sh "$p/run-proof.sh" with replay-with
TLAPS_TOOL=tool/tlaps PIN_PROOF_BUDGET=extended sh "$p/run-proof.sh" without replay-without
TLAPS_TOOL=tool/tlaps PIN_PROOF_BUDGET=extended sh "$p/run-proof.sh" local replay-local
```

対象の終了値は個別の exit ファイルに記録した。ツール照合で止まった場合は preflight-exit に分けた。TLC のログは状態、指紋推定、進捗、診断を保持し、sandbox 内のパス接頭辞を相対表記にし、起動行のプラットフォーム情報を伏せた。証明ログは stdout と stderr を別に保持し、同じ接頭辞処理をした。各実行の source.sha256 は入力ファイル名を基準にしている。
