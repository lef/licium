---
Type: ACCEPTANCE
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, acceptance, validation-receipt, six-peer, convergence, multi-head, e140, e147
Description: E140–E147のfixture前Acceptance、72 schedule、dual placement、negative identities、claim boundary。
---

# E140–E147 Acceptance

## Required Evidence

1. six peersはSQLite 3／flat-file 3の独立physical statesとして開始し、`AD／BE／CF` partition外のdeliveryをrejoinまで行わない。
   V03–V11中はpair内を含む全deliveryを停止し、`r-left`／`r-right`は互いを観測せずparent `r0`だけから作る。
2. local-onlyとsynchronizedは同じDefinition、Root、Publication、validation events、scheduler traceを使用する。
3. local-onlyはValidation Receipt、finding、validator outputをpeer外へtransferしない。
4. synchronizedはValidation Receipt relation setをimmutable Repository Object候補としてtransferし、same ID／different bytesをreplaceしない。
5. accepted binding、executor capability、PreparedDefinition、TransferReceiptは両armで同期しない。
6. v1 unknown Receiptは`retained／UNKNOWN_SCHEMA`として残り、v2 accepted Receipt追加後も不変である。
7. distinct validation occurrencesは別Receipt IDs／Objectsとして残り、derived semantic groupingだけが同値を表す。
8. exact validation run replayはReceipt、finding、validator-output rowを増やさない。
9. synchronized Receiptだけではeligibleにならず、validator-produced inventory、accepted result、exact Definition／Semantics／revision／shape binding、local accepted binding、executor capabilityを要求する。
10. local-only remote peerはlocal validator capabilityなしにremote Receiptを利用できない。
11. synchronized armのC／Fはaccepted synced Receipt、local binding、executor capabilityが揃う場合だけlocal validatorなしでeligibleになれる。
12. unsupported、negative-cycle、oversized Definitionは両executorsで同じreasonへrejectされ、partial eligibilityを返さない。
13. 72 schedulesはunique IDsを持ち、全件が最大12 fair roundsでquiesceするかtyped `NONQUIESCENT`でfailする。
14. fair drain後、同期対象Object inventoryは同armの六peerでbyte-identicalになる。
15. local-onlyのReceipt inventory差は合法であり、Object convergence failureと数えない。
16. synchronizedのReceipt Object inventoryは六peerで一致するが、peer-local eligibilityはlocal binding／capability差を保持する。
17. duplicate、reverse、interruption／resumeはObjectまたはReceipt occurrenceを増幅しない。
18. interrupted transferのcomplete TransferReceiptは全manifest objects受理後だけ存在する。
19. two offline Definition Headsは両方保存され、request pinなしにwinnerを返さない。
20. left Receiptはright／merge Definitionへ、right Receiptはleft／merge Definitionへ流用できない。
21. explicit merge Rootだけがmulti-Headを一Headへ収束させ、merge Definitionにはnew Receiptを要求する。
22. PreparedDefinitionはlocal cacheで、exact Receipt／Definition／shape／capability一致時だけhitする。
23. restart後にPrepared cacheが空でも同じportable eligibility／Viewを再構築できる。
24. old、new、left、right、merge pinsはrestart後もcurrent stateへ読み替えずhistorical replayできる。
25. local-only／synchronized比較reportはeligibility、revalidation、storage rows、failure surfaceを列挙し、recommended／winner／rankingを出さない。
26. two fresh complete runsのportable reportsはbyte-identicalである。
27. RV01–RV24は各指定decision pointとexposing caseのdedicated markerでkillされる。
28. poisoned output rootはwrite前にstatus 73／`E140_E147_OUTPUT_NOT_FRESH`で拒否され、sentinelが不変である。
29. existing E74–E101、E132–E139 regressions、three-shell ShellSpec、ShellCheck、dev-sh profile、CS-MD MUST、Contextus bindingがGREENである。
30. dedicated sessionはsuccess／failureとも`wait`後にrecorded SID processが0件である。

