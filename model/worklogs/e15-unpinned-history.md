---
Type: WORKLOG
Updated: 2026-07-16T04:38:00+09:00
Status: active
Tags: licium, model, experiment, e15, history, checkpoint
Description: E15の事前予測、実行結果、判断をappend-onlyで記録する。
---

# E15 Unpinned Intermediate History Worklog

## Recording Rule

Predictionはevaluator初回実行前に固定した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- pinned statesだけではunpinned r3を復元できない。
- checkpoint labelsとそのstatesだけでもtransition orderがなければr3を復元できない。
- t1からt5の順序付き履歴を保持すれば、t3までのfoldからr3を`{x:a,x:b,x:d}`として復元できる。
- `x:d`はどのpinned stateにも存在せず、root-only/labels-only sourceにも存在しない。
- retained-inputsとretention-boundaryは比較条件を固定する非証拠annotationであり、最小保持量を証明しない。

## Execution Log

Not executed at the time of this entry.

## References

- [Plan](../PLAN-E10-E15.md)
- [Acceptance](../ACCEPTANCE-E10-E15.md)
- [Independent expected-output review](../reviews/e10-e15-expected-output-review.md)

## Execution — 2026-07-16T04:40:00+09:00

Actual: E15の5 evaluationsは事前固定TSVへ一致した。root-onlyは`unpinned-state-and-history-not-retained`、labels-onlyは`transition-order-not-retained`としてr3 unavailable。順序付きt1..t3のfoldだけが`x:a`、`x:b`、`x:d`を再生した。

Negative control `e15-negative-current-for-unpinned`はr3へcurrent r5をavailableとして返し、inner status 1、固定marker、outer status 0だった。

Observation: `x:d`はpinned rootsにもroot/labels-only sourceにもなく、ordered historyだけにあるため、このfixtureのunpinned intermediate再構成にはretained transition informationが必要だった。

Judgment: permanent append-only、wall-clock as-of、安価な全履歴再生、最小retentionは採用も証明もしない。checkpointへ戻る要求とGC policyは分離して設計する必要がある。
