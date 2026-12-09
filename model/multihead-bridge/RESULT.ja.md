---
Type: EVIDENCE
Updated: 2026-12-05
Status: completed-with-limits
Tags: licium, multi-head, p4, verification
Description: Versions の受信集合から P4 の固定二 Root 要求へ渡せる部分と、渡せない入力を分けた条件付き証明と有限の実行例。
---

# 第二弾 D — 渡せるのは Root 名、全評価入力ではない

**A の同一 cut からだけでは P4 の EqualInputs は従わない。** 同じ二枝を持つ時点で、二者のローカル行在庫が実際に違う [stage 4 の反例](bridge/runs/controls/NoDifferentInventory/stdout)を得た。Root 名に限れば、A の Versions / Roots 側の実結果に、今回だけの明示的な対応を施し、P4 の二 Root 要求と照合できる。Published と P4 の接続、全 Core の refinement、二つの評価器の出力一致は主張しない。

| 定理 | 結果・条件 |
|---|---|
| RootEncodingAgreement | 閉じた。同一受信 cut を持つ任意の二 peer で、Root 名変換の成否と出力が一致する。 |
| FixedShellInputAgreement | 閉じた。ただし両枝の揃った Head 出力、P4 の固定要求テンプレート・共通の順序規約を使い、**同じ全行在庫と同じ適用 claim を別途渡す場合だけ**。そのとき実際の P4 EqualInputs の全比較が成立する。 |

[strict TLAPS の生出力](bridge/runs/proof-03/stderr)は **31/31、終了0**。A の [VersionsProof](../prepublic-multihead-tlaps/VersionsProof.tla) の SameCuts は仮定でなく、同じファイルで別途 [86/86、終了0](../prepublic-multihead-tlaps/runs/proof/versions/stderr)。最大 branch 数や peer 数は置かなかった。A の Params と Init / Next が前提である。bridge に未証明補題、OMITTED、追加の公理はない。P4 標準 proof surface の CommaTokens、AsciiLess、SerializeConflictRows は自由な演算パラメータのままで、変換は呼び出さない。これらが正しく parse／serialize することは示さない。

## 対応する欄／しない欄

[P4 の仮定・Init 一覧](ASSUMPTIONS.ja.md)と [adapter 定義前の元データ型の対応](MAPPING.ja.md)が出発点。[adapter](bridge/adapter.inc)は新しく加えた fixture の境界であり、元々 Root の集合に順番があったと解釈しない。

- A の Grant の枝名を r-d、Retract の枝名を r-e と読む。**名前だけの対応**であり、P4 の枝の member が grant / retract という意味ではない。一枝は該当する一要素の集合と列、二枝なら二要素の集合と P4 固定順の列。Base や merge 等が混ざれば unmapped と元の HeadSet を返す。無対応の要素を黙って捨てない。
- P4 RequestBody が認めるのは二枝の組だけ。一枝の変換が違うことは観測可能だが、正規 P4 N に一枝の要求を投入したとは言わない。二枝のときだけ、変換した rootIds / rootOrder が元の RequestBody の両欄と本当に一致することを FixtureEncoding が示す。
- P4 の順序規約、pinText、二つの implementationSourcePins、command、profile、checkedDefinitionRows、claimId、checkerAssumption は元の P4 テンプレートが供給。適用 claim と localAtResolveRows は呼出し側から渡す。[Wrap と Joint](bridge/proof/BridgeProof.tla) はそれらの出所を分ける。slot/peer は各要求で異なり得、EqualInputs の比較対象ではない。
- A の basis / rows は P4 の十列 row やその inventory でない。実際、下記 schedule では A の二つの Fact を配送せず、A の Versions 結果は incomplete のままでも P4 は自分の二つの login fact と定義行から正常に評価する。これを同じ conflict の導出と読まない。
- P4 の到達履歴、両側 done、sentinel 分離、同一／独立履歴の時間的観測、effective cut の SourceScan / SelectedSource は A の結果から出ない。Wrap は比較に必要なフィールドの入力レコードであり、任意の Wrap が実行中の P4 Attempt だとは言わない。

## TLC：25 step に限定した接続例

[Connected](bridge/tlc/Connected.tla) は元の P4Judge の NormalSafety / NormalTerminalOutput、元の Init と各 action を使う。A の二つの実際の受信機は自分の枝を先に、相手の枝を後に受信する。初期状態から各 New / Repeat で進み、両枝で Opposite order の記録を保つ。受信した remote Root に対応する実 P4 ReceiveNew を同じ step で行い、変換結果への membership を検査する。二つの P4 fact 配送・重複・Issue の後は、固定四 slot の Open / Apply / Resolve / Use を進める。Open の実 post-state の rootIds / rootOrder とその場の変換出力が一致するときだけ進む。最後は元の Quiesce が可能で全四 slot が done。

