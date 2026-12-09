---
Type: EXPERIMENT-DESIGN
Updated: 2026-12-05
Status: pre-run
Tags: licium, tlc, multi-head, p4, composition
Description: 固定した到達可能な二枝の出力と、スケジュールを固定しない P4 N の接続を検査する。
---

# D の補助対照：固定するのは生産側の到着だけ

既存の [Connected](../bridge/Connected.in) は P4 の Open、Resolve、Use、両 peer の retry まで実行順序を決める。その結果を全 P4 N スケジュールに一般化しない。ここでは **同じ接続を P4 の到着順や評価順に依存して通していないか**を検査する。

1. 実際の Versions の New を四回使い、D は G→R、E は R→G の順に Root を受信する。この間 P4 の全状態は Init のまま。MultiHead の fact 配送や Published の規則はこの実験には含まれない。
2. 以後、MultiHead の状態を固定し、変更していない具体版の P4 N の **Next 全体**を有効にする。Open の結果を制約や期待出力で絞り込まない。元の二つの P4 不変条件と deadlock チェックを維持する。
3. 各 peer の到達した出力から既存 adapter でエンコードした Root ID 集合と順序が、実際の各非 unused attempt の要求と一致することを不変条件で調べる。ここは独立に作った二つの値の**照合**であって、P4 が MultiHead だけから要求全体を動的生成したという主張ではない。順序は adapter の外部規則、他の pin と十列行は P4 自身の入力である。

事前予測：最初の四状態は stage=0..3 で互いにも以後とも異なる。stage=4 への到達時点は、P4 の元の Init に一致する。それ以後の producer は固定で P4 の遷移に影響しない。元の N が 68,041 distinct / 深さ 24 なので、**68,045 distinct / 深さ 28**を予測する。完了表示、queue 0、終了 0、両数値を別々に照合する。数が合うだけでは遷移系の同値証明ではない。時間切れ・guard・model error・数違いは区別し、既存の一経路の検査で置き換えない。

モデル：[FreeP4.tla](FreeP4.tla)。設定：[free.cfg](free.cfg)。この文書は実行前予測であって観測結果ではない。
