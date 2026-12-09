---
Type: WORKLOG
Updated: 2026-07-17T03:45:00+09:00
Status: active
Tags: licium, model, e35, retention, forget, backup, gc
Description: E35 pin／backup／forget／GC分離と情報保全のpredictionと実測をappend-onlyで保存する。
---

# E35 Retention, Backup, and GC Worklog

## Prediction

forgetはPinを外すだけで物理削除しない。GCだけがCurrentとPinsからunreachableなRoot／Objectsを回収する。GC前backupはsource GC後も旧Rootをresolveし、sourceはforget／backup／GC deletion auditを保持する。

## Status

Tests not authored. Retention implementation absent.

## Forget RED — 2026-07-17T06:25:00+09:00

pin operationがunknownでstatus 1、固有marker `not ok e35-forget: pin operation unavailable`。forgetの論理作用とevent preservationは未実装。RED commit IDは後続entryで記録する。

## Forget GREEN — 2026-07-17T06:35:00+09:00

RED commit=`8959e8bd`。pin／forget events 2、active pins 0、old Root/fact 1／1でresolve可能。forgetとphysical deletionが分離された。GREEN commit IDは後続entryで記録する。

## GC RED — 2026-07-17T06:50:00+09:00

Forget GREEN commit=`63c955dc`。`gc-dry-run` unknownでstatus 1。Current／Pin protection、candidate列挙、audit-before-deleteは未実装。RED commit IDは後続entryで記録する。

## GC GREEN — 2026-07-17T07:05:00+09:00

RED commit=`eb2f553c`。Current＋Pin以外のRoot/Object二件だけをdry-run／applyし、audit二件をdelete前に保存。protected roots survive。normalized限定で、dependency traversalとbackupは未実装。GREEN commit IDは後続entryで記録する。

## Backup RED — 2026-07-17T07:15:00+09:00

GC GREEN commit=`cc4f23cb`。backup operation unknownでstatus 1。source GC後の独立履歴保全とbackup success auditは未実装。RED commit IDは後続entryで記録する。

## Backup GREEN — 2026-07-17T07:30:00+09:00

RED commit=`369ce203`。source GC後はold Root absent、backupではlocale:enをresolve。sourceにbackup 1、retention 2、GC deletion 2 audits。backup copyとsource status update間のfailure windowは未解決。GREEN commit IDは後続entryで記録する。

## Packed GC RED — 2026-07-17T07:40:00+09:00

Backup GREEN commit=`c5834fbc`。packed collectorは明示的unsupportedでstatus 1。E34 physical replacementとE35 retention skeletonを接続するREDとして保存する。

## Packed GC GREEN — 2026-07-17T07:55:00+09:00

RED commit=`a9f551ad`。packedでもlogical candidatesとauditはroot/object各一件、unreachable packを削除しprotected二packsを保持。E31–E35九tests green。GREEN commit IDは後続entryで記録する。

## Dependency closure RED — 2026-07-17T08:10:00+09:00

Packed GC GREEN commit=`f7970869`。Root dependency operation不在でstatus 1。直接Current／Pin markではancestor dependencyを表せないため、骨格completionを保留する。

## Dependency closure GREEN — 2026-07-17T08:25:00+09:00

RED commit=`edd58885`。Current r-headからdependency r-baseをrecursive markし、garbageだけを回収。edgeもsurvive。provenanceはretention dependencyにしない。E31–E35十tests green。GREEN commit IDは後続entryで記録する。

## Mark REFACTOR — 2026-07-17T08:40:00+09:00

Dependency GREEN commit=`985474d5`。両schemaに同一logical `retained_root` Viewを設け、Current／Pin／transitive dependencyのmark定義をkernelのlayout branchesから除いた。physical object reachabilityとsweep順だけをlayout固有に維持する。E31–E35十testsは全てgreen。REFACTOR commit IDは後続entryで記録する。

## Mark REFACTOR committed — 2026-07-17T08:47:00+09:00

REFACTOR commit=`cc6b8681`。次はcompletion auditでpacked Root completenessとpublication audit／retention分離を最小反例にする。

## Publication audit/retention separation test authored — 2026-07-17T09:25:00+09:00

二つのpublication eventsが参照する非Current RootsをGCし、eventsだけがlogical Root handlesを保持するcross-boundary testを追加した。audit foreign keyがGCを拒否すれば、監査が未宣言のretention rootになっているためREDとする。

実行status=1、固有marker=`not ok e35-publication-audit-gc: audit foreign key became retention root`。予測どおりRoot deleteがpublication eventのFKに拒否され、GC transactionはrollbackした。RED commit IDは後続entryへ記録する。

## Publication audit/retention separation GREEN — 2026-07-17T09:35:00+09:00

RED commit=`23f5cd93`。publication eventのRoot handle columnsとevent rowsを維持したまま、physical Root livenessを強制するFKだけを両layoutから外した。結果はTDD ledgerへ記録する。

実測はpublication events 2件を保持し、non-Current r0/rbとlosing object-bだけを削除、GC deletion audit 3件。E31–E35は12/12 green。GREEN commit=`e9435919`。

## Final review characterization — 2026-07-17T13:25:00+09:00

Opus F-3を採用し、Current r-headからprovenance-only r-provenanceを接続した。dependency r-baseは保持、provenance r-provenanceはGC候補／削除となる。provenance-retains mutantはexpected candidates差分でstatus 1。F-5もbackup eventの`status='succeeded'`をassertするよう鋭利化した。coverage correction commit=`97c37883`。

## References

- [Plan](../PLAN-E31-E35.md)
- [TDD Ledger](../TDD-E31-E35.md)
