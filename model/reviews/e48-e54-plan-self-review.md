---
Type: REVIEW
Updated: 2026-07-17T15:10:05+09:00
Status: confirmed
Tags: licium, model, identity-definition, context, delegation, multi-head, replay, review
Description: E48–E54計画の循環fixture、認可scope creep、multi-Head先取り、評価器revision欠落を検査したself-red-team。
---

# E48–E54 Plan Self Review

## Scope

[E48–E54 Plan](../PLAN-E48-E54.md)初版を、fixture／Acceptance／expected outputが存在しない状態で次の観点から評価した。

- 選びたいIdentityDefinition shapeをsource schemaへ埋め込んでいないか。
- `Delegation`専用rowを置いて「通常Relationで足りる」を循環的に示していないか。
- Contextがexpected role labelによる直接filterになっていないか。
- Identity compositionと最終authorization decisionを混同していないか。
- multi-Head defaultを観測前に選んでいないか。
- replay inputsに評価algorithmの意味論revisionが欠落していないか。
- E54が全候補fieldを無条件に保持する巨大envelopeになっていないか。

外部reviewer、Claude、Opusは使用していない。

## Findings

### SR1 — high — Candidate-specific source relationsが結論を先取りした

Common Logical Fixtureは`IdentityDefinition`、`DefinitionSelection`、`Delegation`、`DelegationConstraint`をsource relationsとして列挙した。このshapeのままでは、structured Definitionとspecial Delegation rowを読み出すevaluatorがGREENになるだけである。特にE50の問い「通常Relationとtyped upper interpretationで十分か」に対し、入力がすでにDelegation専用tupleなので循環していた。

Correction:

- authoritative source fixtureをPair、TypedValue、Relation、Root membershipとneutral `ObjectField` recordsへ限定する。
- `Definition*`、`Delegation*`はcandidate decoderが作るderived relationsまたはcomparison projectionとする。
- 同じneutral source bytesからD1–D4、G1–G4を評価する。
- special schemaの使いやすさはcomparison対象にできるが、Core採用の証拠には数えない。

### SR2 — high — Exercisabilityが最終authorizationへ越境していた

E50／E52は`exercisable-authorities`と表現し、Context、validity、scopeを満たすrelationを出力する。しかし最終的にrequestをpermit／denyするには、resource state、request action、environment、risk、obligations等が必要になり得る。Identity generation batchがここまで判断すると、general authorization engineを非目標にしたScopeと矛盾する。

Correction:

- 本batchの出力を「ContextとDefinitionを満たしてIdentityResultへ含め得るdelegated-authority relation」と限定する。
- `permit`、`deny`、最終access decisionを出力しない。
- 上位Policyまたは人間がこのrelationを利用する境界を明記する。
- `exercisable`という短縮語を使用するoutputがあっても、上記限定をAcceptanceへ逐語固定する。

### SR3 — high — E51 Decision Gateが結果前にdefault選択を要求した

初版は`per-root`、`typed-conflict`、または両方を持つenvelopeをAcceptance前に選ぶとした。これでは比較実験のexpected output authorshipが設計採用を先取りする。

Correction:

- AcceptanceはM1–M5すべてのcandidate projectionsと情報損失を固定する。
- M1／M2 negative identitiesはunsafe caseを検出する。
- M3／M4／M5のdefault採用判断はRESULTSまで保留する。
- expected outputは候補能力の観測であり、採用voteではない。

### SR4 — high — Replay入力にevaluation semantics revisionがなかった

Root、Definition Object、Context、Trust revision、evaluation timeをpinしても、Definition evaluatorまたはProfile interpretationの意味論が変われば結果は変わり得る。初版R6がreplay sufficientと予測したのは過剰だった。

Correction:

- `evaluation_profile_revision`をcandidate inputとして追加する。
- R6を「data inputs pinned」とし、R7を「R6 + evaluation semantics revision」とする。
- finite fixtureでR7 semantic replayを予測する。
- evaluator executable bytes、build reproducibility、canonical serializationまで保証しない。

### SR5 — medium — HeadSet derivation observationを必須入力へ先取りした

E53はHeadSet membersとderivation observationを区別したが、E47はPublisher observationをoptional候補に留めた。historical Identity replayにHeadSet member setとTrust revisionだけで足りるcaseもあり、全IdentityResultへobservation Objectを要求する根拠はない。

Correction:

