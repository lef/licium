---
Type: REVIEW
Updated: 2026-08-13T00:00:00+09:00
Status: active
Tags: licium, review, collision, result-transport, e178, e185
Description: E178–E185 requirementsとexpected-first contractのself-adversarial review。
---

# E178–E185 Requirements Review

## Verdict: ACCEPTED for implementation

二方式は同じfixture、同じ六基準、同じbackend parity条件で比較される。Multivalue方式を事前採用せず、両方式が全基準を満たさない場合はopen questionへ戻すdecision ruleを持つ。

reviewで次を必須化した。

- Representation identity collisionとsemantic constraint conflictを別decision pathにする。
- Functional rejectionのatomicityだけでなく、remote Root replay不能とarrival-order差を観測する。
- candidate inventoryとeligible Object Viewを分け、untrusted candidateをPublishedViewへ混入させない。
- Resultの意味同値をAuthority Domainではなくcomplete evaluation tupleへbindする。
- collision Observationの永続化をOutcome成功条件にせず、自己記録失敗の無限再帰を要求しない。
- aggregate countだけでなく720 per-permutation classificationsを比較する。
- model adoption decisionをexecutorから独立させる。

Version enactmentとpublic promotionはreview scope外であり、明示的に未認可である。
