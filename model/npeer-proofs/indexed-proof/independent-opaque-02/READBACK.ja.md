---
Type: EVIDENCE
Updated: 2026-12-05
Status: proved-on-parametric-overlay
Tags: licium, p4, tlaps, independent-history
Description: 別々の履歴で観測した二者の成功を、全入力と実効入力の二通りで比較した。
---

# 別の経緯で到達した二つの成功を比べられるか

比較できる。左と右にはそれぞれの在庫、試行、seal、重複受信記録、claim、validationTrace、arrivalWindowSeen がある。片方だけが進むことも、違う時点で成功が観測されることも許す。同じ正常モード・fixture・解釈の下で、**成功を両方で実際に観測し、比較対象の入力が一致したなら**、消費したRoot行・member行とそのID、結果relation、stdout、stderr、statusが一致する。一方がまだ不足行を待っている時点で同じ結果になるとは言わない。

| 対象 | 比較の前提（出力は前提にしない） | 判定 |
|---|---|---|
| IndependentTwoPeerAgreement | 要求の意味・pin等に加え、Resolve時のローカル行集合も一致 | 閉鎖 |
| IndependentEffectiveCutAgreement | 要求の意味が一致し、両方のscanで指定したRoot行と選択対象行が一致。他の在庫行の一致は不要 | 閉鎖 |

[初回](../independent-opaque-01/raw-stderr)は65義務のうち SharedInventoryDomain と SharedFixtureShape が未閉鎖（終了10、44秒）。生ログに現れたのは**可能な在庫の範囲と集合条件**であり、両履歴の実行時の在庫ではない。commit `2dfae560` は固定の行、初期・受信候補、在庫の範囲を順に結び、有限集合の共通定義を明示した。実行間で公開する二定理もその証明ブロックも変更なし。

二回目は[70生成](raw-stdout)、[70全閉鎖](raw-stderr)、[終了0](exit)、32秒。標準演算子SeqとLenの左右計4個の展開指示を無視した旨もstderrに残る。これは未証明義務ではなく、警告なしとは報告しない。[入力一覧](inputs.sha256)のうち対象以外の6ファイルと14個のツール照合は[同一履歴の成功記録](../same-opaque-02/READBACK.ja.md)と一致。対象SHA-256は `a1deb4d751c94c3fe7dede2ebf0cbc5a52a29afefed9ba19fcf841b6ac046c37`。両試行ともstrict・1 worker・nofp、メモリ上限768 MiB、swap禁止。scope peakは初回346,451,968バイト、二回目235,945,984バイト、いずれもhigh/max/oom/oom_killは0、終了時swapは0。

任意の有限peer/slot構成のうちFixtureShape等の前提を満たすものが対象。二つの履歴で設定や評価器が異なる場合、必ず両者が成功すること、配送の収束、具体的な三演算子や実装の正しさは証明していない。条件を満たす具体例の探索は、この定理とは別の検査である。
