---
Type: REVIEW
Updated: 2026-07-30T13:00:00+09:00
Status: active
Tags: licium, review, oidc, integration, authentication, roadmap, tdd
Description: Protocol Integration Proof Plan／Acceptanceの独立critical review、replaceability blocker、七つのrequired correction、adjudication boundaryを保存する。
---

# Protocol Integration Proof Plan and Acceptance Review

## Scope and Binding

reviewerは次をread-onlyで検査し、fileを変更しなかった。

- `model/PLAN-PROTOCOL-INTEGRATION-PROOF.md`;
- `model/ACCEPTANCE-PROTOCOL-INTEGRATION-PROOF.md`;
- `docs/licium-minimal-data-model.md` Sections 17–21;
- `docs/core-contract-v0.en.md`;
- `docs/backend-conformance-v0.en.md`;
- current public `README.md`.

review開始後にPlanへengine inventory link等が追加されたため、reviewerが報告した
file bindingは次である。

```text
reviewed Plan SHA-256:
a9fcc10e3698d146ab1234560aeeb36ac2412b76ddb58b410a2f4984dc4f630c

reviewed Acceptance SHA-256:
bfb2d06fc6ace8fd82c448bdb9f56a52bac6536ea6ca475015d78042125f37c2
```

reviewerはSpark wording outputをauthorityとして使わず、独立に評価した。

## Verdict

```text
High:   1
Medium: 6
Low:    1

CHANGES REQUIRED
```

## Findings

### High 1 — Proposed proof never actually replaces the backend

Planはdirect pathとOIDC pathを同じSQLite backendに対して比較し、将来の
backend-replacement gateを定義するとだけ述べる。Acceptanceのdirect-versus-
pre-claims equivalenceは、「OIDCがこのSQLite resultを変えない」ことは検査できるが、
backend replaceabilityを証明しない。completion evidenceも単一backend versionしか
要求しない。

Minimal correction:

- independently implementedなP1 contract providerを二つ要求する;
- SQLiteとnon-SQLite implementation、または後続Rust implementationを使う;
- fixed inputs、adapter semantics、OIDC engineを変えずに実行する;
- semantic、failure、provenance difference 0を要求する;
- backend endpoint／selectionだけが変わったことを記録する;
- 結論を実際に検査した二実装へ限定する。

### Medium 2 — Raw OIDC vocabulary can leak into evaluation semantics

Planは`client_id`、`scope`、`acr`、`amr`、`sub`をProfile／Context／
Authentication Evidenceへmapすると述べる。AI04はmandatory field化だけを禁止するが、
current boundaryはCoreへprotocol-specific fieldを含めない。

Minimal correction:

- raw OIDC valuesはadapter ownershipに留める;
- versioned adapter policyによりprotocol-neutralなpurpose、relying party、
  projection selection、assurance inputsへmapする;
- Core、canonical Source、backend contractのmandatory／optional OIDC fieldを
  禁止する;
- PI-N03を全raw OIDC vocabularyへ拡張する;
- integration Profile／Context formsはcandidateでありcompleted Core semanticsでは
  ないとする。

### Medium 3 — Credential-state ownership is undefined

credential verifierがID／Passwordを検査する一方、credential binding／verifier
stateのownerがない。engine-selection documentationだけではhidden user-store
dependencyをbehaviorallyに否定できず、PI-N09もdeclaration mutationに留まる。

Minimal correction:

- exact synthetic credential authority／store、immutable revision／digest、
  stable subject-key binding、provenance boundaryを定義する;
- canonical engine user recordなしでloginできることを示す;
- stale／decoy engine user dataがsubjectまたはclaimsをoverrideしないことを示す;
- permitted engine session／authorization stateとcanonical account storeを区別する。

### Medium 4 — `sub` invariants conflate claim-selection Context with subject identity

OI07はunspecified Context change全般で`sub` stabilityを要求するが、Contextが別Entity、
tenant、authority、subject boundaryを選ぶ可能性がある。OI08はsubject-key tupleを
固定する前にpolicy revisionでexpected changeを認める。

Minimal correction:

- issuer、subject type、stable protocol account key、policy semantics／revision、
  pairwise sector identifierを固定する;
- selected Entity／subject keyを固定したままclaim-selection Contextだけを変える;
- distinct-Entity non-collision／non-reassignment、public-sub stability、pairwise
  sector behavior、intentional semantic policy changeをcontrolする。