- HeadSet evidenceをmember Roots、accepted Publication evidence、evaluation observationの候補へ分解する。
- 同じresultを再生成するために必要なものと、なぜそのHeadSetになったか監査するために必要なものを分ける。
- optional `PublicationObservation`をreplay必須とは仮定しない。

### SR6 — medium — Context testがlabel filteringに退化し得る

`ctx-father`等の一labelをsourceとexpectedへ置けば、queryはlabel一致を返すだけでGREENになる。

Correction:

- authoritative inputsはpurpose、relationship、acting role、audience、assuranceを別bindingsとして持つ。
- 少なくとも一fieldだけ違うnear-miss casesを作る。
- candidateは複数bindingsのconjunctionと明示的missing-binding behaviorを評価する。
- opaque context labelはcase identifierにしか使わず、selection predicateへ使用しない。

### SR7 — medium — E54のKISS gateが機械判定できなかった

「具体的failureへtraceできるfieldだけ残す」としたが、trace relation自体がoutput候補にないため、すべてのfieldsを念のため残してもGREENになり得た。

Correction:

- `envelope-field-justification(field, requiring_case, omission_effect)`をcomparison output候補へ追加する。
- optional sections、mandatory scalar refs、diagnostic-only dataを区別する。
- source secret bytesをjustificationまたはdiagnosticへ複製しない。

## Accepted Boundaries

### E52はE49／E50の単なる重複ではない

単独のContext selectionと単独のDelegation representationがGREENでも、両者のcross-productでconfused-deputy leakが起き得る。purpose-only、audience-only、role-onlyのnear-missを持つE52は独立security testとして妥当である。

### Trust revision tokenはE55–E60を先取りしない

E53がopaque Trust revisionsによる結果差を使うのは、Trust semanticsを決めるためではなくambient current substitutionを検出するためである。historical validity、rotation、revocationの規則は次batchへ残る。

### SQLite evaluatorはIdentity engine採用を意味しない

SQLはfinite relationsを比較するdisposable oracleである。query shape、CTE、table layoutをRustまたはBackend contractへ移植しない。

## Remaining Risks for Acceptance

- neutral `ObjectField` encodingが実質的にuniversal tupleへ戻らないよう、fixture-onlyであることを固定する必要がある。
- Definition evaluator semantics revisionを何で識別するかはopaque tokenのままでよいが、tokenがoutputを実際に変えるfixtureが必要である。
- M3 per-Root ViewsとM4 typed conflictが同じinformation capacityを持つ場合、KISS以外の採用根拠はこのbatchから出ない可能性がある。
- Context completenessとDefinition completenessを一statusへ潰さないexpected shapeが必要である。
- delegation validityをsourceの`is_valid` booleanから直接読まず、declared constraintsとevaluation timeから導出する必要がある。
- secret sentinelはvalues、relations、diagnostics、conflict evidence、justification全出力を走査する必要がある。

## Validation Evidence

2026-07-17T15:10:05+09:00にCorrection反映後の八文書を明示指定して検査した。

```text
CS-MD frontmatter:       8 files, MUST 0, SHOULD 0
CS-MD references:        8 files, MUST 0
git diff --check:        clean
new E48–E54 fixture:     none
new expected TSV:        none
new runner:              none
public repository:       clean

E41–E47 publication:     7 targeted + 10 negative identities passed
E1–E30 main:             178 evaluations passed
state contract:          4 checks passed
distributed repository:  6 targeted + 8 negative identities passed
repository kernel:       6 targeted + 11 negative identities passed
kernel prototype:        13 checks passed
pair／tuple:              all PT1–PT5 stages, status 0
epoch rotation:          4 positive + 21 negative identities, status 0
```

reference lintの99 SHOULDは、既存方針を含むrelative internal linksに対する`repo:blob-hash`推奨である。broken referenceのMUST diagnosticは0だった。pair／tupleとepoch runnerは複数stageを順番に実行し、last lineは各最終stageだけを表示したが、outer status 0を確認した。

## Verdict

SR1–SR7をPLAN Correctionへ反映すれば、E48–E54はAcceptance作成へ進める。ただしPLANはIdentityDefinition、Context ontology、Delegation primitive、multi-Head default、Rust typesを採用したものではない。

SELF_REVIEW_ACCEPTED_E48_E54_PLAN

## References

- [E48–E54 Plan](../PLAN-E48-E54.md)
- [E1–E47 Evidence Map](../../docs/evidence-map-e1-e47.ja.md)
- [E41–E47 Results](../RESULTS-E41-E47.md)
