---
Type: AUDIT
Updated: 2026-07-17T14:20:00+09:00
Status: active
Tags: licium, model, audit, e31, e32, e33, e34, e35, repository-kernel
Description: E31–E35 Repository Kernel prototypeのTDD history、executable gates、review remediation、limits、private deliveryを監査する。
---

# E31–E35 Exit Audit

## Verdict

E31–E35のSQLite＋POSIX sh prototypeは、実file reopen、Root/publication atomicity、二process競合、physical layout差し替え、retention／backup／GCという五項目を実行可能なRepository Kernel skeletonとして満たした。Rust production implementationへは進んでいない。

Fresh Opus初回reviewのrequired F-1–F-3はcoverage correctionとindependent mutation再実行で解消され、review末尾markerは`FINAL_COUNTERSIGN_ACCEPTED_E31_E35`である。private origin deliveryだけは本Audit commit後に実行・検証するため、結果をappend-only completion recordへ残す。

## Executable gates

```text
main: 178 evaluations passed
legacy: 3 cases passed
state contract: 4 checks passed
E19-E24 distributed: 6 targeted + 8 negative identities passed
E25-E30 repository kernel: 6 targeted + 11 negative identities passed
E31-E35 kernel prototype: 13 checks passed
standalone self-tests: 26 scripts passed
shell syntax: 66 files clean
semantic rowid in new executable scope: absent
forbidden executable tooling in new scope: absent
Git whitespace: clean
CS-MD relevant files: 0 MUST errors
```

E31–E35は`sh model/run-kernel-prototype-tests.sh`一つで再実行できる。13 checksはnormalized completeness、packed completeness、dependency retention、provenance non-retention、backup succeeded statusを含む。

## TDD and history gate

Plan commit=`900ee925`。RED、GREEN、REFACTOR、review finding、coverage correctionはsquashされず一直線に到達可能である。主な追加cross-boundary cyclesは次である。

```text
e403c813 -> 6c994050  packed Root completeness
23f5cd93 -> e9435919  publication audit / retention separation
d758a486 -> 9b07b08f  audited publication failure atomicity
9b07b08f -> 37a910a5  remove unaudited publication path
27f55453                initial final review changes required
97c37883                bind review coverage gaps
f7172268                record remediation evidence
8eb91219                independent final acceptance
```

Opusは六RED commitsをarchive展開してtestを実行し、全てledger記載の理由でstatus 1になることを確認した。Review後のF-2／F-3は既存behaviorが正しかったため架空のREDを作らずcharacterization testsとして追加し、FK-off mutantとprovenance-retains mutantがそれぞれstatus 1になることでbindingを検証した。

Ledgerは`jj diff --check` option誤用、execution policyによる`rm -f` command拒否、未commit testを`git archive HEAD`へ期待したmutation手順失敗も削除せず保存している。いずれもtest evidenceとして誤分類していない。

## Semantic gates

- E31: 同じSQLite fileを別processでopenし、CurrentとRoot factsを再現する。
- E32: normalized／packedのincomplete Rootをrollbackする。audited publication failureはCurrentとeventをrollbackし、complete proposal Rootを保持する。
- E33: 二process競合はexactly one published、one staleをdurable eventsへ残す。winner identityは固定しない。
- E34: normalized direct membershipとpacked indirectionは同じlogical outputを返し、physical evidenceは異なる。
- E35: forgetはPinだけを外す。GC markはCurrent＋Pins＋dependency closureで、provenanceはretainしない。logical deletion audit後にlayout固有sweepを行う。backupはsource GC後も旧Rootを解決する。
- Publication auditはopaque Root handlesを保持するが、Rootのphysical livenessを強制しない。
- Audited `publish-attempt`が唯一のCurrent advancement pathである。

## Accepted limitations

- PrototypeはSQLite＋POSIX shで確実に捨てる。Rust crate、trait、production APIではない。
- canonical bytes／hash／content-derived Root／Merkle／Git pack／Spanner／distributed GC／performanceは未検証。
- backup copyとsource success updateはatomicでない。backup file側のcopied statusは`pending`で残る。
- backup failed branchはfault injection未実装で未coverage。
- GC deletion auditはRoot／Object IDsを保存するが、削除されるRoot edge自体はauditしない。
- Retractionはschema-reservedでCLI／testsから到達不能。
- multi-scope backup attributionは未定義で、prototypeのeventはlexicographic first scopeのRootを記録する。
- `attempt_id` replay semantics、retention duration、remote backup lifecycle、reader-safe reclamationは未決定。
- E31の追加`sh -c` wrapperはplain kernel invocation以上のisolationを証明しない。

## Independent review

Initial reviewは12 testsがrunnerへ未接続、normalized completenessがFK pragmaへ依存して無test、provenance non-retentionが無testであることをmutationで検出した。Correction後、同じfresh Opus processが13-check runnerと全回帰を再実行し、二つのpreviously surviving mutantsをkillした。

初回`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35`は削除されていない。末尾のauthoritative markerは`FINAL_COUNTERSIGN_ACCEPTED_E31_E35`である。

## Private delivery gate

Public repositoryへは出さない。private `origin`の`main`だけを対象とする。Audit作成時点ではlocal bookmark更新とpushをまだ実行していないため、結果はcompletion recordへappendする。

## References

- [Plan](PLAN-E31-E35.md)
- [TDD ledger](TDD-E31-E35.md)
- [Results](RESULTS-E31-E35.md)
- [Final review](reviews/e31-e35-final-review.md)
- [Japanese design result](../docs/repository-kernel-prototype-e31-e35.ja.md)
- [English design result](../docs/repository-kernel-prototype-e31-e35.en.md)
