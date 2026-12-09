---
Type: REVIEW
Updated: 2026-08-11T00:00:00+09:00
Status: active
Tags: licium, review, core-v1, oidc, mutation, living-tests, e148, e155
Description: exact commit 557286439644f5333924f47b9154357e5c296d3dに対するE148–E155独立final implementation review。
---

# E148–E155 Final Implementation Review

## Review Boundary

- Reviewed commit: `557286439644f5333924f47b9154357e5c296d3d`
- Review mode: implementation、fixtures、expected relations、TDD、Results、Exit Auditのread-only inspection
- Requirements authority: `PLAN-E148-E155.md` and Acceptance 1–38
- Initial verdict: `REVISE`
- High findings: 3
- Medium findings: 2

このreview自身を除くfileは変更していない。guarded GREENのSIDとmarkerはTDD／Results／Exit Auditに記録された
evidenceとして照合したが、このreviewでcompletion runを再実行したとは主張しない。

## Findings

### H1 — actual OIDC subject-substitution control does not inject a substitute

Severity: **high**  
Blocked Acceptance: 24、26–27、31、34

`model/core-v1-integration/oidc/run.mjs:217-221`はvalid tokenから得た`claims.sub`がexpected subjectであることと、
fixtureの`injected_subject`文字列がexpectedと異なることを確認するだけである。`injected_subject`をengine、adapter、
token、claims mappingのどのdecision pointにも渡していない。それにもかかわらず`OIDC_SUBJECT_REJECTED`と
`no-accepted-claims-no-userinfo-no-core-projection`を出力する。さらにclaimsは同fileの213–216行で既に取得され、
`decoded-claims.log`へ追加されている。

wrong-nonce／wrong-audienceも`model/core-v1-integration/oidc/run.mjs:201-208`で任意のexceptionを`rejected=true`へ
畳むため、正しいaudience／nonceなら同じtokenがvalidationを通るpositive controlと、対象error identityの確認がない。
signature、issuer、JWKSその他のunrelated failureでも専用markerがGREENになり得る。

Required correction:

1. valid credential-bound subjectを確立した後、engine-sideまたはadapter-sideの実decision inputへ
   `subject-mallory`を注入する。
2. accepted subject／claims／UserInfo／Core projectionが生成されないことをcase-local artifactsで検査する。
3. wrong-nonce／wrong-audienceは同じtokenをcorrect expectationsで一度acceptしてpositive reachabilityを示し、
   その後対象expectationだけを変え、exact error class／messageを検査する。
4. OIDC controlsとIV15／IV16をcorrection後にfresh guarded integrationで再実行する。

### H2 — explicit merge choice and causal/provenance reports are fixture restatements rather than observed decisions

Severity: **high**  
Blocked Acceptance: 3、12、15–16、19–20、22、27、38

`fixtures/merge-choice.tsv`はmanifest以外から一度も読まれない。`run-scenario.sh:129-138`は`def-merge`をvalidateし、
`results.tsv`の既成`result-merge`をrecordして`effect-merge`を適用するが、pinned `merge-request-1 /
preferred-language / assoc-language-ja` relationをresolveしない。したがって`ja`はexplicit merge evaluationの結果ではなく、
`results.tsv`と`effects.tsv`に既に置かれた値である。

同様に次のportable evidenceがactual observationから独立していない。

- `run-scenario.sh:78-82`はactual Evaluationのoccurrence countを捨て、semantic association、source occurrence、
  provenance linkの三countをliteral `1/2/2`として出力する。
- `run-scenario.sh:127`はper-root languagesが異なることだけを見てtyped conflict markerをliteralに設定する。
- `run-scenario.sh:150-160`はObject IDの存在だけを確認し、Result／Transition／Observation内部のlink fieldsを読まず、
  Result ID、merge choice、Publicationをfixturesから再出力する。
- `run-scenario.sh:162-166`のEffect delta relationはRepository before／after deltaでなく、positive／negative fixture rowsの
  転記である。

このため、occurrence collapse、wrong merge choice、Observationのwrong Result link、Transitionのwrong Root link、
accepted bundleのextra／missing Objectがあってもexpected reportが一致し得る。TDDとExit Auditの
「fixture authorityへ置換し、循環的GREENを除いた」というclaimは、この範囲では成立しない。

Required correction:

