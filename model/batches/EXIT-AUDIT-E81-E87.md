---
Type: WORKLOG
Updated: 2026-08-08T00:00+09:00
Status: confirmed
Tags: licium, model, sync, e81-e87, exit-audit, convergence
Description: E81–E87のrequirements ordering、runtime evidence、negative controls、claim scopeを監査する。
---

# E81–E87 Exit Audit

## TDD Ordering

```text
1263510a Freeze E81-E87 filesystem sync acceptance
34e3dc37 Record E81-E87 missing-runner RED
f1d897db Add E81-E87 command-contract RED tests
a63086fe Implement filesystem Sync contract experiments
8a32aadf Sharpen E86 Definition-relative conflict
f5d1e05f Add receiver-misbind Sync RED
48817ce6 Bind Sync sessions to receiver cuts
3ed53286 Add Sync completion-audit REDs
fe56718f Close filesystem Sync evidence gaps
bc2d33c0 Restore Sync source profile compliance
b859ce04 Add checksum identity alias RED
df20a56e Compare exact Object bytes for Sync delta
a2f62025 Extend checksum identity RED through transfer
cb2d10fa Prevalidate Sync collisions by exact bytes
```

Plan／Acceptance／32 expected rowsはsourceより先に固定された。missing runnerはstatus 2、
command-contract ShellSpecは3 examples／3 failuresを実在REDとして記録した。performance
refactorとE86 pin強化でexpected TSVを変更していない。

## Acceptance Coverage

| Gate | Evidence | Status |
| --- | --- | --- |
| fixed outputs | seven TSV files, 32 exact rows | GREEN |
| negative controls | all 14 forbidden outcomes rejected | GREEN |
| fresh schedules | normal／reverse reports byte-identical | GREEN |
| continuous writes | 12 cohort deadlines×6 peers／96-object epoch-12 prefix | GREEN |
| drain convergence | 146 Objects on all six peers | GREEN |
| restart／resume | accepted prefix／receipt／full Repository bytes stable | GREEN |
| shell behavior | 5 unit examples and full scenario under yash／dash／busybox sh | GREEN |
| exact dev-sh profile | published main commit and pinned ShellSpec | GREEN |
| prior regression | E74–E80、BC01、63 protocol suites、E41–E47 targeted | GREEN |

## Aggregate Receipt

```text
E81_E87_STATIC_VALID
E81_E87_SHELLSPEC_VALID
E81_E87_VERIFY_VALID
E81_E87_SELF_TEST_VALID
E74_E80_ALL_VALID
7 publication/view targeted tests and 10 negative identities passed
E81_E87_ALL_VALID
```

completion correctionsのexact source revision `cb2d10fa`からaggregateをfresh rerunし、
五unit examplesとfull scenario×三shell、32 relations、14 controls、全delegated regressionsが
GREENとなった。command statusは0、stderrは0 bytesだった。

## Claim Audit

continuous-write claimはfinite 12-epoch witnessと五round prefix boundに限定する。全peerの
latest stateがwrite中に同時一致するとは主張しない。drain後のequalityはquiescenceを使う。
五round boundはepoch-12 snapshotだけから推定せず、12 cohort deadlinesそれぞれを六peerで
直接比較した。

Syncはadmission済みpeer／inputを仮定する。DoS、quota、malicious input retentionをCoreへ
持ち込まず、same Object ID／different bytesだけをwell-formedness failureとして扱う。

E85はSyncがHead acceptance stateを生成しないこととincomplete Root非漏洩を観測する。
partial Viewはstatus labelではなくempty stdoutで検査した。Trust evaluator自体の再検証は
delegated E41–E47／E74 aggregate regressionであり、新しい
Trust protocolの証拠ではない。

POSIX `cksum`／byte countはtransport payload evidenceでありObject identityではない。
planとreceiver collision prevalidationはactual row bytesを比較し、constant-checksum fixtureで
checksum aliasがdelta欠落やvalid-prefix rollbackを起こさないことを検査した。

## References

- [Plan](PLAN-E81-E87.md)
- [Acceptance](ACCEPTANCE-E81-E87.md)
- [Results](RESULTS-E81-E87.md)
- [Completion Audit](COMPLETION-AUDIT-E81-E87.md)
- [TDD Ledger](TDD-E81-E87.md)
- [Final Self Review](reviews/e81-e87-final-self-review.md)
