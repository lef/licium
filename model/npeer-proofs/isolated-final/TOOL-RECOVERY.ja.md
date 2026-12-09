---
Type: EVIDENCE
Updated: 2026-12-05
Status: tool-identity-checked
Tags: licium, tlaps, reproducibility, recovery
Description: E1 の再起動後、公開配布元ではなく過去の独立再現試験から指定版を回収した記録。
---

# 同じリリース名と同じバイトは別

再起動後、通常のローカルキャッシュの TLAPS は [指定された14成分](../../../publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/tool-successor.sha256)のうち4件が異なった。
内訳は TLAPM 本体、同梱 Java アーカイブ、Isabelle の二つの heap。これは E1 の proof failure ではなく、使う前の検出である。

固定配布物の setup で公式 asset を取得する試みは curl 終了22。さらに匿名の公式 API で、[旧 ID 819873653](https://api.github.com/repos/tlaplus/tlapm/releases/assets/819873653) は Not Found、[同名のローリングタグ](https://api.github.com/repos/tlaplus/tlapm/releases/tags/1.6.0-pre)の現在の Linux ARM64 asset は ID 824759832、SHA-256 `ed37f5267b8a6102df7190b01a80e426169b776147fb9e016b4a0c1722ca34d6` と確認した。代替としてダウンロードも実行もしていない。

以前の独立再現試験（`successor-proof-reader-02`）の永続作業領域に、**旧版そのもの**が残っていた。[当時記録した](../../../publication/pre-rust-assurance-prep/successor-proof/TLAPS-READER-NOTES.md)大きさ 59,697,832 バイトで対象を絞り、保存アーカイブの SHA-256 `fe0cb2f4350efb0606ac058b1891be9da8fbe97ee81140293652c91ec0fbe53d` を照合。同じ試験に残った展開済みツールも、固定マニフェスト全14件に一致した。E1 はこの展開済みツールを読み取り専用で使用する。これは**保存物からの再現**であり、今日の外部 URL だけで新規セットアップできたという結果ではない。ツール自体はリポジトリへ含めない。

後続試行で一時領域に依存しないよう、検証したアーカイブを SHA-256 別の private user cache に複製し、そこから新規展開した。複製前後のアーカイブの digest は一致。展開した全47通常ファイルを、実際の E1 に使った旧展開先と比較して差分なし（両方 symlink なし）。E1 の **14成分** のマニフェストでも新キャッシュを改めて照合し、終了0。初期 reader の8成分だけの検査とは別である。公開配布元が復旧したことは意味しない。