1. merge-choice relationをpinned request inputとして実際にresolveし、そのselectionからResultを生成する。
2. source/provenance count、typed conflict、causal path、Effect deltasをactual Repository／local Result／before-after stateから
   deriveする。
3. causal pathはObject存在だけでなく、Transition、Observation、Root、Publicationのfield-exact linksと、producer peerの
   complete persisted Resultを検査する。
4. corresponding decision mutationを追加するか、既存mutantを拡張してwrong choice／wrong link／occurrence collapseが
   dedicated observationへ到達することを示す。

### H3 — retained living-test tiers are not executed by the aggregate gates

Severity: **high**  
Blocked Acceptance: 28–31、34

`fixtures/living-tests.tsv`は14 assetsを全件`retained`とし、tierも固定する。しかし
`verify-extended.sh:15-21`が実行するのは7 entrypointsだけで、少なくとも次を実行しない。

- `core-v0`（tier `quick`）
- `legacy-e1-e73`
- `backend-conformance`
- `evaluation-algebra` E125–E131
- `protocol-proof`（tier `integration`、proposed refactorはまだ`pending`）
- `oidc-topologies` E102–E110
- `authentication-evidence` E111–E117

`verify-living-tests.sh`はreference existenceとmanifest shapeだけを検査し、entrypointを実行しない。
`verify-all.sh`にも上記を補うpathはない。したがって14 assetsをliving retained testsとしてtierへ載せた一方、final gatesは
そのtier semanticsを満たしていない。Exit Auditの「relevant suites」subsetには、何をrelevantから除外したかのfixture-driven
policyも理由もない。特にCore v0、E125–E131、prior protocol proofは今回の統合claimへ直接関係する。

Required correction:

- inventoryをauthorityとして各current `retained` entrypointをdeclared tierで一回実行するleaf runnerを作る、または
  実行しないassetを明示的なevidence-reuse disposition／digest／理由へ分ける。
- proposed `refactored`かつparity `pending`のprior suiteをreplacementだけで代替しない。
- correction後のexact suite list、markers、guard SID、remaining 0をResults／Exit Auditへ記録する。

### M1 — merge Effect validates only its first parent Root

Severity: **medium**  
Blocked Acceptance: 12–13、19、38

`model/core-v1-integration/bin/kernel.sh:213`はcomma-separated `_bases`から最初のRootだけを取り出してvalidateする。
`effect-merge`のsecond parent `root-right`がmissingまたはincompleteでも、Resultのroot文字列とfixture parent文字列が一致すれば
bundleをcommitできる。new Rootのparent provenanceは完全なinput closureを保証しない。

Required correction: 全base Rootsを存在／completeness検査してからbundleをingestし、second-parent missing／incomplete caseで
Repository delta 0を確認する。

### M2 — IV15 does not reach the declared actual-login adapter decision site

Severity: **medium**  
Blocked Acceptance: 26–27

`fixtures/mutations.tsv`はIV15を`oidc-adapter / valid-login` mutationとするが、
`oidc/mutant-case.sh:20-23`はactual OIDC flowを起動せず、`project-core.sh`へenvironment flagを渡すだけである。
`project-core.sh:41-42`がsynthetic `oidc_nonce` rowを直接appendするため、adapter mappingまたはvalid-login reachabilityを
検査していない。

Required correction: actual valid loginのadapter-to-Core mapping decisionへraw OIDC field／valueを注入し、normal positive
preconditionを保持したままenumerated Core relationで観測してmarkerを出す。

## Acceptance Disposition

| Acceptance range | Disposition |
|---|---|
| 1–11 | mostly supported; Acceptance 3 portable evidence is blocked by H2 |
| 12–20 | `REVISE`; H2 causal/merge observation and M1 second-parent completeness |
| 21–25 | actual Authorization Code + PKCE／ID Token／UserInfo positive flow is present; Acceptance 24 is blocked by H1 |
| 26–27 | `REVISE`; H1、H2、M2 leave declared decision controls incomplete or off-site |
| 28–30 | inventory structure is present, but retained execution semantics are blocked by H3 |
| 31–38 | recorded guard/profile/docs evidence is internally consistent for the suites actually run; overall closure is blocked by H1–H3 and M1–M2 |

## Confirmed Boundaries

The review did confirm the following implementation properties:

