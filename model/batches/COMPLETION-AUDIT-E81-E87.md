---
Type: WORKLOG
Updated: 2026-08-08T00:00+09:00
Status: confirmed
Tags: licium, model, sync, e81-e87, completion-audit, evidence
Description: E81–E87 Acceptanceの全required semanticsをsource、runtime artifact、negative controlへ対応づける完了監査。
---

# E81–E87 Completion Audit

## Audit Rule

normalized reportの一致だけで完了としない。Acceptanceの各required semanticについて、
sourceと、fresh runが生成する直接artifactまたはnegative controlの両方を指定する。
aggregate receiptはこの対応が揃ったrevisionからのみ有効とする。

## Requirement Coverage

| # | Required semantic | Implementation | Fresh-run evidence | Status |
| ---: | --- | --- | --- | --- |
| 1 | explicit cuts間のset difference | `bin/sync.sh` `cut_inventory`／`plan_sync` | E81 report／`SYNC_POST_CUT_LEAK` | GREEN |
| 2 | post-cut writeは次cutへ | `bin/e81.sh` | `post-cut ... excluded`／`next-cut ... included` | GREEN |
| 3 | checksumはtransport evidenceのみ | actual Object bytesでdelta判定 | synthetic equal-checksum cuts／`SYNC_CHECKSUM_IDENTITY_ALIAS` | GREEN |
| 4 | per-Object incremental prefix survives | ordered prevalidation／valid-prefix ingest | E82 accepted prefix／`SYNC_VALID_PREFIX_ROLLED_BACK` | GREEN |
| 5 | replayと別経路先着は無増幅 | E82のearly exact ingest後resume | `final.ids`／`SYNC_DUPLICATE_AMPLIFICATION` | GREEN |
| 6 | bidirectional union is order-independent | E83の二方向sessions | 4 frozen rows／`SYNC_DELIVERY_ORDER_DRIFT` | GREEN |
| 7 | 各Objectは五rounds以内に全peerへ | E84 `assert_prefix` | `latency.tsv`の12 checkpoints／`SYNC_PREFIX_STARVATION` | GREEN |
| 8 | epoch 12でepoch 8 prefixが一致 | E84 active loop | six `active-prefix ... 96` rows | GREEN |
| 9 | 五drain後146 Objectsで一致 | E84 drain loop／full export `cmp` | six `drained ... 146` rows | GREEN |
| 10 | incomplete Rootはpartial Viewを返さない | `bin/evaluate.sh root-view` | empty `partial.view`／`SYNC_PARTIAL_ROOT_VISIBLE` | GREEN |
| 11 | stored Publicationを自動acceptしない | explicit accepted inputの`publication-status` | empty `accepted-heads.tsv`／`SYNC_PUBLICATION_AUTO_ACCEPTED` | GREEN |
| 12 | distinct-ID Valuesは保持しConflict導出 | E86 Definition／Root pins | `logical-conflict ... 2` | GREEN |
| 13 | same-ID variantを拒否しlocal／prefix保持 | ordered collision boundary | E86 final export／二negative controls | GREEN |
| 14 | receiptはmanifest presenceのみ | session-local receipt／claims field | `SYNC_RECEIPT_OVERCLAIM`／no `receipt` Object kind | GREEN |
| 15 | restart後receiptとinventoryが一致 | E87 fresh status process／full export `cmp` | `before-restart.tsv` = `after-restart.tsv`／`SYNC_RESTART_DRIFT` | GREEN |

## Cross-Cutting Gates

| Gate | Evidence | Status |
| --- | --- | --- |
| 32 frozen relations | `verify.sh` exact `cmp` | GREEN |
| 14 forbidden outcomes | `self-test.sh` | GREEN |
| schedule determinism | normal／reverse fresh reports | GREEN |
| shell portability | ShellSpec under yash／dash／busybox sh | GREEN |
| prior Object-store regression | E74–E80 aggregate | GREEN |
| Publication／View boundary regression | E41–E47 targeted runner | GREEN |

## Evidence Boundary

GREENはfinite filesystem fixtures、admitted inputs、fair directed-ring scheduleに限定する。DoS、malicious
peers、Trust negotiation、wire protocol、consensus、unfair scheduler、infinite liveness、production durabilityや
performanceの証拠ではない。

## References

- [Plan](PLAN-E81-E87.md)
- [Acceptance](ACCEPTANCE-E81-E87.md)
- [TDD Ledger](TDD-E81-E87.md)
- [Results](RESULTS-E81-E87.md)
- [Exit Audit](EXIT-AUDIT-E81-E87.md)
