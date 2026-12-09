---
Type: REVIEW
Updated: 2026-08-09T00:00:00+09:00
Status: confirmed
Tags: licium, review, evaluation-algebra, validator, receipt, adversarial, e132, e139
Description: E132–E139 final implementationの独立cold review、findings、correction status。
---

# E132–E139 Final Implementation Review

## Review scope

Fresh-context reviewerがPLAN、Acceptance、TDD、日英RESULTS、Exit Audit、fixtures、expected artifacts、oracles、
SQLite／POSIX executors、generators、runners、jj ancestryをread-onlyで検査した。arithmetic、oracle independence、
Acceptance closure、EV1–EV20のdedicated detection、freshness、process isolation、portable claim、overclaimを対象に
した。

## Initial verdict: REVISE

HIGH findingはなかった。reviewerはcurrent behavior、corpus arithmetic、575-case metamorphic checker、executor
agreement、EV1–EV20、fresh-root controls、三shell suite、Contextus binding、成功時process zeroを確認した。

### MEDIUM 1 — Frozen detailed artifacts not enforced

`e134-closure-base.tsv`と`e135-negation.tsv`はexecutorより前に凍結されていたが、normal runnerはcurrent oracleと
current executorsだけを比較し、frozen detailed rowsをgateしていなかった。coordinated oracle／executor driftが
summaryを保てば通過できる証拠gapだった。resource oracleも未使用だった。

Correction: 575-case oracleから64 base graph rowsを抽出して`e134-closure-base.tsv`と比較し、95 negation rowsを
`e135-negation.tsv`と直接比較した。resource oracleも12 base statusを生成して`e136-resource-status.tsv`と比較
する。current outputsは全frozen artifactsと一致した。

### MEDIUM 2 — Prepared／Result suppression overclaim

resource gateが実際に検査したのはoverflow caseにpartial `relation` rowがないことだった。closure executorsの
output vocabularyにPrepared／Resultはなく、それらのfailure suppressionは反証可能な形で刺激されていなかった。

Correction: KISSを保ち架空のartifact fieldsは追加せず、Acceptanceと日英RESULTSを「partial relationなし」へ
限定した。Prepared／Result suppressionは未検査と明記した。

### LOW 1 — Failure path skipped process audit

aggregateはsuite failure statusをprocess countより先に返していた。

Correction: `wait`後はsuite statusに関係なくSID process countを先に検査し、zero markerを出してからsuite statusを
伝播する。`CONTEXTUS_DEV_SH=/nonexistent`でsuiteを意図的にfailさせ、nonzero statusと
`E132_E139_PROCESS_AUDIT_VALID`の両方を確認した。

### LOW 2 — Awk portability boundary

resource oracleの`length(array)`と複数箇所のwhole-array `delete`はawk implementationに依存し得た。三shell
ShellSpecは三awk implementationsを意味しない。

Correction: `split()`のreturn countを使用し、arraysはelementsを個別deleteする形へ変更した。通常host awkに加え、
`gawk`を`awk`として`POSIXLY_CORRECT=1`でbounded verifyを実行しGREENだった。これは全awk implementationsの
証明ではない。

## Re-review

Correction後のindependent re-reviewは`ACCEPTED`を返し、remaining findingはなかった。reviewerはparent
`c97c3edc`までについて次を独立確認した。

- frozen base closure 400 rows、negation 95 rows、resource oracle 12 rowsのdirect enforcement;
- E136 claimがpartial relation absenceへ限定され、Prepared／Resultが未検査と明記されていること;
- intentional failed suiteがstatus 128を返しながらprocess audit remaining 0を先に出すこと;
- nonportable array operations除去と`POSIXLY_CORRECT=1` bounded verify GREEN;
- EV1–EV20 dedicated markersの継続GREEN;
- final nine-document CS-MD setの`0 MUST／18 SHOULD`再現;
- arithmetic、oracle independence、freshness、mutation、audit、claim boundaryに新しいregressionがないこと。

## References

- [Plan](../PLAN-E132-E139.md)
- [Acceptance](../ACCEPTANCE-E132-E139.md)
- [TDD Ledger](../TDD-E132-E139.md)
- [Results](../RESULTS-E132-E139.md)
- [Exit Audit](../EXIT-AUDIT-E132-E139.md)
