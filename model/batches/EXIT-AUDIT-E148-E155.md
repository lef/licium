---
Type: AUDIT
Updated: 2026-08-11T00:00:00+09:00
Status: confirmed
Tags: licium, audit, core-v1, integration, oidc, living-tests, e148, e155
Description: E148–E155 Core Contract v1統合のancestry、Acceptance closure、guarded evidence、claim boundaryを監査する。
---

# E148–E155 Exit Audit

## Ancestry

| Stage | Commit | Evidence |
|---|---|---|
| PLAN | `89633f94` | Core v1 lifecycle scope |
| Frozen fixtures | `ecfcdda6`／`1534096d`／`b6daf449`／`44920d3a` | expected-first requirements corrections |
| Requirements accepted | `44920d3a` | independent review `ACCEPTED` |
| Reachable mismatch fixture | `ec9918e4` | wrong-validator binding and additive TDD history |
| Core implementation | `ad38d512` | kernel, mixed backends, OIDC, mutations, living-test gates |
| Provisional Results | `1157c9f2` | Japanese and English evidence boundary |
| Fixture authority correction | `3420bb09` | Roots, Receipts, Publications, Results, causal path read frozen fixtures |
| Initial final implementation review | `55728643` | `REVISE`: H1–H3、M1–M2 preserved in the review artifact |
| Review corrections | `18055941` | actual OIDC controls、actual-derived reports、all-parent Effect validation、living-test routing |
| Retained OIDC runtime pin | `a39516dd` | pinned Node inherited by the retained protocol-proof child |
| H2 targeted controls | `89779a47` | occurrence collapse、wrong merge choice、wrong causal link at actual decision sites |

public repositoryへのpromotionは本goalの対象外であり、実行していない。

## Acceptance closure

Acceptance 1–25は、二Receipt placements、SQLite／flat-fileの三physical stores、typed validation、complete
Receipt binding、write-free Evaluation、optional Result、atomic Effect、separate Publication、two Heads／explicit merge、
collision／prefix-resume／restart replay、actual OIDCと五negative controlsによって実行された。portable
relationsは独立した`expected/`にbyte-equalである。

Acceptance 26–27はIV01–IV16をactual decision sitesで実行し、persistent inventory、canonical bytes、Result、
HeadSet、historical View、Core export、OIDC projectionの指定illegal observationでkillした。detectorはflagや
generic final mismatchをkill evidenceに使っていない。

Acceptance 28–30の14-entry universeは全referenceが解決し、current dispositionは全件`retained`である。
relevant suitesはextended gateでfresh rerunした。`refactored／superseded／retired`に移行したtestはないため、
parityまたはretirement完了は主張しない。

この段階で記録したAcceptance 31–38のclosureは初回final review前のevidenceである。後続review corrections後の
current closureは下記`Post-review current status`をauthorityとし、independent re-reviewの結果もadditiveに追記する。

## Runtime evidence

- guarded quick: `CORE_V1_QUICK_VALID`、SID `885238`、remaining 0;
- guarded OIDC integration: `CORE_V1_OIDC_INTEGRATION_VALID`、SID `890955`、remaining 0;
- guarded static: `CORE_V1_STATIC_VALID`、SID `917327`、remaining 0;
- static portability: yash／dash／BusyBox sh各4 examples／0 failures、ShellCheck GREEN;
- pinned profile: dev-sh tools／project／tests、exact revision、local artifact manifest GREEN;
- guarded extended: E67、E74–E101、E118–E124、E132–E147 GREEN、SID `751111`、remaining 0;
- CS-MD: 9 selected files、0 MUST／26 SHOULD;
- Contextus: `binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/`;
- resource guard: cited sessions had swap delta 0 and no memory／I/O PSI、owned-task、TMPDIR、timeout breach.

`verify-all.sh`はconvenience aggregateとして存在するが、完了時に個別に通したtierを重複実行しないため
completion evidenceには使っていない。長いsuiteをnested aggregateで再反復しないという過去の負荷訂正を維持する。

## Corrections retained

