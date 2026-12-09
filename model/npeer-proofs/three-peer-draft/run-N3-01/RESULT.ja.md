---
Type: EVIDENCE
Updated: 2026-12-05
Status: bounded-incomplete
Tags: licium, p4, npeer, tlc, nonvacuity
Description: 3 peer各1 slotの正常系探索は600秒で時間切れ。最終進捗と完走判定、未起動の到達例を区別する。
---

# E5：正常系は探索未完、到達例は未確認

TLCで3 peer（A/B/C）、各1 slot、二つの固定Root、十行を探索した。[実際の設定](input/N3.cfg)は通常のSpec・NormalSafety・NormalTerminalOutputとデッドロック検査。探索順や到達先を絞らず、1 worker・固定seed・具体演算子を使用した。3 peer各2 slotの旧Peer3の継続実行ではない。

| 処理 | 観測 | 判断 |
|---|---|---|
| N3 | [stdoutの最後の進捗](stdout)は generated 1,503,467、distinct 343,920、queue 32,259、深さ18。[600秒](elapsed-seconds)、[timeoutを含む子コマンドの終了値124](exit)、[stderr](stderr)は0バイト | 完了表示・queue 0・完走時の衝突確率はない。違反・deadlockの表示もないが、安全性の全探索成功には数えない。この数は停止瞬間の正確な数ではなく最終進捗。 |
| N3Witness | 未起動 | 正常完走を開始条件としたため。3者が一致する具体例が存在しないとは言えないし、取得したとも言えない。 |

起動は `sh model/prepublic-p4-npeer/three-peer-draft/run-scoped.sh N3`。[8入力](inputs.sha256)を実行後にも照合、[ツール照合](tool-check)は110件。JVMのGCに関する警告はstdoutにある。生stdoutのSHA-256は `e728c50bedbd4e8a43b2c03a9444cff792d30ccc50eed10abd4facf6b69e6375`。上位runnerは[不完了](outcome)を返して終了1。scope最終読戻しはpeak 672,571,392バイト、memory.events のhigh=515、max=0、oom=0、oom_kill=0、oom_group_kill=0、終了時swap=0。高水位による抑制とOOMを区別する。制限拡大・自動再試行はしていない。

有限添字の[条件付き一致の四定理](../../LINEAGE.ja.md)とは別の証拠。定理は成功を観測し入力条件が揃った場合の帰結を述べ、この未完走の探索はその前提を満たす三者の成功を独立に確認したものではない。
