---
Type: PLAN
Updated: 2026-07-17T21:00:00+09:00
Status: active
Tags: licium, model, e55, e60, trust, temporal, rotation, revocation
Description: Trustの時間軸、Key Binding、rotation、revocation、複数Trust視点、再評価recordをSQLiteとPOSIX toolsで比較するE55–E60 cheap experiment計画。
---

# E55–E60 Trust Temporal Semantics Experiment Plan

## 1. Goal

E41–E47はPublication、Attestation、Trust acceptanceを分離し、E53はopaque Trust revisionをsemantic replay inputへpinした。E51RはDefinition、Constraint、Semantics、Source、Bindings、Resultをordinary graph refsとして扱う候補を得た。

本batchは、次の未決部分をcheap fixtureで可視化する。

> TrustはRepository Objectの永続属性でも、現在時刻に対する一つのglobal booleanでもない。明示されたevidence cut、Trust Definition、bindings、評価時点から導出されるResultである。

候補形は次である。

```text
TrustResult = E(
    evaluation_semantics_ref,
    trust_definition_ref,
    evidence_graph_ref,
    binding_graph_ref,
    temporal_bindings,
    knowledge_cut_ref
)
```

これはAPI signature、Rust type、最終Definition languageではない。

## 2. Questions

1. historical validityとcurrent acceptanceを一booleanへ潰すと何が失われるか。
2. `evaluation_time`と「どのevidenceまで知っていたか」を分ける必要があるか。
3. Root、Publication、Attestation、Key Bindingを分離したままrotationできるか。
4. new bindingを単なる`latest`または文字列順で選ばず、明示evidenceで継承できるか。
5. revocationのeffective time、receipt／observation、policy interpretationを分ける必要があるか。
6. 同じPublication／Attestationを異なるTrust Definitionsが異なるResultへ評価できるか。
7. offline personal AuthorityとEnterprise Authorityをcentral masterなしに同じTrust evaluation形へ置けるか。
8. Trust Definition自身をordinary Source graphとしてvalidationできるか。

## 3. Hard Boundaries

### 3.1 Allowed Tools

- SQLite。
- POSIX shとstandard tools。
- sed、awk、sort、diff。
- TSV、CS-MD。

Python、Perl、Ruby、Node、Rust、外部crypto libraryは使用しない。

### 3.2 No Real Cryptography Claim

signature bytes、public keys、certificate paths、secure clocksはopaque fixture valuesとする。`verified` observationをSQLで与えても、実署名検証、X.509、VC、mDL、PQC、安全なkey custodyを証明しない。

### 3.3 No Global Clock Assumption

fixtureは比較可能な有限time tokensを使うが、分散clock同期、trusted timestamp、clock skew、rollback-resistant clockを解決しない。sourceが自己申告したtimestampだけをauthorityある事実として採用しない。

### 3.4 No Ambient Latest

queryはwall-clock current、insertion order、lexical revision ordering、最大timestampを暗黙defaultにしない。Evaluation Requestが選んだrefsとtemporal bindingsだけを消費する。

### 3.5 Append-only Evidence

rotationまたはrevocationは旧Binding、Attestation、Trust Resultを上書きしない。新Evidenceと新Resultを追加する。物理GC、crypto shredding、retentionは扱わない。

### 3.6 Definition Graph Continuity

Trust Definitionだけを特別なstorage classにしない。E51Rと同様、Definition、Constraint、Binding、Evidence、Evaluation Request、Resultをordinary graph dataとして表現するcandidateを使う。ただし四列fixture relationをCore Tupleとして採用しない。

## 4. Logical Distinctions Under Test

```text
Root
  != Publication
  != PublicationAttestation
  != KeyBinding
  != VerificationObservation
  != TrustAcceptance
```

時間軸も分ける。

```text
asserted_at        sourceが主張した時点
valid_from/to      Bindingまたはruleが適用される区間
effective_at       rotation／revocation ruleの意味上の境界
observed_at/cut    evaluatorがevidenceを取得した順序またはsnapshot
evaluation_time    どの時点について問うか
```

すべてを必須fieldとして採用するのではなく、E55で情報差を比較する。

## 5. Dependency Graph

