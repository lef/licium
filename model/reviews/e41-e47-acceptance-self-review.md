---
Type: REVIEW
Updated: 2026-07-17T13:22:00+09:00
Status: confirmed
Tags: licium, model, acceptance, review, e41, e42, e43, e44, e45, e46, e47
Description: E41–E47 Acceptanceと35 expected TSVに対するself red-team review、五finding、Correction採用、残存riskの記録。
---

# E41–E47 Acceptance Self Review

## Scope and Method

[E41–E47 Acceptance](../ACCEPTANCE-E41-E47.md)初版と35 expected TSVを、fixture／evaluator／runnerが一つもない状態で次の観点から評価した。

- fixture constraintsだけから各rowを手で再導出できるか。
- result envelopeがRoot、Profile、Context、Trust observationを失わないか。
- negative identityが実際にpositive inputと異なる結果を作れるか。
- E16–E29を新規証明として数えていないか。
- multi-Head、cross-Authority ancestry、untrusted Publicationをsilent winnerへ潰していないか。
- comparison／demonstrationをfalsificationと呼んでいないか。

外部LLM、Claude、Opusは使用していない。review中もsource、SQL、runner、manifest、self-testは作成していない。

## Findings

### AR1 — high — incomplete associationをscalarへ再encodeしていた

E41初版diagnosticはmissing association `(x,new)`を`member_id=x/new`として一fieldへ詰めていた。delimiterの意味、escape、Literal／Ref型が未定義であり、E25–E30が避けた「bare tupleをdetail scalarへencodeする」問題を再導入する。

Resolution: accepted。diagnostic columnsを`member_kind,id,value`へ分け、expected TSVを七fieldsへ訂正した。

### AR2 — high — Trust evaluation revisionがresultから消えていた

PLAN self-reviewはHeadSet評価にTrustRule revisionをpinするとしたが、初版expectedの多くはAuthorityとRootだけを返した。同じRepository snapshotでもTrust rulesが変わればHeadSetが変わるため、terminal commandが同じだっただけでは再現できない。

Resolution: accepted。HeadSet、accepted Publication、PublishedView、trust diagnosticへ`trust-v1`を追加した。E46は既存の独立`evaluation-input-revisions` relationを維持する。

### AR3 — high — View envelopeがEごとに縮退していた

E41はIdentity Definition、Profile revision、Context selectorを持つ一方、E42、E44、E45のRoot指定ViewsはRoot、ID、Valueだけだった。これでは同じRootから異なるIdentityを構成するLiciumの中心境界をoracle自身が失う。

Resolution: accepted。三relationsへ`identity-default`、`profile-value-v1`、`context-default`とpublication stateを追加した。Identity result bytesへmetadataを混ぜず、TSV relationをresult envelopeとして扱う。

### AR4 — high — E46 negative inputが存在せずvacuousだった

`e46-negative-fused-store-and-accept`はLocal pathがuntrusted Publicationを誤受理するmutantだが、初版logical traceはauthorized `r1/r2/r3`しか含まなかった。そのままではbroken evaluatorもcorrect evaluatorと同じ結果になり、negative identityが成立しない。

Resolution: accepted。両Executorへ同じcomplete `e46-rx`とuntrusted Publicationを保存するstepを追加した。正しいpathはunaccepted、mutantだけがHeadSetへ混入する。

### AR5 — medium — E47 unverifiable caseに別の不自然さが混ざった

`e47-r4`は`e47-r1`をparentに持つのに、初版Publisher observationはunavailable `e47-r-missing`だけだった。unknown Head warningと「自分のparentを観測していない」問題が混ざる。

Resolution: accepted。observation-preserving outputへ`e47-r1`を追加した。unknown `e47-r-missing`は残し、warningはsnapshot-relativeのままとする。

## Accepted Boundaries

### E41 and E42 are intentionally asymmetric

E41はexplicit Root receiptによりunpublished stateを読めること、E42は同じ能力がPublishedViewへ漏れないことを別々に検査する。Root access authorization自体は未決であり、explicit read可能性を全callerへのpermissionと解釈しない。

### E43 does not claim cryptographic validation

opaque Binding equalityはtrust-stage separationを検証するだけである。Attestation-first pending preservationにはorder-sensitive negativeがあり、単なるfinal Set equalityだけより判定力がある。

