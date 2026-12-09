---
Type: RESULT
Updated: 2026-07-17T10:40:00+09:00
Status: active
Tags: licium, model, e31, e32, e33, e34, e35, repository-kernel
Description: SQLite＋POSIX sh Repository Kernel prototypeのE31–E35 TDD実測、支持されるcontract、限界、回帰を保存する。
---

# E31–E35 Results

## Outcome

捨てる前提のSQLite＋POSIX sh prototypeで、Repository Kernelの骨格を実file上へ接続できた。Rust、Cargo、Python、Perl、threads、network serviceは導入していない。

五項目に加え、境界を横断する三つの最小反例をRED→GREENで固定した。

- packed Rootへmissing Objectを要求してもcomplete扱いしない。
- publication auditを暗黙のretention rootにしない。
- audited publication failureでCurrentとeventを同じtransactionから漏らさない。

Targeted setは12/12 greenである。

## Observations

### E31 — Real file and restart

別々のCLI processesが同じSQLite fileへObject、Root、Currentを保存し、process終了後のreopenで同じopaque Rootとlogical factsを返した。これはSQLite file persistenceの観測であり、crash durabilityやremote replicationの証明ではない。

### E32 — Atomicity

Root construction途中のfailureはnormalized／packedの両layoutでRoot inventory全体をrollbackした。publication途中のfailureはCurrentとpublication eventをrollbackし、別transactionで完成済みのproposal Rootを保持した。

### E33 — Competing publication

同じexpected Rootから開始した二OS processesは、SQLite serialization後にexactly one `published`とone `stale-expected`をpersistent eventsへ残した。winnerは固定せず、両proposal Rootsはpublication時点でresolve可能だった。

Unaudited `publish`経路は、audited failure semanticsを検証した後に削除した。同一`attempt_id`の再送は現在PRIMARY KEY failureであり、result-idempotent retry contractは決めていない。

### E34 — Layout replacement

normalized layoutはRootからObjectsを直接参照し、packed layoutはRoot→Pack→ordinal membersを辿る。同じRoot handleから同じlogical factsを返す一方、physical evidenceは異なる。共通`resolved_root_fact` ViewはSQLite prototype内のlogical portであり、public SQL APIではない。

### E35 — Retention, backup, and GC

Retention seedsは`Current ∪ Pins`から始まり、typed `dependency` edgesだけをancestor方向へ再帰する。`provenance` edgeは自動retention dependencyにしない。forgetはPinを外す論理操作で、physical deletionはexplicit GCだけが行う。

GCはdry-runでlogical Root／Object IDsを列挙し、apply transaction内でdeletion auditを先に保存してからlayout固有sweepを行う。publication eventsはopaque Root handlesを保持するがRoot livenessを強制しない。

GC前のSQLite backupはsourceでforget＋GCした後も旧Rootをresolveした。sourceにはretention event、backup event、GC deletion auditが残った。

## Candidate contract supported

```text
Immutable Objects
    -> Complete Root inventory
    -> optional typed Root dependencies
    -> conditional audited Current publication

Retention roots = Current + explicit Pins
    -> dependency closure
    -> logical candidates
    -> explicit layout-specific physical sweep
```

Backend abstractionを空のinterfaceにせず、opaque Root、complete inventory、conditional publication、logical resolution、retention markという実行可能な骨格を置ける。physical membershipとsweepはnormalized／packedで交換できる。

## Unsupported conclusions and known windows

- Rust crate／trait／production APIは設計していない。
- canonical bytes、hash、content-derived Root、Merkle／pack formatは未決定。
- SQLite以外のbackend、Spanner transactions、distributed GC、partition tolerance、performanceは未検証。
- backup copyとsourceの`succeeded` status更新は一transactionではない。backup file内のcopied eventは`pending`で、sourceだけが最終statusを持つfailure windowがある。
- retention duration、remote backup lifecycle、reader-safe reclamation、infinite historyは決めていない。
- `attempt_id` replayの冪等resultは決めていない。
- Audit handlesだけからGC済みRoot内容を復元できるとは主張しない。復元にはPinまたはbackupが必要である。
- GCはRoot／Object logical IDsをauditするが、回収Rootへ向いた`root_edge`自体はauditせず削除する。特にprovenance edgeの完全保存は未対応。
- Retractionはnormalized schemaで予約され、packed kind vocabularyにも存在するが、prototype CLIとtestsから到達不能である。
- Backup eventの`current_root`は複数scope時にlexicographic first scopeを選ぶ暫定値であり、multi-scope attribution contractではない。
- Backup success statusはpositive pathで検査するが、failed status branchはfault injection未実装のため未coverageである。

