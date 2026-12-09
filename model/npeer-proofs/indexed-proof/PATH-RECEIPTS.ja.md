---
Type: EVIDENCE
Updated: 2026-12-05
Status: local-correction
Tags: licium, proof, custody
Description: 二件の補助 digest 表のファイル名をリポジトリ相対にし、実際の証明入出力と区別する。
---

最初の exact と opaque の試行で、補助表 `runner-and-pins.sha256` に実行ディレクトリの prefix が入った。ローカルの新しい commit で、この二表の各行の**ファイル名から共通 prefix だけ**を除いた。両方とも旧表を同じ変換に通した結果と全バイト一致し、各 digest は当該ローカル commit（exact: `f88602a9`、opaque: `da24fc73`）の追跡ファイルから再計算して一致した。証明ソース、solver の stream、終了値、失敗した義務の行は編集していない。

履歴を改変していないので旧ローカル commit の補助表には旧表記が残る。これを履歴ごと外部へ出してよいという判断ではない。私的な検証パケットから配布候補を作る際は配布対象の tree を別途選定・照合する。
opaque-01 の補助 diff にも scratch のファイル名があったため、最初の二行だけを `source/P4InputsN.tla` と `stage/P4InputsN.tla` のラベルにした。差分の hunk 本体（3行目以降）は履歴との byte 比較で一致した。これも solver の出力ではない。
