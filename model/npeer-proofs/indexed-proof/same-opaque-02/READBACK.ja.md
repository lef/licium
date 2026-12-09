---
Type: EVIDENCE
Updated: 2026-12-05
Status: proved-on-parametric-overlay
Tags: licium, tlaps, npeer, agreement
Description: 同一履歴の二者が異なる時点で観測した成功について、全入力一致と実効入力一致の両方を照合した。
---

# 同一履歴：全体が一致しなくてもよいのはどこか

同じ正常なモデル履歴の中で異なる peer が成功したとする。同じ時刻である必要はない。全ローカル入力が等しい場合だけでなく、その他の手元の行が違っても、要求の意味・名前で特定した二つの Root 行・選択対象の行が等しければ、両者が消費した Root／member 行と ID、結果 relation、stdout・stderr・status が一致する。後者は「同じ出力になったから同じ入力だった」とする逆向きの主張ではない。

[初回の失敗](../same-opaque-01/raw-stderr)は43義務中6未閉鎖、終了10、39秒。各定理につき二つの成功観測と一つの比較に必要な仮定が、表示された各小問題に現れなかった。`dd7f1e5e` はこれらを証明中の含意に明記した。モデル、対象命題、結論は変更していない。[修正後](raw-stderr)は[43生成](raw-stdout)・43全閉鎖・終了0、9秒。別々の新規作業場所で strict・1 worker・nofp、メモリ上限768 MiB・swap禁止。scopeのメモリ peak は初回178,851,840バイト、二回目117,755,904バイト。両方とも high/max/oom/oom_kill は0、終了時swapは0。

[入力一覧](inputs.sha256)で[証明済みの出力モジュール](../recorded-opaque-02/READBACK.ja.md)までの5ファイルが同一、ツール照合も同一。追加した証明モジュールは SHA-256 `1836dec8d201b7ef940d0165eabbd13e3a86cbf96d63826738c7c9ce7e34a13a`。証明の対象は同じ三演算子の抽象化、正常モード、固定の行・意味設定と定めた peer/slot 条件に限る。終了への到達、ネットワークの収束、別々の履歴の一致、具体 serializer の正しさはこの実行からは導けない。