**この schedule の構成を尽くしただけ**。二者が違う順で受信する一つの接続例であり、P4 N の全 schedule、A の全 cut と P4 の全 schedule の積、liveness の証拠ではない。stage 2 の単独枝、stage 3 の片側だけ二枝、stage 4 の両側二枝を通り、常に同じ入力を返す変換ではない。

| 実行 | generated / distinct / queue / depth | wall秒 | exit・意味 |
|---|---|---:|---|
| connected-01 | NA / NA / NA / NA | 3.574 |150、括弧不足、未開始 |
| connected-02 | 5 / 5 / 0 / 5* | 3.869 |75、TLC が INSTANCE 内の変数タプルの UNCHANGED を展開できず停止 |
| [connected-03](bridge/runs/connected-03/stdout) |27 / 26 / 0 / 26|4.707|0、完了表示あり・違反なし |
| [NoEarly](bridge/runs/controls/NoEarly/stdout) |3 / 3 / 0 / 3|2.528|12、二者の異なる一枝を確認 |
| [NoDifferentInventory](bridge/runs/controls/NoDifferentInventory/stdout) |5 / 5 / 0 / 5|2.415|12、同じ A cut・同じ結果でも違う P4 在庫を確認 |
| [NoDone](bridge/runs/controls/NoDone/stdout) |26 / 26 / 0 / 26|3.105|12、全四 slot が終端に到達 |
| [wrong-order](bridge/runs/controls/wrong-order/stdout) |10 / 10 / 0 / 10|1.956|11、二枝の変換順だけ逆転したため最初の Open と不一致、deadlock |

*connected-02 の 5 は最後に表示された trace の State 番号で、完了 depth ではない。修正は UNCHANGED に元と同じ四変数をその場で列挙することだけ。TLC 2.19、1 worker、SerialGC、最大192 MiB、fp 0、seed 1。queue 0 でも失敗の行は全探索の成果に数えない。

## 非空振りと残った境界

| 対象 | 前提を一つ外す | FALSE | 結論を一段強める |
|---|---|---|---|
| RootEncodingAgreement | 同じ cut を要求しない。stage 2 の一枝同士が反例 | 健全な stage 0 がある | すべての結果を二枝として受理。初期 Base と一枝が反例 |
| FixedShellInputAgreement | 全在庫一致を外す。stage 4 の二者が反例 | 同じ二枝を持つ stage 4 がある | Wrap レコード丸ごと一致。異なる slot / peer は一致しない |

[6つの target wrapper](bridge/runs/controls)はすべて論理 obligation 未証明で exit 10。これだけでは別名を付けた述語を solver が展開しなかった影響もあり得るため、[追加の6件](bridge/runs/full-controls)では、元の全モジュールの該当定義か結論だけを変え、証明行は不変にした。全件で構文解析・義務生成に成功し、31件中ちょうど1件が未証明（exit 10）。前提の変種は MappedState / JoinedState の実際の証明行で失敗した。これを syntax error と取り違えない。

同じ二枝・同じ全入力の成功状態から、P4 入力の片方だけの pinText、rootOrder、要求 closure にない RowR0 を個別に変えると元の EqualInputs が偽になることも最終 invariant で検査した。これらの対照値を stock N の到達可能な値とは呼ばない。対して stage 4 の在庫差は実際の両モデルの到達状態である。最初の証明試行では FixtureEncoding の1件が未証明（1/18、1/27、各 exit 10）。枝から名前・順序・レコードを作る段階を分け、同じ結論を閉じた。

## 再現

元の配布 artifact・A の定義／証明、P4 EqualInputs の元バイトと保存ログの照合は [verify.py](bridge/verify.py)。P4 proof と TLC の module を同一探索パスに混ぜない。次は repo root から、tool/tlaps に pinned tool を置いた場合。実行中のファイルを編集しない。

    a=model/prepublic-multihead-tlaps
    d=model/prepublic-multihead-to-p4/bridge
    python3 "$d/verify.py"
    python3 "$d/prepare.py"
    TLAPS_TOOLS=tool/tlaps python3 "$a/run.py" proof BridgeProof "$d/proof" "$d/runs/reproof" 150
    TLC_HEAP_MIB=192 python3 "$a/run.py" tlc Connected "$d/tlc" "$d/runs/replay" 90 "$d/connected.cfg"
    TLAPS_TOOLS=tool/tlaps TLC_HEAP_MIB=192 python3 "$d/checks.py" "$d/runs/recontrols"
    TLAPS_TOOLS=tool/tlaps python3 "$d/full-controls.py" "$d/runs/refullcontrols"

実 backend、Rust、実装 trace、認証、異なる Authority／pins、公開承認は対象外。
