---
Type: EVIDENCE
Updated: 2026-12-05
Status: hold-before-launch
Tags: licium, tlc, liveness, receipt
Description: F の先行二試行の終了と、それを起動したサービスの終了を区別する。
---

# 先行二件は完走、親サービスの終了コードは未回収

[既存の F4 計画](PLAN.ja.md)は先行サービスの正常終了も入場条件とした。独立読戻しで次の三つを区別した。

|対象|残っている証拠|判定|
|---|---|---|
|二つの TLC と各 driver|[二行の集計](../extended/dispatch01/summary.tsv)、両 driver の完了マーカー、各 TLC の完了表示・queue 0・exit 0|Published fair3 と Versions fair4 はそれぞれ全探索を完了。|
|外側の dispatcher|[実行器](../extended/dispatch.sh)は二行を記録した**後**、最後に source manifest を照合する。保存した manifest は今も一致する。|両行の記録は確認できる。当時の最終コマンドの戻り値までは記録していない。|
|一回限りの systemd サービス|対象 unit の journal に起動と資源使用量の二件。起動の `JOB_RESULT=done` は終了イベントではない。資源使用量のイベントに exit はない。unit は収集済みで `LoadState=not-found`、`ActiveState=inactive`、invocation ID と終了時刻は空。|停止は確認できるが、収集後の `Result=success` / `ExecMainStatus=0` を当該実行の終了コードとして採用しない。|

これは TLC 失敗の報告ではない。元の条件では F4 を起動しない。子の証跡・停止確認・資源ガードで**将来の一回だけ**を認めるかを依頼者に確認中。このメモは入場許可ではなく、過去の再実行、元の receipt の変更、F4 の予定枠消費はない。独立した C の探索には影響しない。