- requirements review三回の`REVISE`と最終`ACCEPTED`をTDDから削除していない;
- Definition mismatchの到達順、Effect Root count、IV09診断混入、direct projectorの弱い経路を訂正した;
- fixtureと同値のhard-coded literalsをfixture authorityへ置き換えた;
- running shell fileを編集したため一回の開発runがparse failureになったことを保存し、completion evidenceから除外した;
- semantic expected rowsを単にexecutor outputへ追随させて改変していない。H1で必要になったsubject postconditionと
  same-token positive preconditionのrequirements correctionはTDDへ明記した上で変更した。

## Post-review correction evidence

- H1／M2: subject substitutionはactual adapter decisionへ到達し、accepted mapping、UserInfo、Core relationを残さない。
  nonce／audienceは同一tokenのcorrect expectation成功後に対象expectationだけを変え、exact failure identityを検査する。
  IV15はactual valid login後のadapter-to-Core relationを変える。
- H2／M1: merge choice、source／provenance、conflict、causal path、Effect deltasはactual stateから導出する。
  merge Effectは全parent Rootsを検証し、missing second parentはtyped failure／Repository delta 0である。
- H2 decision reachability: IV registryを変更せず三targeted controlsを追加した。actual occurrence count 1、actual
  merge choice `assoc-language-en`／language `en`、actual Observation link `result-right`をそれぞれ専用markerで観測した。
- H3: 14 retained rowsをinventory-driven tiers `1/1/10/2`へ配分し、entrypoint pathnameやtest件数そのものではなく、
  各rowのclaim、witness、decision、postconditionを実行authorityとして維持する。

初回final reviewの`REVISE`は削除しない。これらの訂正と全tier runtimeをexact commitへ固定した後、同じreview artifactへ
independent correction re-reviewを追記し、`ACCEPTED`の場合だけExit statusを`confirmed`へ変更する。

## Post-review current status

旧`Runtime evidence`と旧closure記述はpre-review履歴であり、この節が現行status authorityである。

- quick: exact `89779a473b74`、SID `1907316`、remaining 0、derived controls 3、retained rows 1;
- static: exact `89779a473b74`、SID `1906522`、remaining 0、pinned profile／ShellCheck／三shell各4/0;
- integration: exact `a6b9872118cc`、SID `2148128`、remaining 0、actual OIDC四relations、retained 63 suites／rows 1;
- extended: exact `1805594154e1`、SID `1256473`、remaining 0、retained rows 10 each invocation 1;
- extended-heavy: backend-conformanceは4時間run内でretained PASS後、receipt実行中にtimeoutした。receiptだけをfresh
  guardでresumeし、behavior gate／三shellをSID `2496820`、remaining 0でGREENとした。両entrypointsにsuccessful
  evidenceがあるが、単一aggregate final markerはない;
- Acceptance 32–33はcurrent evidenceでGREEN。Acceptance 31のsplit-resume evidenceの十分性とAcceptance 34–36は
  final re-reviewまでopen。post-review docsは10 files、CS-MD 0 MUST／26 SHOULD、Contextus `cs-md-only`でGREEN;
- public／remote promotionは実行していない。

## Residual risk and non-conclusions

- finite three-peer fixturesであり、general consensus、unbounded liveness、Byzantine safety、DoS耐性を証明しない;
- loopback actual OIDCはproduction network／TLS／Trust Framework correctnessを証明しない;
- stable algebra、List、surface syntax、stable API／wire formatを決定しない;
- Rust type model、Spannerその他production backend、durability／performance／GC／retentionを検証しない;
- test GREENはproduction readinessではない。

## Exit status

independent correction re-reviewはexact commit `ca9571ac43fe`のH1–H3／M1–M2をresolved、Acceptance 1–38を
`ACCEPTED`と判定した。heavy split-resume evidenceも、各manifest entrypointがfresh successful evidenceを持ち、
aggregate successを捏造していないため受理された。runtime、portability、documentation、review gatesは閉じ、
Exit Audit statusを`confirmed`とする。

## References

- [Plan](PLAN-E148-E155.md)
- [Acceptance](ACCEPTANCE-E148-E155.md)
- [TDD Ledger](TDD-E148-E155.md)
- [Japanese Results](RESULTS-E148-E155.md)
- [English Results](RESULTS-E148-E155.en.md)