### Medium 5 — Ordinary read and persisted Result are partially collapsed

PN09はordinary authentication readがRepository state、Result、Observationを
書かないとする一方、AI05／OI06はIdentity “Result” material／provenanceを要求する。
CC06／CC07ではephemeral Outcomeとpersisted Resultは別であり、Result recordingは
separate `0/1/0` operationである。

Minimal correction:

- ordinary pathはephemeral Outcome／projection receipt provenanceを使う;
- persisted Resultを扱う場合はseparate explicit record-only caseとする;
- state transitionとDecision Observationを作らないことを検査する。

### Medium 6 — Positive oracles remain circular and TDD order is wrong

PN01は独立credential vectorなしに「valid」をverifier acceptanceで定義する。PN05／
OI04もexact permitted／expected setsを固定しない。Section 10はfixtureより前ではなく、
実装前にobservationsをfreezeするだけである。PlanはGREEN後にnegative controlsを置く。

Minimal correction:

- fixture／source／runnerより前にexact synthetic input vectors、pins、
  accepted／rejected envelopes、selected values／relations、subject inputs、
  independently derived oracleを固定する;
- 全required controlsも同revisionでfreezeする;
- 各behaviorでmissing-runner／control REDをimplementing GREENより先に記録する;
- mutantに合わせてoracleを変更しない。

### Medium 7 — Blanket non-vacuity is insufficient

static coupling、runtime semantics、public prose、authorization workflowでは
non-vacuity evidenceが異なる。dead codeでもPI-N01を満たし得る。PI-N09はwordingだけで
終わり得る。PI-N12はreal pushをexerciseしてはならない。

Minimal correction:

- control class、mutation site、preserved positive preconditions、reachability
  evidence、expected gate／marker、status、postconditionsを各controlへ与える;
- workflow mutantsはisolated repositoriesで実行する;
- public sibling／remote invarianceを要求する。

### Low 8 — `standards-conformant` exceeds selection evidence

PR02とRoadmap wordingは`standards-conformant OIDC engine`とする一方、selection
evidenceはsurface documentationしか要求せずcertificationをdisclaimする。

Minimal correction:

> a pinned existing OIDC engine implementing the selected Authorization Code +
> PKCE surface

`conformant`はexact version／profileのupstream certification等を引用できる場合だけ
scopeして使用する。

## Validated Corrections

reviewerは次の先行Correctionを妥当とした。

- server-side engineとRP／test-client ownershipの分離;
- OI11／PI-N13のsame-backend direct-versus-OIDC semantic-drift check;
- refresh／revocation／logout／account lifecycleのnon-goal;
- v3 parentとRoadmap follow-upを別commitにするpromotion sequence。

## Adjudication

全findingを`accepted`とする。

High 1に対して、Rustを待たずに検査できる第二provider候補として
non-SQLite flat-file／POSIX providerを置く。ただし二実装でGREENになっても、
backend一般またはRust replacementを証明したとは書かない。

Medium 2–7とLow 8はPlan／AcceptanceのCorrectionへ反映する。reviewerの旧findingは
削除せず、本書に保持する。

## Re-review Requirement

Correction後のPlan／Acceptance exact bytesをfresh read-only reviewerが再検査し、
少なくとも次を明示するまでrequirementsをacceptedにしない。

- High 1が実際のsecond provider observationになったか;
- protocol-neutral mappingがOIDC field aliasに過ぎない形でCoreへ漏れていないか;
- exact oracleとcontrol non-vacuityが実装前に固定されたか;
- Roadmap-only publicationとintegration completionが混同されないか。

## First Re-review — Three Medium Corrections Required

re-reviewerは次のexact bytesへbindingした。

```text
Plan SHA-256:
212b836449aeaeca0e3db24f878489485e7a44f68096747a27cc6999f675f7e5

Acceptance SHA-256:
310a4ade0e5fb22167f4997182e4b2adbaa0ac59f8124039eb79de0022942121

hash drift:
none
```

Disposition:

```text
High:   0
Medium: 3
Low:    0

CHANGES REQUIRED
```

Resolved:

