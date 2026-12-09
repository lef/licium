---
Type: REPORT
Updated: 2026-12-02T08:45:00+09:00
Status: bounded-evidence
Tags: licium, p4, tlc, tlaps, parser, serializer
Description: 証明用に抽象化した三演算を、元のP4入力に戻して二つのRootの具体値と独立の期待値を比較した結果。
---

# 証明で脇に置いた三演算は、実際の二つのRootで何を返すか

TLAPSの安全性証明はparserと直列化の意味を仮定しない。そこで、**別の問い**をTLCにかけた。元の二つのRootを元のparserで読み、そのmember行からConflictを投影し、元の順序比較と直列化でテキストにしたとき、独立に書かれた期待値に一致するか。固定したこの入力については一致した。

| 構成 | 実測 | 読み方 |
| --- | --- | --- |
| [healthy](runs/initial-01/healthy/stdout) | 終了0、3状態生成／2状態識別、未処理0 | 両Rootのレコード、各member集合、選ばれた行集合、完全な関係、改行を含む出力がそれぞれ期待値に一致。 |
| [reached](runs/initial-01/reached/stdout) | 終了12、状態2で `NoCheckedWitness` 違反 | 検査対象状態に本当に到達した。初期状態だけで成立したのではない。 |
| [empty-parser](runs/initial-01/empty-parser/stdout) | 終了12、状態2で `ExactMembers` 違反 | bridge側の `ReadMembers` が常に空集合を返す分岐を選ぶと、Root自体は同じでもmember検査で区別する。元の `P4Inputs` は変更していない。 |
| [drop-lf](runs/initial-01/drop-lf/stdout) | 終了12、状態2で `ExactBytes` 違反 | 関係を変えずに直列化後の末尾改行だけを落とすと、テキスト比較が検出する。 |

[モデル](LiteralBridge.tla)では、候補側は元の `P4Inputs` から値を計算し、`P4Expected` は比較側だけが参照する。[実行スクリプト](run.sh)・[入力とツールの照合](runs/initial-01/pins.check)・各構成の引数、標準出力、標準エラー、終了値、開始・終了時刻を保存した。再実行はこのディレクトリで `sh run.sh 新しい識別子`。既存の記録は上書きしない。

これは固定した二つのRootの**具体例**であって、任意の文字列に対するparser・順序・直列化の正しさの証明でも、TLAPSが元の再帰定義を検証できたという報告でもない。実際のP4の遷移、分散配送、実装CLIもこの2状態モデルでは実行しない。[未解釈parserについての負の対照](../core-reference-semantics-preparation/cycle-01/post-p4-safety/oracle-control/RESULT.md)と合わせて読む。
