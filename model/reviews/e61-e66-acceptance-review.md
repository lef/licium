---
Type: REVIEW
Updated: 2026-07-17T19:54:23+09:00
Status: completed
Tags: licium, model, acceptance, review, e61, e66, evaluation-kernel
Description: fixture未実装状態のE61–E66 Acceptanceと35 expected relationsに対するcritical review。
---

# E61–E66 Acceptance Review

## Structural Verification

35 expected TSV files確認済み。

- 全files非空。
- 全filesのrow内column数が一致（column-consistent）。
- 全filesが`LC_ALL=C sort -c`を通過。
- 重複rowなし。
- Acceptance文書の relation count（35 relations / 28 negatives）と実ファイル数が一致。

## Findings

```
E66 / high / expected-linkage-completeness.tsvが全transitionでcomplete=yesのみ
consequence:
linkage-completeness.tsvは二行あり、両方とも result_link_count=1、
observation_link_count=1、complete=yesである。しかしE66のfixture shapeには
stale precondition（effect-stale）、incomplete Result（effect-incomplete）、
retry（effect-retry）というtransitionが成立しないcasesがある。
effect-attempts.tsvではこれらをstale-expected、rejected、idempotent-retry
として記録するが、linkage-completeness.tsvにはtransition-head-1と
transition-reject-1しかない。
transitionが成立しなかったcaseでlinkage-completenessをどう扱うかが
不明確。「transitionがないからlinkage検証不要」は妥当だが、その場合
linkage-completeness.tsvの存在意義は「transitionが成立した場合のみ
Result-Observation linkageが完全であること」に限定され、不完全な
linkageを検出する力が弱い。
minimal correction:
linkage-completeness.tsvに、effect-stale／effect-incomplete／effect-retry
について transition_ref="-"、result_link_count=0、observation_link_count=0、
complete="not-applicable" 等のrowを追加するか、あるいはeffect-attempts.tsv
とlinkage-completeness.tsvの対応関係（成功transitionだけがlinkage検証対象）
をAcceptance Claim Boundaryに明記する。
```

```
E63 / medium / expected-dependency-walk.tsvのdiamond行が同一三列で重複
consequence:
dependency-walk.tsvにはdefinition-diamond/definition-shared/1/okと
definition-diamond/definition-shared/1/ok-sharedの二行がある。
最初の三列（definition_ref、dependency_ref、depth）が同一で、
path_statusだけがok/ok-sharedと異なる。
PLANのprediction「diamondのshared dependencyは意味上二重適用を
要求しない」を検証するために、shared dependencyが二回到達されるが
適用は一回であることを示す意図と推定される。しかし、dependency walkに
同じdependencyが二行出現することは、application_countとの役割分担が
不明確になる。shared-application-counts.tsvのapplication_count=1が
「一回適用」の主たるevidenceであり、dependency-walkの二行は到達経路の
記録であるべきだが、そのsemantic distinctionが列名や値から読み取りにくい。
minimal correction:
dependency-walkの二行の意図をAcceptance本文に「diamond graphでは
shared dependencyに二つの到達経路から到達するが、path_statusを
ok/ok-sharedで区別し、application countは別relationで検証する」と
明記する。あるいはpath列（parent_ref等）を追加して経路を区別する。
```

```
E64 / medium / expected-role-candidate-comparison.tsvが設計winnerを事前埋め込み
consequence:
role-candidate-comparison.tsvは次の四行を持つ:
  1 / no / collision-and-observation-loss
  2 / yes / -
  3 / yes / optional-result-reference
  4 / no / unneeded-continuation-identity
候補1（one-role）はno、候補2（two-role）はyes、候補3（three-role）は
yes（ただしresult-referenceはoptional）、候補4はno。
これはPLAN E64のKISS Decision Rule「operationを持たないroleを採用候補から
外す」に従った判定だが、fixtureを実装する前にsupported/unsupportedを
固定している。E64のquestionは「最小集合は何か」であり、fixture実行の
結果として判定されるべきである。candidate 2がsupportedであることは
fixture実行前の予測であり、expected outputに結論を先取りしている。
特にcandidate 4 (Change-ID型) のunsupported理由"unneeded-continuation-
identity"は、PLANのprediction L274「fixtureが要求しない限り棄却する」
と整合するが、expectedに棄却結果を埋め込むことでfalse-greenリスクがある。
minimal correction:
role-candidate-comparison.tsvのsupported/unsupported_reason列は
「predicted disposition」として扱い、Acceptance Claim Boundaryに
「fixture実行がこの予測と異なる結果を出した場合、expectedではなく
実験設計を再検討する」と明記する。あるいはこのrelationをcompletion
evidence（fixture実行後に埋める）に移し、Acceptance時点では空にする。
```