```text
E55 temporal axes / knowledge cut
 ├─> E56 attestation and binding separation
 │    └─> E57 rotation continuity
 ├─> E58 revocation interpretation
 └─> E59 plural Trust perspectives

E56 + E57 + E58 + E59
 └─> E60 pinned TrustResult and Definition-as-Source
```

## 6. Common Fixture Vocabulary

候補graphは少なくとも次をordinary recordsで表す。

```text
Publication p1 -> Root r1 for Authority A
Attestation a-old -> p1 via Binding b-old
Attestation a-new -> p1 via Binding b-new
Binding b-old -> Authority A / key-old
Binding b-new -> Authority A / key-new
RotationEvidence rot-1 -> b-old to b-new
RevocationEvidence rev-1 -> b-old
VerificationObservation -> attestation / verifier / cut / outcome
TrustDefinition td-enterprise
TrustDefinition td-personal
EvaluationRequest -> S / D / G / B / temporal bindings / cut
```

`key-old`等のlabelは順序または信頼度を持たないopaque identifierである。

## 7. E55 — Temporal Axes and Knowledge Cut

### Method Class

Comparison、information-loss demonstration、Behavioral counterexample。

### Question

Trust evaluationを再現するために、evaluation timeだけで十分か。late-arriving revocationまたはrotation evidenceに対し、同じevaluation timeでもknowledge cutが違うとResultが変わるか。

### Candidate Inputs

```text
T1 evaluation time only
T2 evaluation time + latest evidence
T3 evaluation time + evidence Root/cut
T4 T3 + Trust Definition ref
T5 T4 + temporal binding set
```

### Fixture Shape

- `cut-before-revocation`にはPublication、old Attestation、old Bindingだけがある。
- `cut-after-revocation`には同じobjectsにRevocationEvidenceが追加される。
- 両cutを同じhistorical evaluation timeで評価するcaseを持つ。
- current evaluation timeだけが違うcaseも持つ。
- asserted timeは同じだがreceipt cutが違うlate evidenceを持つ。

### Predictions

- evaluation timeだけでは、当時どのevidenceが利用可能だったかを再現できない。
- evidence cutだけでは、どの時点についてBinding applicabilityを問うかを固定できない。
- `max(time)`またはlast inserted rowは意味論を固定しない。
- fixture上、T5は入力差を説明できるが必要十分性の一般証明ではない。

### Candidate Output Families

- temporal-axis matrix。
- cut contents。
- evaluation input matrix。
- same-time／different-cut results。
- same-cut／different-time results。
- missing-axis diagnostics。

### Negative Identities

- evaluation timeとknowledge cutを同一視する。
- ambient latest evidenceを読む。
- source asserted timestampをreceipt evidenceとして使う。
- lexical cut IDを時間順に扱う。

## 8. E56 — Root、Publication、Attestation、Key Binding Separation

### Method Class

Behavioral capacity test、non-collapse comparison。

### Question

同一Publicationへold／new、複数suiteのAttestationsを追加しても、RootとPublicationの意味identityを変えずにTrust evaluationできるか。

### Fixture Shape

- 一Root、一Publication。
- old BindingによるAttestation。
- new Bindingによる再Attestation。
- 同じBindingによる別suite Attestation。
- verified、failed、unobservedのVerification Observations。
- storedだがTrust Definitionでauthorityへ結び付かないBinding。

### Predictions

- re-signingは新Attestation Objectを追加し、Root／Publicationを置換しない。
- Attestation storageはsignature verificationでもTrust acceptanceでもない。
- Verification successだけではBindingがAuthorityへ受理されるとは限らない。
- 一Attestation failureが同じPublicationの別valid Attestationを消去しない。

### Candidate Output Families

- object separation matrix。
- Publication-to-Attestation evidence graph。
- verification observations。
- binding applicability。
- Trust acceptance candidates。
- re-signing identity comparison。

### Negative Identities

- Rootへsignature／keyを埋め込みre-signでRoot identityを変更する。
- stored Attestationをverified扱いする。
- verified signatureをAuthority trustと同一視する。
- 一failureでPublication全体をunconditionally rejectedにする。

## 9. E57 — Rotation Continuity and Offline Evaluation

### Method Class

Behavioral test、order-independence comparison。

### Question

