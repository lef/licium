---
Type: REVIEW
Updated: 2026-08-08T00:00+09:00
Status: confirmed
Tags: licium, review, sync, e81-e87, convergence
Description: E81–E87のcontract、反例、claim scopeを最終実行後に批判的に再確認した記録。
---

# E81–E87 Final Self Review

## Findings

1. 初版E86のConflict判定はrow countへ寄りすぎていた。explicit Definition／Root pinsを
   要求するよう強化し、expectedを変更せず解消した。
2. 初版sessionはreceiver labelだけを持ち、別physical peerへ誤適用できた。独立REDを
   追加し、receiver cut path bindingと十二番目のnegative controlで解消した。
3. E85のPublication非受理はSyncがacceptance stateを生成しない構造的境界である。新しい
   Trust評価のfalsifiable proofではなく、既存E41–E47 regressionと合わせて読む必要がある。
4. 五round convergenceは有向六peer ring、fair schedule、finite fixtureのboundである。
   arbitrary topologyやinfinite livenessへ一般化していない。
5. same Object ID／different bytesはsemantic Conflictではない。invalid variantのretention、
   DoS、quotaをRepository modelへ誤って導入していない。
6. completion auditで、従来のE84はepoch 12 prefixだけを検査し、「各Objectが五rounds
   以内」を直接証明していなかった。12 observation points×6 peersのcohort比較を
   追加して解消した。
7. 同じauditで、transfer-call単位rollback、partial Viewのlabel-only検査、restart時の
   count-only比較を検出した。per-Object valid prefix、empty stdout、full export bytesの直接
   evidenceへ置き換えた。
8. inventory checksumをdelta identityに使う欠陥を、same metadata／different Object bytesの
   synthetic cutsでREDにした。deltaをactual bytes比較へ訂正し、checksumをtransport
   payload validationだけに限定した。

## Verdict

各blocking findingはTDD correctionsで解消され、残るscope limitsはResults／Exit Auditへ
明記された。32 fixed relations、14 controls、三shell、normal／reverse、prior regressionsの
fresh aggregateが全てGREENの場合に限り、finite Sync contract evidenceとしてacceptedとする。

## References

- [Acceptance](../ACCEPTANCE-E81-E87.md)
- [Results](../RESULTS-E81-E87.md)
- [Exit Audit](../EXIT-AUDIT-E81-E87.md)
