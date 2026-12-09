---
Type: REVIEW-REQUEST
Updated: 2026-07-17T07:36:00+09:00
Status: draft
Tags: licium, model, pair, tuple, epoch, gc-free, experiment-plan, rereview
---

# Pair／Tuple and Epoch Plan Re-review Request

## Targets

- `model/PLAN-PAIR-TUPLE-EPOCH.md`
- `model/reviews/pair-tuple-epoch-plan-review.md`

## Task

初回reviewの各findingと、plan末尾の`Independent Review Disposition`を照合し、修正後planをread-onlyで再評価する。

最低限、次を判定すること。

1. high finding四件がすべて解消したか。
2. medium／low findingのadopt、partial adopt、limitationの理由が妥当か。
3. model-neutral fixture columns自体がTupleのfield vocabularyへ偏っていないか。
4. C1／C2が真に対称で、Pair／TupleのどちらもKernelになれるか。
5. `Object-level GC-free`、authoritative archive、`EpochReplicaRelease`の境界が、canonical deletionを別名で許していないか。
6. detach前expected TSVによってcheckpoint比較の循環とhidden old accessを防げるか。
7. PT2のTuple-native案、PT3のfalse-negative control、ER2 conflict定義、write amplification式が実行可能か。
8. PT／ER execution artifactsだけを分割しcombined planを残す判断がreviewabilityを十分回復するか。
9. 修正によって新しい矛盾、循環、反証不能なgateが生じていないか。

## Output

総合判定を次から一つ選ぶ。

- `妥当`
- `条件付きで妥当`
- `要修正`
- `棄却して再設計`

未解消または新規findingだけを、severity、根拠、最小修正つきで列挙する。解消済みfindingは一覧でclosureを確認する。

回答全文を新規ファイル`model/reviews/pair-tuple-epoch-plan-rereview.md`へCS-MDで保存し、他の既存ファイルを変更しないこと。完了時は`REREVIEW_SAVED`と表示すること。
