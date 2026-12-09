---
Type: PLAN
Updated: 2026-07-17T11:00:00+09:00
Status: active
Tags: licium, review, opus, e31, e32, e33, e34, e35
Description: Fresh Opusへ渡すE31–E35 Repository Kernel prototype独立final reviewのscopeと判定基準。
---

# E31–E35 Independent Final Review Request

## Mandate

Fresh Claude Opus 4.8 high-effort processとして、current committed E31–E35 implementation、tests、history、TDD ledger、worklogs、results、日英docsを批判的にreviewする。先行会話の結論を追認せず、repo evidenceと再実行を根拠に独立判定する。

Review対象の中心は`model/PLAN-E31-E35.md`以降のreachable commitsである。Rust production designを要求してはならない。本batchの明示境界は捨てるSQLite＋POSIX sh prototype、sed/awkまで、Python／Perl／Rustなしである。

## Required checks

1. E31 real-file reopenが実際に別processと同じDB fileを使うか。
2. E32 normalized／packed Root constructionとaudited publication failureがatomicか。
3. E33 two-process competitionがwinnerを固定せずexactly one publish、one stale、persistent eventsを検査するか。
4. E34 normalized／packedが異なるphysical pathと同じlogical resultを持つか。
5. E35 forget、Pin、backup、mark、dependency closure、audit-before-delete、layout-specific sweepが分離されるか。
6. publication auditが暗黙Pinにならずlogical handlesを保持する設計がtestsと一致するか。
7. unaudited publication経路が残っていないか。failed audited eventのrollbackが検査されるか。
8. RED→GREEN→REFACTOR commitsが実在し、ledgerのcommit IDs／claimsと整合するか。後付けの架空履歴がないか。
9. Results／日英docsがSQLite fixtureをdistributed、lock-free、production、Spanner、canonical bytes等へ過剰一般化していないか。
10. 全回帰、static gates、CS-MDの記載を可能な範囲で独立再実行する。

追加で、test oracleの循環、false green、SQLite FK／WAL／transactionの誤用、GC mark/sweepの情報欠落、backup failure window、attempt retry、Root edge deletion、layout間非対称など、blockingまたは重要な未開示findingを探す。

## Output contract

Review全文を`model/reviews/e31-e35-final-review.md`へCS-MDとして直接作成する。terminal scrollbackだけをauthoritative evidenceにしない。

- Severity順のfindingにstable IDを付ける。
- 各findingにevidence、impact、minimal correctionを含める。
- Findingがなければ、何を検査した結果acceptedなのかを明記する。
- Supported／unsupported conclusionsを分ける。
- 最終行をexactly `FINAL_COUNTERSIGN_ACCEPTED_E31_E35`または`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35`にする。
- Review file以外のproduction code、tests、PLAN、ledger、results、docsを変更しない。
- Review fileは`apply_patch`で作成し、commitはしない。

## References

- [Plan](../PLAN-E31-E35.md)
- [TDD ledger](../TDD-E31-E35.md)
- [Results](../RESULTS-E31-E35.md)
- [Japanese result](../../docs/repository-kernel-prototype-e31-e35.ja.md)
- [English result](../../docs/repository-kernel-prototype-e31-e35.en.md)