- SQLite／flat-file backend ingest uses replace-on-complete state, so the normal four-row Effect bundle is one backend replacement;
- ordinary Evaluation、Result persistence、Effect、and Publication are separate code paths;
- Receipt Definition／Semantics／validator／shape／capability checks reach their intended normal cases;
- same-ID collision preserves receiver canonical bytes and the valid prefix in the declared sync control;
- prefix-one／same-session resume and fresh SQLite reopen paths are actual executions;
- direct Core projection and OIDC pre-claims projection are separately implemented and each compared with a frozen oracle;
- the cited guarded implementation commit `3420bb0924aa` differs from the reviewed commit only by evidence documents, not executable files.

These positives do not remove the false-green paths above.

## Verdict

`REVISE`

The final implementation review cannot satisfy Acceptance 34 or close the active Exit Audit until all High findings are corrected and
the Medium findings are either corrected or explicitly re-scoped by a requirements revision. Preserve this initial review and append
correction／re-review history rather than replacing the findings.

## Independent Correction Re-review — exact commit `ca9571ac43fe`

### Review boundary

- Re-reviewed commit: `ca9571ac43fe1cbb5d5949bf0d5714f297f95090`
- Re-reviewed scope: the initial H1–H3／M1–M2 findings, Acceptance 1–38, current implementation、fixtures、expected
  relations、living-test routing、TDD、Results、and Exit Audit
- Runtime treatment: this re-review did not rerun heavy tests. It inspected the preserved guarded evidence, including
  unsuccessful guard attempts, the split successful heavy evidence, and the explicit absence of a heavy aggregate final marker.
- History treatment: the initial `REVISE` findings above remain authoritative history. This section records their correction
  disposition and supersedes only the initial final verdict for the corrected tree.

### Correction findings

#### H1 — corrected

The same wrong-nonce／wrong-audience token is first accepted with its correct audience and nonce, after which only the target
expectation changes. The detector requires the exact `OIDCNonceMismatch` or `JWTClaimValidationFailed` identity and message.
Subject substitution now occurs after a valid token at the actual adapter subject-resolution input: `subject-mallory` reaches a
rejected adapter decision, while the case produces no accepted mapping、UserInfo、or adapter-to-Core relation. The outer verifier
independently checks those case-local artifacts. The corrected guarded integration at `a6b9872118cc` passed all four frozen OIDC
relations and the actual negative-control path.

Disposition: **resolved**. Acceptance 24、26–27、31 are no longer blocked by H1.

#### H2 — corrected

The pinned merge choice is resolved against an actual Repository association before the merge Result is recorded. Source occurrence
and provenance counts come from actual Evaluation／Repository state; conflict uses the pinned predicate and per-Root values; causal
rows inspect actual Transition、Decision Observation、Root、Publication、and producer-local Result fields; accepted Effect deltas come
from before／after Repository exports.

Normal derivation alone is supplemented by three controls outside the frozen IV01–IV16 registry. They alter the actual occurrence
aggregation, merge selection, and persisted Observation Result link, then require exact illegal fields in generated reports or
Repository Objects. They do not accept a control flag、generic nonzero status、generic final mismatch、or a post-generation report
edit as evidence. Existing semantic expected relations were not rewritten to accommodate the controls.

Disposition: **resolved**. Acceptance 3、12、15–16、19–20、22、26–27、38 are no longer blocked by H2.

#### H3 — corrected, including split heavy evidence

The living-test inventory remains a fourteen-row retained universe. The inventory-driven runner selects unique entrypoints by tier as
`quick=1`、`integration=1`、`extended=10`、and `extended-heavy=2`; proposed refactoring with pending parity does not replace or remove
an earlier test. Quick、integration、and extended have their recorded tier markers and successful per-entrypoint invocations.

The heavy evidence is split but sufficient for the stated Acceptance contract:

- in guarded SID `2912395`, the backend-conformance entrypoint completed its sealed session、full gate、and both negative self-test
  sets, and the inventory runner emitted its retained `PASS invocation=1`; only the subsequently started receipt entrypoint timed out;
- the incomplete receipt-six-peer entrypoint was then invoked from fresh state under its own guard and completed its quick gate、two
  fresh scenarios、behavior gate、and yash／dash／BusyBox checks at SID `2496820`, with remaining 0;