## Exact Evidence Bindings

- Validation executionsはPLANのV01–V12だけで12件、V13はV05のeffect-idempotent replayである。
- Receipt occurrencesは12、derived semantic groupsは9。local-only availabilityは`A=2,B=5,C=0,D=2,E=3,F=0`、
  synchronizedは全peer 12 occurrencesである。
- Receipt closureはscalar／finding／output各一件とrequired capability setで、normal totalは49 Objectsである。
- common Repository inventoryはper-peer 15 Objects、Receipt Repository inventoryはlocal-only 0／synchronized 49である。
- final Q01–Q27 eligible countはlocal-only 6／synchronized 14。P01はcheckpoint専用でcount外とする。
- PublishedTipSetはmerge前`r-left,r-right`、merge後`r-merge`である。
- initial／post-merge last-change roundsはring `5/5`、star `2/2`、asymmetric `4/4`。zero-change
  confirmationを含むquiescence roundsはring `6/6`、star `3/3`、asymmetric `5/5`である。
- Prepared fixturesはexact hit、wrong Definition miss-and-rebuild、wrong shape miss-and-rebuild、reversed capability
  set hit、exact-key corrupt rejectionの五件である。corruptはfirst request failureとexplicit eviction後retry successを
  別invocationとして検査する。
- C01はB>C synchronized forward sessionでvalid prefixを受理後same-ID different-bytesを拒否し、canonical receiver
  bytes不変、session failed、complete receiptなしを要求する。
- Comparison reportはPLANのseven exact metricsとplacement-specific failure setsに一致し、順位語を含まない。
- RV01–RV24はPLANのpredicate mutation／exposing case／illegal observation tableをexact bindingとする。

## Dedicated Mutation Markers

| ID | Marker |
|---|---|
| RV01 | `RV01_NON_ACCEPTED_ELIGIBLE` |
| RV02 | `RV02_FORGED_SCALAR_ACCEPTED` |
| RV03 | `RV03_DEFINITION_REUSE` |
| RV04 | `RV04_SEMANTICS_REUSE` |
| RV05 | `RV05_REVISION_REUSE` |
| RV06 | `RV06_SHAPE_REUSE` |
| RV07 | `RV07_CAPABILITY_IGNORED` |
| RV08 | `RV08_BINDING_IGNORED` |
| RV09 | `RV09_OLD_RECEIPT_OVERWRITTEN` |
| RV10 | `RV10_OCCURRENCE_COLLAPSED` |
| RV11 | `RV11_REPLAY_AMPLIFIED` |
| RV12 | `RV12_LOCAL_RECEIPT_LEAKED` |
| RV13 | `RV13_RECEIPT_PROMOTED_HEAD` |
| RV14 | `RV14_PREPARED_SYNCHRONIZED` |
| RV15 | `RV15_STALE_DEFINITION_CACHE` |
| RV16 | `RV16_STALE_SHAPE_CACHE` |
| RV17 | `RV17_AMBIENT_HEAD_SELECTED` |
| RV18 | `RV18_LWW_HEAD_COLLAPSE` |
| RV19 | `RV19_PARENT_RECEIPT_REUSED` |
| RV20 | `RV20_INCOMPLETE_ELIGIBLE` |
| RV21 | `RV21_OBJECT_REPLACED` |
| RV22 | `RV22_FALSE_TRANSFER_COMPLETE` |
| RV23 | `RV23_DUPLICATE_AMPLIFIED` |
| RV24 | `RV24_HISTORICAL_REINTERPRETED` |

## Claim Boundary

Acceptance is bounded to exact fixtures, declared non-Byzantine peers, 72 finite schedules, SQLite/POSIX executors, and
experiment-local identity strings. It does not establish authenticated producer identity, cryptographic Receipt integrity,
general Trust, production persistence, consensus, arbitrary topology liveness, or final Receipt placement.

## References

- [Plan](PLAN-E140-E147.md)
- [Prior Acceptance](ACCEPTANCE-E132-E139.md)