new Bindingは何によりold Bindingの後継として受理されるか。offline evaluatorがold cutで評価したResultと、sync後のResultを両方保持できるか。

### Candidate Rotation Evidence

```text
K1 name says newer
K2 valid_from is later
K3 old Binding attests new Binding
K4 Authority rotation statement + accepted old Binding
K5 external Trust Definition explicitly binds both
```

K1／K2は順序情報を持つがauthority continuityを単独では証明しない。K3–K5を比較し、default winnerをPLANで決めない。

### Fixture Shape

- overlap interval where old and new are both applicable。
- old-only、overlap、new-only evaluation times。
- rotation evidence before／after Binding delivery order。
- offline cutにはold Binding、sync cutにはnew BindingとRotationEvidenceがある。
- malicious unrelated Bindingが`newest`を主張する。

### Predictions

- load orderを変えてもpinned cutのsemantic Resultsは一致する。
- `latest key wins`はunrelated Bindingを受理する反例を持つ。
- overlapは二valid Attestationsを許し、storage LWWを要求しない。
- historical old-cut Resultはsync後も再評価可能である。
- rotationはRootまたはPublication rewriteを要求しない。

### Candidate Output Families

- rotation evidence candidates。
- binding applicability by time。
- accepted attestations by cut。
- offline／synced result comparison。
- delivery-order equivalence。
- continuity diagnostics。

### Negative Identities

- lexical／timestamp latest Binding winner。
- new Binding受信でold Bindingを削除する。
- RotationEvidence到着順をsemantic authorityにする。
- overlapを一BindingへLWW collapseする。
- sync後にhistorical old-cut評価をambient currentへ置換する。

## 10. E58 — Revocation Effective Time and Interpretation

### Method Class

Comparison、Behavioral counterexample。

### Question

RevocationEvidenceの存在を、全過去のuniversal invalidationとしてhard-codeすべきか。effective time、knowledge cut、Trust Definitionが異なるとResultはどう変わるか。

### Candidate Interpretations

```text
RV1 prospective: effective_at以後だけ不受理
RV2 compromise: Definitionが指定した区間へ遡及
RV3 observation-bound: evaluatorがevidenceを知ったcut以後だけcurrent actionへ反映
RV4 indeterminate: required evidenceまたはtime authorityが不足
```

これらはuniversal policy候補ではなく、Definition-relativeな比較対象である。

### Fixture Shape

- Publication before effective time。
- Publication after effective time。
- late-received RevocationEvidence。
- claimed effective timeを検証できないcase。
- scopeがBinding、Attestation、Publicationで異なるevidence candidates。
- same evidenceをprospective／compromise Definitionsで評価するcase。

### Predictions

- revocation rowの存在だけではhistorical validityを一意に決めない。
- same evidenceでもDefinitionが異なればResultが異なり得る。
- unknown time authorityまたはmissing scopeはsilent reject／acceptでなくdiagnostic候補となる。
- prior accepted Resultを削除せず、新Evaluation Resultとして現在判断を追加できる。

### Candidate Output Families

- revocation evidence scope。
- temporal applicability。
- Definition-relative results。
- historical／current comparison。
- incomplete／indeterminate diagnostics。
- preserved prior results。

### Negative Identities

- any revocation means all-time invalid。
- receipt orderをeffective timeにする。
- scopeを無視しAuthority全体をrevokeする。
- prior accepted Resultを更新または削除する。
- missing trusted timeをvalidまたはinvalidへsilent collapseする。

## 11. E59 — Plural Trust Perspectives and Offline Authority

### Method Class

Behavioral comparison、non-globality demonstration。

### Question

同じRepository evidenceに対してEnterprise、personal、federation参加者が異なるTrust Definitionsを適用し、global accepted bitなしにResultを保持できるか。

### Fixture Shape

- personal Authorityがofflineで作成したRoot、Publication、Attestation。
- personal Trust Definitionはself Bindingを受理する。
- Enterprise Trust Definitionは初期状態で受理しない。
- explicit cross-Authority evidence追加後だけEnterprise側が受理するcandidate。
- unrelated AuthorityのBindingを混入するnegative case。
- 同じcut／timeでDefinitionだけが違う評価。

### Predictions

