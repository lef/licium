---
Type: EVIDENCE
Updated: 2026-12-05
Status: proved-on-parametric-overlay
Tags: licium, tlaps, npeer, recorded-output
Description: 任意 slot の成功出力がその試行の消費行に対応することを、ローカル消費の証明と同じ入力で確認した。
---

[初回](../recorded-opaque-01/raw-stderr)は122義務中2件を閉じられず、終了10、23秒。未閉鎖は `OutStep` の `AttemptDomain'` と `OutputSlots'`。元ログの小問題には必要な更新前の条件が表示されなかった。commit `b85c531e` は補助証明の2行で前提を含意の左辺に出しただけで、`RecordedOutputsThroughout` 以降の定理・証明文は byte 同一。

今回の[生成数](raw-stdout)・[閉鎖数](raw-stderr)はともに122、[終了0](exit)、18秒。どちらの試行も1 worker・strict・no fingerprint reuse、専用 scope・768 MiB 上限・swap 無効で直列実行。二回目の cgroup のメモリ peak は239,783,936バイト、high/max/OOM イベント0、終了時 swap 0。初回との義務の寄せ集めではない。

`RecordedOutputsThroughout` は、成功として記録した各 slot について、`resultRelation` が **その slot の consumedMemberRows** への `ProjectConflictRows` の適用結果であり、stdout がその relation のシリアライズ、status=0、stderr は空であることを示す。`ObservedDoneAt` は、正常系の前提のもとで実際に観測した成功について、この出力条件とローカル消費の完全性を結び付ける。成功に必ず到達するという主張ではない。

[依存側の259義務の閉鎖](../local-opaque-03/READBACK.ja.md)と今回の capture で、P4InputsN（同じ三演算子の overlay）、P4CandidateN、P4StatementsN、P4LocalSuccessN の四つの入力 digest が一致した。実行器・pin・対象モジュールの digest も照合した。**記録と計算の対応**を証明したのであって、具体的な評価器・serializer の実装や、別々の成功記録の一致まではこの結果に含めない。