- two-provider replacementはfuture placeholderではなくactual required observationになった;
- provider BはSQLite／provider Aを使用しないindependent implementationになった;
- Outcomeとpersisted Resultを分離した;
- credential-store ownershipとengine-decoy behaviorを定義した;
- subject collision、pairwise sector、migration handlingを改善した;
- exact vectors／oracle／controlsをRED／GREENより前に置いた;
- class-specific non-vacuityとisolated workflow postconditionsを要求した;
- evidenceのない`standards-conformant`を削除した;
- Roadmapとintegration evidenceのpromotion cycleを分離した。

Remaining Medium 1:

Roadmap-only publicationがSection 2、3、8、9を要求していたが、renumber後の8、9は
Backend ReplacementとNegative Identitiesであり、PN／OI／BRを`NOT IMPLEMENTED`に
保つSection 11と矛盾した。

Adjudication:

`accepted`。参照をSection 2、3、10、11へ訂正する。

Remaining Medium 2:

raw OIDC valuesをadapter内に留める記述はあったが、mapping-policy exact vectorがなく、
`client_id`等を`relying_party_ref`等へrenameして値をcopyするalias漏洩をPI-N03が
検出しなかった。

Adjudication:

`accepted`。exact mapping-policy row／digest、raw protocol sentinels、backend側surface
全体のzero-occurrence、`RAW_PROTOCOL_VALUE_ALIAS` controlを追加する。

Remaining Medium 3:

credential store row digestは正しかったが、`credential-store-v1`とdigest、
credential authority revision／digestのbindingが不十分だった。subject vectorには
subject type、selected Entity、OI07をinstantiateする第二claim-selection Contextが
なかった。

Adjudication:

`accepted`。credential authority／store binding rowとdigest、subject type、Entity、
Context A／Bと同一expected `sub`を追加する。既存の
`migration_required / no token` caseは保持する。

三Correction後もrequirementsはfresh second re-reviewまでacceptedにしない。

## Second Re-review — Accepted

second reviewerは次のexact artifactsをfreshに再読した。

```text
Plan SHA-256:
212b836449aeaeca0e3db24f878489485e7a44f68096747a27cc6999f675f7e5

Acceptance SHA-256:
bfd95bc716bf467e5bd4f7212515c917ab762d7d973ace8cdb1f8895b0e458c0

hash drift:
none
```

Findings:

```text
High:   0
Medium: 0
Low:    0

ACCEPTED
```

reviewerは三Mediumが解消したことを確認した。

- Roadmap-only section referencesは2、3、10、11で整合する;
- raw protocol valuesはrenamed neutral fieldsへ通過できず、exact mapping vector、
  zero-occurrence surfaces、PI-N19が閉じる;
- credential authority／store bindings、subject type、selected Entity、二Context、
  stable subject invariantsがAcceptance Vectorだけから再構成できる。

新しいcontradictionまたはcircular oracle findingはなかった。reviewerはmapping-policy
canonical rowとcredential-authority binding rowのSHA-256を独立再計算し、
documented digestsと一致することも確認した。

この`ACCEPTED`はPlan／Acceptance requirementsだけをfreeze可能にする。engine
selection、fixture、provider、adapter、runtime、public Roadmap candidate、local
preparation、public pushを完了またはauthorizeしない。

## Correction 7 Requirements Review — Accepted

Rust前のtoy IdP Roadmap clarificationを、expected rows、README、inventory、
verifier implementationより先にfresh read-only reviewした。

```text
exact requirements commit:
ec1395906c61ccc2d025ceecef375d876e5f9b65

Acceptance SHA-256:
3e2a5fd5f91ce6a217a4c9fccb14dc023de2631892682dfd1d35b68d76a8d3cd

High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED
```

reviewerは次を確認した。

- 13 Roadmap IDs、10 candidate、3 not-implemented、26 bilingual locations;
- 172 full claims、122 candidate matrices、425 full locations;
- 38 oracle rows、English 19／Japanese 19;
- 13 controls／15 invocations;
- future selected and pinned engineとcurrent engine未選定の両立;
- POSIX shell／CoreがOIDCを実装しないboundary;
- planned、disposable、synthetic、isolated、non-productionを伴うpre-Rust toy slice;
- adapterがengine challengeをbackendへ写像し、Evidence／projectionを戻す方向;
- このmilestoneのrunnable sampleだけへnarrowしたPR08;
- RM-N13のone-site mutation、dedicated marker、他37 rows保持;
- expected-first orderingとold tree／binding／receipt invalidation;
- engine selection、implementation、sample、local/public mutationをauthorizeしないこと。

current READMEが新requirementsに対してREDであることは意図したTDD stateである。