- stored objectにglobal trusted flagを置くとperspective差を失う。
- personal resultとEnterprise resultは同時に存在できる。
- offline publicationは禁止されず、後続Trust evaluationへ渡せる。
- cross-Authority acceptanceはRepository write能力またはRoot ownershipと同一ではない。
- traditional SAML／OIDC FederationまたはDID protocolを必要としない。

### Candidate Output Families

- Trust perspective inputs。
- per-Definition Results。
- cross-Authority evidence graph。
- offline／synced observations。
- global-flag information loss。
- Authority leakage diagnostics。

### Negative Identities

-一accepted resultをglobal trusted propertyにする。
- personal self acceptanceをEnterpriseへ自動伝播する。
- Repository write capabilityをIdentity authorityにする。
- cross-Authority evidenceなしにunrelated Bindingを受理する。

## 12. E60 — Pinned TrustResult and Definition-as-Source

### Method Class

Behavioral completeness test、replay comparison。

### Question

E55–E59のResult差を再現し、accepted、rejected、indeterminate、unavailable、historical observationを区別するために何をpinし、何をResult graphへ残す必要があるか。

### Candidate Record

```text
EvaluationRecord {
    evaluation_semantics_ref
    trust_definition_ref
    evidence_graph_ref
    binding_graph_ref
    temporal_binding_ref
    knowledge_cut_ref
    result_graph_ref
}
```

各refの必要性を具体的なcounterexampleへtraceする。全fieldを無条件採用しない。

### Required Status Candidates

- accepted。
- rejected by selected Trust Definition。
- cryptographic observation failed。
- binding not applicable at evaluation time。
- revocation interpretation rejected。
- indeterminate due to missing trusted time／scope／evidence。
- unavailable source cut／Definition。
- complete with no applicable Attestation。

### Definition-as-Source

少なくとも一Trust Definitionを別EvaluationのSource graphとして検査する。unknown predicate／dependency、unsupported temporal axis、unresolved Binding refをFinding graphへ出すcandidateを比較する。特権的Meta flagまたはTrust専用Meta classを置かない。

### Predictions

- source Rootだけではlate evidenceまたはDefinition substitutionを検出できない。
- evaluation timeだけではknowledge cut substitutionを検出できない。
- boolean trustedだけではrejected、failed、indeterminate、unavailableを区別できない。
- pinned inputsからLocal／Peer insertion orderに依存しないsemantic Resultを生成できるfixtureを持つ。
- Trust Definition validationもdomain Trust evaluationと同じlogical Evaluation Record shapeを使える。

### Candidate Output Families

- Evaluation Record field matrix。
- Trust Result statuses。
- result graph edges。
- evidence／witness refs。
- replay differences by omitted input。
- Local／Peer semantic differences。
- Definition validation Findings。
- diagnostic non-leakage count。

### Negative Identities

- ambient current Trust Definition。
- ambient latest evidence cut。
- evaluation time／knowledge cut collapse。
- boolean trusted envelope。
- special Meta envelope for Trust Definition validation。
- diagnosticsへkey materialまたはsecret evidence bytesを複製する。

## 13. Cross-experiment Acceptance Requirements

将来のAcceptanceはfixture実装前に次を固定する。

1. 各relationのcolumn order、sort key、expected TSV。
2. E55のsame-time／different-cutとsame-cut／different-timeが実際に異なるResultを持つ。
3. old／new／malicious Bindingsがopaque IDsであり、label文字列順をqueryが使わない。
4. E56 re-signingでRoot／Publication refsが不変である。
5. E57 overlapに二Attestationsが実在する。
6. E58 prospective／compromise Definitionsが同じevidenceから異なるResultを作る。
7. E58 late evidenceのeffective timeとreceipt cutが異なる。
8. E59 same evidence／same cut／same timeでTrust Definitionだけが異なる。
9. E60各pin omissionが少なくとも一semantic differenceを作る。
10. Definition validation targetとunknown dependencyがsourceに実在する。
11. negative identityごとの固有marker。
12. secret sentinelがsourceに実在し、全Result／diagnostic outputsでleak 0。
13. `rowid`、unordered output、ambient wall clock、lexical latestを使用しない。
14. E51R uniform graph candidateとのshape差を明記し、Trust専用Core schemaを採用しない。

