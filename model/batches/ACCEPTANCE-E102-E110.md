---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, acceptance, oidc, topology, evidence
Description: E102–E110のactual protocol、pinned evaluation、Evidence graphを判定する受入条件。
---

# E102–E110 Acceptance

| ID | Required evidence |
| --- | --- |
| E102 | broker subject／assuranceはactual pinned evaluator outputと一致し、Node hard-codeで発行しない |
| E103 | node／edge dataだけを変えて同じprovider factoryが全topologyを生成 |
| E104 | A→B→C→D→E→RPが五actual Code+S256 PKCE legsを完了 |
| E105 | EからA rootまでparent chainを辿れ、hopごとにissuer／subjectが変わる |
| E106 | Starの四upstreamを明示選択し、ambient／first-success routingを使わない |
| E107 | 3+3 ORと独立root ANDが成功し、shared root二経路はANDを満たさない |
| E108 | 2-hop／4-hop pathのassuranceは明示mappingだけで決まり、長さで昇格しない |
| E109 | self／2／3+ cycles、repeated issuer、hop-limitがfinite typed failure |
| E110 | 四topologyのpins、ancestry、assurance、failures、非漏洩を比較可能 |

各broker evaluatorはOIDC token、state、nonce、cookie、redirectを入力に含めない。各brokerは
upstream Tokenをdownstream Tokenへcopyしない。semantic reportsはfresh runsでbyte-identical、
random protocol artifactsはoracle外とする。

expected reportsとnegative identitiesをsourceより先に置く。fast gateは新規suiteと
E95–E101 targeted regression、exit gateは既存full aggregateを一度だけ実行する。

## References

- [Plan](PLAN-E102-E110.md)
- [Prior results](RESULTS-E88-E101.md)