- SID `2912395` also reported remaining 0 after the timeout. The documents do not claim receipt success or tier completion from that
  timed-out run, and explicitly state that `CORE_V1_EXTENDED_HEAVY_VALID` was not emitted.

Acceptance 31 requires the relevant suites to be GREEN from fresh output; it does not require one process、one guard session、or one
aggregate marker to carry all successful evidence. Each heavy manifest entrypoint therefore has one fresh successful execution. The
failed partial receipt attempt is retained as failed-run history rather than counted as successful evidence. The split does not weaken
the target decisions or postconditions and avoids inventing an aggregate success that did not occur.

Disposition: **resolved**. Acceptance 28–31、35–36 are not blocked by the split execution boundary.

#### M1 — corrected

`apply-effect` validates every comma-separated base Root before ingest. The missing-second-parent control receives the exact typed
Root failure and compares pre／post Repository exports to prove delta zero.

Disposition: **resolved**. Acceptance 12–13、19、38 are no longer blocked by M1.

#### M2 — corrected

IV15 now executes the actual Authorization Code + S256 PKCE flow. After the valid login reaches adapter-to-Core mapping, the mutant
adds the protocol-named relation at that decision site, and the detector reads that exact generated relation. IV16 continues to expose
pre-claims projection drift against its frozen oracle.

Disposition: **resolved**. Acceptance 26–27 are no longer blocked by M2.

### Acceptance re-disposition

| Acceptance range | Final disposition |
|---|---|
| 1–5 | **ACCEPTED** — contract inheritance, three physical stores, occurrence/provenance preservation, secret nonleakage, and the two Receipt placements have executable evidence. |
| 6–11 | **ACCEPTED** — typed Definition failures, complete Receipt bindings, local capability boundary, write-free Evaluation, and Result／Effect separation are field-exact. |
| 12–20 | **ACCEPTED** — Effect atomicity and all-parent validation, HeadSet conflict／merge／Publication separation, sync controls, local export boundary, restart, and historical pinning are observed. |
| 21–25 | **ACCEPTED** — actual OIDC flow, independent direct／pre-claims oracles, protocol nonleakage, targeted negative controls, and Node-free quick independence are present. |
| 26–27 | **ACCEPTED** — IV01–IV16 plus the separate H2 derivation controls reach actual decision sites and detect exact illegal observations. |
| 28–30 | **ACCEPTED** — all fourteen earlier tests remain retained; proposed migration parity remains honestly pending, so no unproved refactoring、supersession、or retirement is claimed. |
| 31–33 | **ACCEPTED** — fresh successful evidence covers all retained entrypoints, including the explicitly split heavy pair; portability、profile、CS-MD 0 MUST、and the `cs-md-only` binding are recorded. |
| 34–38 | **ACCEPTED** — requirements review was accepted; this independent correction review accepts the implementation; successful guarded boundaries and aborted-attempt cleanup leave remaining 0; bilingual Results／Exit Audit preserve migration and unsupported-claim boundaries; no promotion occurred; fixture／expected authority is manifest-checked. |

The unsuccessful development and resource-guard attempts remain in the TDD ledger and are not promoted to completion evidence. For
Acceptance 35, the successful cited sessions report remaining 0; the failed guard attempts either report remaining 0 themselves or
retain an explicit post-abort owned-process-zero check. This satisfies the cleanup purpose of the guard requirement without treating a
failed run as GREEN.

### Remaining boundaries

This acceptance is limited to the design/model-validation scope and finite fixtures. It does not establish production readiness、a
stable specification or API／wire format、general consensus or liveness、Byzantine or DoS resistance、production durability、real
network／TLS correctness、Trust Framework correctness、a stable algebra or List semantics、or conformance of Rust、Spanner、or any
other production implementation. Pending proposed test refactorings remain pending; the accepted result preserves the value and
execution evidence of the earlier tests rather than claiming their replacement.

## Final Correction Verdict

`ACCEPTED`

At exact commit `ca9571ac43fe1cbb5d5949bf0d5714f297f95090`, all initial High and Medium findings are corrected. The lack of
one `CORE_V1_EXTENDED_HEAVY_VALID` marker is a disclosed orchestration boundary, not a semantic or Acceptance blocker, because both
declared heavy entrypoints have separate fresh successful evidence and the timed-out aggregate is not represented as successful.