```
E61 / medium / expected-resolved-closure.tsvにr-missingのclosure行がない
consequence:
resolved-closure.tsvにはr-complete-cut-a（2行）、r-complete-cut-b（2行）、
r-empty（1行）のclosure entriesがあるが、r-missingのentriesがない。
closure-completeness.tsvではr-missingはunavailable/missing_count=1と
記録される。
「missingの場合はclosureが解決できないので行がない」は論理的に正しいが、
empty-missing-results.tsvの"missing/absent/unavailable/0"との整合性から、
resolved-closure.tsvにもr-missing行が存在しないことの意味が二通りある:
(a) 解決を試みたが依存先がなく空だった（complete-empty的）
(b) 解決自体が不可能だった（unavailable）
resolved-closureに行がないことと、explicit-emptyで行がないことの区別が、
このrelation単独では判定できない。
minimal correction:
Acceptance本文のE61 Source RequirementsまたはClaim Boundaryに、
「missing Binding graphの場合、resolved-closure.tsvにはrowを出力しない。
unavailableはclosure-completeness.tsvのstatusで判定する」と明記する。
```

```
E66 / medium / expected-evaluation-side-effects.tsvが二casesのみで不十分
consequence:
evaluation-side-effects.tsvにはevaluation-ordinary-read（0/0/0）と
evaluation-persisted-for-effect（0/1/0）の二行しかない。
E66のfixture shapeにはephemeral ordinary read、Head acceptance、
Publication rejection、stale precondition、retry、unavailable/incomplete
Resultの六casesがある。evaluation-side-effects.tsvは二casesだけで
六fixturesを網羅していない。
特に、effect適用前のevaluationが"persisted-for-effect"として
result_write_count=1を記録するが、stale preconditionやincomplete Result
のcasesでevaluationがResultをpersistするかどうかが記録されない。
minimal correction:
evaluation-side-effects.tsvに、effect-stale、effect-incomplete、
effect-retryに対応するevaluationのside-effect行を追加する。
あるいは「evaluationのside-effectはevaluation段階のみを対象とし、
effect application段階はeffect-attempts.tsvで記録する」という
scope分離をAcceptance本文に明記する。
```

```
E65 / low / expected-secret-leak-counts.tsvのsecret_kindが一件のみ
consequence:
E65のsecret-leak-counts.tsvは"cached-private-value 0"の一行のみである。
E61のsecret-leak-counts.tsvも"closure-external-secret 0"の一行のみである。
non-vacuity assertionはShared Acceptance Strategy L389で要求されるが、
sentinel一件だけではnon-vacuityの検証力が限定的である。
E55-E60では三sentinel（key material、signature bytes、private Identity value）
を使っていた。E61/E65が一sentinelで十分かどうかはfixture設計次第だが、
先行実験より粒度が粗い。
minimal correction:
non-vacuity assertionがsource内にsentinelが実在しclosureまたはcache内に
到達することを確認するなら、一sentinelでも十分である。ただしAcceptance
本文にsource non-vacuity assertionがsecret sentinelの実在を含むことを
明示する（現状はL389で一般的に要求されるのみ）。
```

```
E62 / low / expected-capability-observations.tsvにunsupported primitiveの行がない
consequence:
capability-observations.tsvには executor-local/peer × select-edge/set-union の
四行があり、全てimplemented。trusted-clockのobservation行がない。
definition-requirements.tsvにはtrusted-clockが存在し、requirement-resolution.tsv
ではunsupportedと記録される。
capability-observations.tsvは「executorが観測した能力」を記録するため、
observeできなかった能力の行がないことは論理的に正しい。しかし、
「trusted-clockは観測されなかった」という否定的事実がrelationに現れない
ため、requirement-resolution.tsvとの突き合わせでしか確認できない。
minimal correction:
observation as-is。resolved（requirement-resolution.tsv）で十分判定可能。
ただしnegative E62-N1（unsupportedをno-opにする）のmutantが、
capability-observations.tsvにtrusted-clock/implementedを追加して
false-greenにならないことを確認すべきである。この確認はfixture実装時に
negative identity marker検出で行えるため、Acceptance修正は不要。
```

```
E64 / low / expected-identity-role-matrix.tsvのresult-referenceがconditional
consequence:
identity-role-matrix.tsvの三行目はresult-reference/decision-observation/
conditionalである。PLANのCandidate Logical Shape Section 3でresult_graph_ref
に`?`が付いており、E64で比較する未決事項とされている。
conditionalという値はAcceptance時点での未決を反映しているが、
expectedに"conditional"を置くと、fixture実行がyes/noのどちらを出しても
mismatchにならない。expectedとしてconditionalが許容されるなら、この行は
何もfalsifyしない。
minimal correction:
conditionalの判定条件をAcceptance本文に明記する。「Decision Observation
linkageのfixtureが成立した場合（E66でyes）、persistence_required=yesに
変わる」等の条件付き解釈をClaim Boundaryに記録する。あるいはE64の
expected時点ではconditionalを許容し、E66完了後にExpected Correction
として確定する手順を明記する。
```

---

## Check 1: relation schemasとrowsは各PLAN predictionを判定できるか

判定可能。各predictionとrelationの対応:

- E61 prediction「direct pinsだけではtransitive差を区別不能」→ resolved-closure.tsvのcut-a/cut-bで異なるdependency_refが出現。
- E61 prediction「missingとemptyの区別」→ empty-missing-results.tsvが2行で区別。
- E61 prediction「secret非漏洩」→ secret-leak-counts.tsvがleak_count=0。
- E62 prediction「unsupported=unavailable Finding」→ definition-results.tsvとrequirement-resolution.tsv。
- E62 prediction「data claimだけでは物理実装不可」→ physical-description-separation.tsv。
- E62 prediction「Semantics mismatch」→ definition-wrong-semanticsのrequirement-resolution行。
- E63 prediction「cycle/missing/limitは別Findings」→ bounded-findings.tsvの三行がfinding_kindで区別。
- E63 prediction「diamondは二重適用しない」→ shared-application-counts.tsvのcount=1。
- E64 prediction「duplicate idempotent / collision rejected」→ duplicate-collision.tsv。
- E64 prediction「Change-ID不要」→ role-candidate-comparison.tsvのcandidate 4。
- E65 prediction「full/cache/peer一致」→ result-differences.tsvの差分0行。
- E65 prediction「stale cache miss」→ stale-key-counterexamples.tsvのfalse_hit_count=1。
- E66 prediction「ordinary readはside-effect 0」→ evaluation-side-effects.tsvの0/0/0行。
- E66 prediction「staleはstateもObservationも変更しない」→ effect-attempts.tsvのstale-expected行。

## Check 2: expected自体に結論を埋めただけのfalse-green、constant-output可能性

E64 role-candidate-comparison.tsvに設計winner先取りの懸念あり（上記medium finding参照）。

他のrelationsについては、constant-output（全行同じ値）のリスクを確認:
- E61 closure-completeness.tsvはstatus列がcomplete/unavailableで非constant。
- E61 cut-results.tsvはstatus列がcomplete/complete-empty/unavailableで三値。
- E62 definition-results.tsvはcomplete/unavailableで非constant。
- E63 dependency-dispositions.tsvはcomplete/invalid/incompleteで三値。
- E65 result-differences.tsvはsemantic_difference_count=0/1で非constant。
- E66 effect-attempts.tsvはapplied/rejected/idempotent-retry/stale-expectedで四値。

全体として、false-green以外のリスクは低い。

## Check 3: negative identitiesはAccepted relationと同じshapeでmeaningful mismatchを作れるか

28 negative identitiesのうち、各markerは対応するrelationの一列以上を変異させることで検出可能:
- E61-N3 (missing=empty) → empty-missing-results.tsvのbinding_state/result_statusが変わる。
- E62-N5 (declaration adds handler) → fixed-handler-inventory.tsvに偽行が出現、physical-description-separation.tsvのdispositionが変わる。
- E63-N2 (diamond double apply) → shared-application-counts.tsvのcount=2になる。
- E64-N5 (Change-ID必須化) → role-candidate-comparison.tsvのcandidate 4がsupported化。
- E66-N2 (split transition/observation) → linkage-completeness.tsvのcomplete=noになる。

同じrelation schemaでmeaningful mismatchを作れる構造になっている。

## Check 4: non-vacuosity

- E61 secret sentinel: source non-vacuity assertionがsecret実在を確認すれば非空。
- E62 physical handler: fixed-handler-inventory.tsvが二行あり、harness assertionで検証可能。
- E63 semantic limit: bounded-findings.tsvにsemantic-limit-exhaustedが一行あり非空。
- E64 minimal roles: occurrence-ledger.tsvが四deliveriesで四dispositionsを持つ。
- E65 cache/peer: executor-inputs.tsvが六executionsで全modeを網羅。peer-equivalence.tsvがsymmetric_difference_count=0で三relations。
- E66 linkage: decision-observation-edges.tsvが六edgesで二observations。

## Check 5: missing/empty/complete-empty/unavailable/invalid/incomplete区別

- missing vs empty: E61 empty-missing-results.tsvが区別。
- complete-empty: E61 cut-results.tsvのr-emptyがstatus=complete-empty。
- unavailable: E61 closure-completeness.tsvのr-missing、E62 definition-results.tsvのunavailable。
- invalid: E63 dependency-dispositions.tsvのdefinition-cycle/definition-missing。
- incomplete: E63 dependency-dispositions.tsvのdefinition-limit。

六状態がrelationsに分散して出現し、混同されていない。

## Check 6: sorted/duplicate/column/evidence

全35 filesはsort -c通過、重複なし、column-consistent。上記structural verificationで確認済み。

## Check 7: implementation前に訂正すべき過剰な設計winner

E64 role-candidate-comparison.tsv（上記finding参照）のみ。他は予測レベルのexpectedであり、fixture実行で反証可能。

---

## 総合判定: 修正後妥当

E66 linkage-completeness.tsvの非transition caseの扱い明示（high）、E63 diamond walk行の意図明記、E64 role-candidate-comparison.tsvの設計winner先取り防止、E61 resolved-closureのmissing case説明、E66 evaluation-side-effects.tsvの網羅性について対応すれば妥当である。いずれもrelation schema変更ではなく、Acceptance本文への明記またはrow追加で対処可能である。

---

## 既存ファイルの変更

本reviewはread-only reviewとして実施した。ACCEPTANCE-E61-E66.md、PLAN-E61-E66.md、35 expected TSVファイル、およびその他の既存ファイルを一切変更していない。
