---
Type: AUDIT
Updated: 2026-07-17T03:20:00+09:00
Status: active
Tags: licium, model, audit, e25, e26, e27, e28, e29, e30
Description: E25–E30 Repository Kernel experimentsのexit gates、recording deviation、final countersignを監査する。
---

# E25–E30 Exit Audit

## Verdict

E25–E30のexecutable evidence、oracle precedence、negative controls、回帰、文書境界は満たされた。Final review初回の変更要求8件は全て解消され、末尾markerは`FINAL_COUNTERSIGN_ACCEPTED_E25_E30`である。

## Executable gates

```text
main: 178 evaluations passed = pre-batch 154 + new 24
new manifests: E25/E26/E27/E28/E29/E30 = 4/5/3/4/4/4
new targeted suite: 6 passed
new negative identities: 11 status-1 output mismatches across 6 outer scripts
legacy: 3 cases passed
state contract: 4 checks passed
E19-E24 regression: 6 targeted + 8 negatives passed
standalone self-test scripts: 26 passed
positive and negative evaluators: 35/35 explicit ORDER BY
semantic rowid: absent
shell syntax: clean
CS-MD: 0 MUST errors
Git whitespace: clean
```

## Oracle and correction audit

24 expected filesはsource/evaluatorより前のcommit `9652214`で固定された。唯一の変更はaccepted Acceptance reviewが要求したE29 retained-fact count correction `e4be926`である。run commit `09457776`とreview correction `74878c8f`はexpected filesを変更していない。

E30 diagnosticの初回REDは、missing occurrenceのopaque IDに加えてid/value bytesを返したことによる。expectedを動かさずevaluatorをtyped detail contractへ合わせた。Final reviewerはkind-aware normalizationを外してREDをbyte-identicalに再現した。

## Recording deviation

PLAN l.92は各EのRED、GREEN、negative、REFACTORを個別commitするよう要求したが、実際の六実験は単一commit `09457776`へまとめられた。E25–E29は初回green、E30 diagnosticsだけがbatch中のREDだった。段階別commitsは存在せず、個別到達可能とは主張しない。

この逸脱はTDD Correction 2、全六worklogs、RESULTS、初回final reviewにappend-onlyで保存した。後から履歴を書き換えて架空のRED commitsを作らない。これはtraceability defectの開示とdispositionであり、final reviewerはoracle precedenceと実験evidence自体には影響しないと判定した。

## Evidence boundary

- E26はfinite diamond fixtureでありarbitrary DAG resolutionを証明しない。
- E27のstate equivalenceはcontent-derived Rootを採用しない。
- E28 exact representation labelsはcanonical bytesやhashではない。
- E29はfixture-given serializationsで、concurrency、contention、CAS atomicityを実行していない。
- E30はreal pack backend、Spanner、performanceを検証していない。
- retention、forget、backup、GCは未決である。

## Review disposition

初回final review `FINAL_COUNTERSIGN_CHANGES_REQUIRED_E25_E30`は削除されていない。F-F1–F-F8の訂正後、同じOpus processがsuite再実行とadversarial mutationを行い、全件resolvedとして`FINAL_COUNTERSIGN_ACCEPTED_E25_E30`を追記した。

## References

- [Plan](PLAN-E25-E30.md)
- [Acceptance](ACCEPTANCE-E25-E30.md)
- [TDD Ledger](TDD-E25-E30.md)
- [Results](RESULTS-E25-E30.md)
- [Acceptance Review](reviews/e25-e30-acceptance-review.md)
- [Final Review](reviews/e25-e30-final-review.md)