## Regression snapshot

```text
main: 178 evaluations passed
legacy: 3 cases passed
state contract: 4 checks passed
E19-E24 distributed: 6 targeted + 8 negative identities passed
E25-E30 repository kernel: 6 targeted + 11 negative identities passed
standalone self-tests: 26 scripts passed
E31-E35 targeted: 13 checks passed through model/run-kernel-prototype-tests.sh
shell syntax after review remediation: 66 files clean
semantic rowid in new executable scope: absent
forbidden executable tools in new scope: absent
Git whitespace: clean
CS-MD pre-review: 10 files, 0 MUST errors, 33 movable-link SHOULD warnings
```

## Independent review

Fresh Opus final reviewは未実施。この行を削除せず、review結果とdispositionを末尾へ追記する。

## Final review changes required — 2026-07-17T12:30:00+09:00

Fresh Opusはevidence、behavior、history、overclaim disciplineを全て有効と判定したが、F-1 runner不在、F-2 normalized completeness無test、F-3 provenance non-retention無testをblocking coverage gapsとして`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35`とした。原reviewを保持し、coverage correction後に同じprocessへnarrow re-evaluationを依頼する。

## Review remediation — 2026-07-17T13:25:00+09:00

F-1へ13-check runner、F-2へnormalized missing-member test、F-3へprovenance non-retention testを追加した。F-5はbackup `succeeded` statusをassertするよう鋭利化した。reviewerのFK-off mutantとprovenance-retains mutantはどちらも新testsをstatus 1にし、coverage bindingを確認した。F-4／F-7／F-8は上記limitationsへ記録した。

## Final countersign accepted — 2026-07-17T14:00:00+09:00

同じOpus processがcommits `97c37883`／`f7172268`をnarrow re-evaluateし、13-check runner、全回帰、FK-off mutant kill、provenance-retains mutant kill、F-5 positive status assertion、F-4／F-7／F-8 disclosuresを確認した。末尾markerは`FINAL_COUNTERSIGN_ACCEPTED_E31_E35`。Exit Auditへ進む。

## References

- [Plan](PLAN-E31-E35.md)
- [TDD Ledger](TDD-E31-E35.md)
- [Japanese design result](../docs/repository-kernel-prototype-e31-e35.ja.md)
- [English design result](../docs/repository-kernel-prototype-e31-e35.en.md)
- [Previous repository-kernel results](RESULTS-E25-E30.md)

## Correction — 2026-07-24 — Current retention policy scope

E31–E35はforget、backup recovery、reachability mark、physical sweepという
mechanism feasibilityをSQLite prototypeで支持した。これをcurrent Coreが通常運用で
reachability GCを要求するpolicyとは読まない。

後続のPair／Tuple＋Epoch workはnormal canonical operationを意図的にGC-freeへ
狭めた。canonical archiveにはdelete、prune、reachability sweepを要求しない。
verified `ArchiveReceipt`後のactive replica releaseはplacement transitionであり、
canonical history deletionではない。

現在のtransitionは次の通りである。

```text
E31–E35 mechanism feasibility
    -> Pair/Tuple + Epoch intentional policy narrowing
    -> canonical GC-free normal operation
    -> E73 exploratory witness-first reclaim work, incomplete
```

E73にはpositive prototypeが存在するが、`RESULTS-E73.md`と
`EXIT-AUDIT-E73.md`は存在せず、Acceptance completionは確立していない。auditは
具体的な不足を示すsupporting reviewであってcurrent normative authorityではない。

GC-freeはstorage growth停止や物理file削除の全面禁止を意味しない。archive capacity、
media migration、legal eraseがcanonical deletionを要求する場合は、normal Kernel
operationへ暗黙追加せず、別のexplicit destructive protocolとAcceptanceを必要とする。