## 14. Self-red-team Questions

- timestamp fieldを追加しただけでtrusted timeを得たことにしていないか。
- evaluation timeとknowledge cutをlabel違いだけで実差分なく比較していないか。
- `verified` fixtureをreal cryptographic verificationと誇張していないか。
- new Bindingをsuccessorとsourceに直接書き、rotation continuityをtrue-by-constructionにしていないか。
- revocation retroactivityを一policyへhard-codeしていないか。
- late evidence到着順を意味上のtimeへすり替えていないか。
- Trust Definitionをglobal truthの別名にしていないか。
- personal Authority caseをDIDまたは従来Federationと混同していないか。
- rejectedとindeterminateを安全側という理由だけで同じResultへ潰していないか。
- old Binding／Attestation／Resultを削除してappend-only evidenceを壊していないか。
- Result graphがkey bytes、signature bytes、private recovery valueをdiagnosticへ漏らしていないか。
- Definition-as-Sourceだけ専用query schemaまたはMeta flagを要求していないか。
- Local／Peer equivalenceが同じSQLの二labelだけで過剰結論になっていないか。

## 15. Execution Sequence

```text
PLAN
  -> critical self-review
  -> append-only PLAN corrections
  -> Acceptance + expected TSV freeze
  -> per-E RED
  -> per-E GREEN
  -> per-E negative controls
  -> REFACTOR / false-green audit
  -> full regressions
  -> Japanese / English results
  -> Exit Audit
```

t-wada式TDDとして、Acceptance／expectedはsource fixture、evaluator、runnerより先にcommitする。RED、GREEN、negative、REFACTORはsquashしない。

## 16. Non-conclusions

- real cryptography、secure clock、certificate validation、HSM、PQC migration。
- protocol-specific OIDC、SAML、LDAP、VC、DID、mDL semantics。
- universal revocation policyまたはlegal non-repudiation。
- consensus、Byzantine trust、quorum、global ordering。
- production latency、availability、Spanner behavior。
- stable Definition DSL、surface syntax、primitive predicate set。
- Rust types、wire schema、ORM mapping。
- GC、retention、crypto shredding。

## 17. Completion Evidence for PLAN Stage

- 本PLANとcritical self-reviewがCS-MD MUST 0。
- PLAN correctionは旧記述を削除せず理由付きで追記する。
- fixture、expected TSV、evaluator、runnerを作成しない。
- 全既存regression status 0。
- public repository clean。
- PLANとreviewをprivate repositoryへcommit／pushし、local／remote `main`が一致する。

## 18. Correction 1 — Critical Review Disposition

初稿`a9d36fed`に対する[critical self-review](reviews/e55-e60-plan-self-review.md)の九指摘をAcceptance前に反映する。第4節の`observed_at/cut` shorthandと、各Eの曖昧な記述は次でsupersedeする。旧記述は初稿履歴として保持する。

### 18.1 Temporal Axes

```text
evaluation_time_binding
    問いの対象時点。valueだけでなくsource／authority refを持ち得る。

knowledge_cut_ref
    評価可能なEvidence Object集合を特定するopaque snapshot ref。
    time、sequence、lexical orderではない。

receipt_observation
    Evidenceをいつ／どのcutで観測したかという別Evidence。
    effective timeの代用ではない。

claimed_effective_time
    rotation／revocation sourceが主張する境界。
    Trust Definitionによる評価前はaccepted factではない。
```

E55はcut membershipを明示relationsから導出する。cut ID、receipt sequence、insert orderをsemantic timeとして比較しない。`evaluation_time_binding`のauthorityまたはrequired evidenceが不足するcaseを持ち、silent accept／rejectでなくindeterminate candidateと比較する。

### 18.2 Two Historical Questions

E55とE58は、同じ過去evaluation timeに対して次を別requestとして固定する。

```text
as-known-then
    当時のknowledge cutをpinしたEvaluation。

retrospective
    後のknowledge cutに含まれるEvidenceを使い、過去timeを再評価するEvaluation。
```

prior Resultは上書きしない。後知恵によるResultは新Evaluationとして追加し、双方へevaluation timeとknowledge cutを残す。これにより「当時の判断」と「現在のevidenceによる過去評価」を同じhistorical booleanへ潰さない。