### E44 multi-Head is a valid repository state

二Peerは別SQLite filesを使い、同期後に両Headsを保持する。`profile-require-single-head-v1`はtemporary fixture Profileであり、一般のIdentity merge policyではない。

### E45 Root ancestry is not Authority ownership

`e45-rother`が`e45-r3`のdescendantでも、`authority-other`のPublicationは`authority-main`のaccepted proposal集合に入らない。global DAG traversalでmain Headを消すmutantはcross-layer bugとして検出できる。

### E47 remains a demonstration

observation columnsをdropすればaware／unawareがcollapseすることはschemaから構成的に導かれる。GREENでも必須field採用は決まらない。

## Count and Sort Audit

```text
expected files:       35
non-empty files:      34
zero-byte files:       1 (E42 published-secret-leaks)
negative identities:  10
```

全rowは各Acceptance sort keyに対して`LC_ALL=C`順である。E43の`p-unsigned < p-untrusted < p-valid`、E45の`after < before < publication < root`、E47の`aware < unaware < unverifiable`を個別確認した。

## Remaining Risks for Execution Review

- expected TSVはまだSQLから独立にhand-derivedされただけで、fixtureとの一致を実行していない。
- dedicated runnerが35 relationsをfileごとに比較し、empty expectedをskipしないことを確認する必要がある。
- E42 negative outer testは二sentinel bytesをactualで直接確認する必要がある。
- E44／E46はdatabase file inode／pathが別であることをtest evidenceへ残す必要がある。
- E45 recursive ancestry queryはcycle時にhangしない仕組みが必要だが、cycle semantics自体は本batch外である。
- E46 final comparisonを固定zero rowsから直接SELECTする実装は禁止し、Local／Peer actual relationsのsymmetric differenceから導出する必要がある。
- E47 `publication_object_count=2`はopaque Object identityをsemantic Publisher intentと同一視しないよう注意する。

## Verdict

AR1–AR5をAcceptance Correction 1とexpected TSVへ反映後、fixture実装へ進める。35 expected relationsは実装前oracleとして十分具体的で、十negative identitiesはそれぞれ独立したboundary violationを持つ。

SELF_REVIEW_ACCEPTED_E41_E47_ACCEPTANCE

## Review Correction 1 — 2026-07-17T13:26:00+09:00

初回Count and Sort Audit後の機械的`LC_ALL=C sort -c`で、E47 `e47-p-unverifiable`のobserved Heads二rowsが逆順と判明した。初回reviewの「全rowがC順」という記述はこの一箇所について誤りだった。

expected row setは変えず、`e47-r-missing`、`e47-r1`の順へ訂正した。全35 filesへ再度`sort -c`を実行するまで、本Correctionより前のsort verdictを最終evidenceとして扱わない。

## Final Validation Evidence — 2026-07-17T13:27:00+09:00

Review Correction 1後に次を再実行した。

```text
expected files:                         35
per-E counts:                           5 / 6 / 6 / 6 / 4 / 4 / 4
LC_ALL=C sort -c:                       all 35 passed
declared TSV field counts:              all 34 non-empty files passed
zero-byte E42 secret-leak expected:     0 bytes
negative identity recount:              10 unique labels
CS-MD frontmatter:                      0 MUST, 0 SHOULD
CS-MD references:                       0 MUST
git diff --check:                       clean
non-expected E41–E47 artifacts:         0
```

reference lintのSHOULDはrelative internal linksに`repo:blob-hash`を推奨する七件だけである。新規uncommitted documentsの相互参照と既存Licium規約に合わせ、relative linksを維持した。

既存regressionも全てstatus 0だった。

```text
main semantic runner:                   178 evaluations passed
state contract runner:                  4 checks passed
distributed repository runner:          6 targeted + 8 negative passed
repository kernel runner:               6 targeted + 11 negative passed
kernel prototype runner:                13 checks passed
pair/tuple runner:                      all PT1–PT5 checks passed
epoch rotation runner:                  4 positive + 21 negative passed
```

このevidenceはexpected-only Acceptanceが既存runnerを壊していないことを示す。E41–E47のbehavioral GREENはまだ一件も主張しない。
