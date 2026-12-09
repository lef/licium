---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, acceptance, authentication-evidence, resolution, independence
Description: E111–E117のEvidence graph、配置、Sync、replay、independence、write boundary受入条件。
---

# E111–E117 Acceptance

| ID | Required evidence |
| --- | --- |
| E111 | retryは冪等、same payload／different occurrenceは二件、same ref／different bytesはcollision |
| E112 | complete closureだけを受理し、missing ref／member／pinはpartial Resultを返さない |
| E113 | inline、transient ref、Repositoryのnormalized Resultが一致 |
| E114 | consumerはreceiverだけを読み、transfer前／partialはunavailable、complete後に評価可能 |
| E115 | chain／diamondを閉包し、missing／cycle／limitを型付き拒否、ambient advancement後もreplay不変 |
| E116 | independenceはoccurrence／binding／Authority Definition相対で、root数だけでは決めない |
| E117 | inline／transientとordinary consumer readはwrite-free、explicit Source／Result writesは別axes |

Evaluation RequestはEvidence Source、Definition、Profile、Context、Trust revision、evaluation-time
binding、assurance requirementの七rolesをpinする。Evidence outputへToken、credential secret、cookie、
nonce、private sentinelを含めない。

expected relationsとnegative identitiesをrunnerより先に置く。fresh二実行をbyte比較し、yash、dash、
busybox sh、shellcheck、targeted predecessor regressions、exit時のfull aggregateを通す。

## References

- [Plan](PLAN-E111-E117.md)
- [Prior results](RESULTS-E102-E110.md)