### 18.3 Rotation Statement Is Also Evaluated Data

E57のK3／K4はraw successor edgeをcontinuity factとして読まない。RotationEvidenceをSourceにするEvaluationが少なくとも次をpinするcandidateを持つ。

```text
issuer_binding_ref
old_binding_ref
new_binding_ref
authority_scope_ref
trust_definition_ref
evaluation_time_binding
knowledge_cut_ref
verification_observation_ref
```

old Bindingが選択cut／time／Definitionで受理可能でないcase、scopeが異なるcase、storedだが未検証のRotationEvidenceをnegativeへ追加する。`RotationEvidence stored = continuity accepted`を禁止する。

### 18.4 Verification and Trust Disposition

E56、E58、E60は次を一booleanへ先に統合しない。

```text
verification outcome
binding temporal applicability
rotation/revocation interpretation
Trust Definition disposition
```

revoked Bindingに結び付くsignatureのVerificationObservationはhistorical evidenceとして保持できる。現在のTrust rejectionが過去の数学的verification resultを`failed`へrewriteしない。Acceptanceはこのcollapse mutantを固有negative identityにする。

### 18.5 Cross-Authority Evidence Must Be Evaluated

E59はcross-Authority relationの存在を受理結果として直接読まない。Attestation、presenter／issuer Binding、Authority scope、selected Trust Definition、knowledge cutを組み合わせてResultを導出する。raw cross-Authority edgeだけを追加して自動受理するmutantを要求する。

### 18.6 Result Shape Remains a Comparison

E60のstatus listはenum adoptionではなく、失ってはいけない観測差の一覧である。Acceptanceは少なくとも次を比較する。

```text
single status token
orthogonal Result edges
status + conditional evidence sections
```

Trust専用Core schema、Rust enum、wire envelopeを選ばない。E51Rと同じordinary Derived graphへ表現できるかを先に試す。

### 18.7 Evaluate versus RecordTrustObservation

E60に次の二operation candidateを追加する。

```text
EvaluateTrust(pinned inputs) -> ephemeral or persistable Result graph

RecordTrustObservation(
    result_ref,
    state_transition_ref,
    evidence_refs
) -> immutable decision evidence
```

ordinary readごとのRepository writeは要求しない。一方、Trust ResultをPublication rejection、Head acceptance、rotation continuity acceptance等のstate transitionへ使用するcaseでは、使用Resultとpinned evidenceを保存するcandidateを比較する。保存済みObservationは後の再評価で上書きしない。

### 18.8 Local／Peer Independence

E60のLocal／Peer comparisonは別SQLite filesまたは少なくとも独立source scriptsと逆delivery orderを使う。共通expectedからsemantic symmetric differenceを比較する。同じSQL implementationを再利用してよいが、二executor labelだけを複製するtestは不可とする。独立codebase equivalenceは非結論のままである。

### 18.9 Additional Acceptance Requirements

第13節へ次を追加する。

15. as-known-thenとretrospectiveが同じevaluation time、異なるknowledge cutsを持つ。
16. knowledge cut IDを時間またはsequenceとして比較しない。
17. evaluation time bindingのauthority不足caseがsourceに実在する。
18. RotationEvidence issuer Bindingが不受理となるnegative sourceを持つ。
19. Verification successとTrust rejectionが同時に存在するcaseを持つ。
20. cross-Authority raw edgeだけでは受理されない。
21. state transitionが参照するrecorded Trust Observationと、writeを伴わないordinary readを並置する。
22. Local／Peer sourceを物理的に分け、delivery order差をassertする。

## References

- [Distributed Identity Authority、Publication、View](../docs/distributed-identity-authority-publication-and-view.ja.md)
- [E41–E47 Results](RESULTS-E41-E47.md)
- [E48–E54 Results](RESULTS-E48-E54.md)
- [E51R Definition Graph Results](RESULTS-E51R.md)
- [E53 Pinned Replay Acceptance](ACCEPTANCE-E48-E54.md)
- [Pair／Tuple and GC-free Epoch Conclusion](../docs/pair-tuple-gc-free-epoch-conclusion.ja.md)
- [E55–E60 Critical Self Review](reviews/e55-e60-plan-self-review.md)
