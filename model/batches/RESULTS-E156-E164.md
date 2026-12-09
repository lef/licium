---
Type: RESULT
Updated: 2026-08-11T00:00:00+09:00
Status: draft
Tags: licium, result, semantics, semver, list, context, delegation, archive, e156, e164
Description: E156–E164 public-candidate semanticsの実装結果と、未完了gateおよびclaim boundaryの記録。
---

# E156–E164 Results

## 判定

有限fixturesの範囲では、Evaluation Semanticsのexact binding、Identity用途のList判断、
Context依存選択、delegation、Definition evolution、SQLite／flat-file間のportable parity、
multi-Head、protocol-neutral Evidence、detached archive replayを一つの実行可能なcapstoneへ
接続できた。

CS-MD、Contextus binding、Exit Auditは完了したが、本書作成時点ではindependent final implementation
reviewが未完了である。したがって、Acceptance 68の`0.0.1`
public-candidate eligibilityはまだ確定していない。GREENな実装結果はpublic siblingへのcopy、
commit、push、またはtagをauthorizeしない。

## E156 — exact version binding

正常caseはSemantics family、exact version、immutable Semantics Object、Definition、Receipt、
validator revision、output shape、capabilitiesが一致するときだけeligibleになった。ambient
`latest`、version-only、object-only、wrong Receipt、same-version／different-bytes collision、
wrong Definition／Semantics／validator／shape／capabilitiesは別のtyped statusで拒否された。
SemVer textだけをcontent identityまたはhistorical integrityには使っていない。

## E157 — List decision

九つのIdentity pressure classesを、unordered multi-value、typed sequence、sequence graphの三表現で、
semantic order、duplicate multiplicity、occurrence identity、element provenance、concurrent divergence、
historical replayについて比較した。

normal evaluatorではsequence graphだけが九case全てのrequired observationsを保持し、human nameと
protocol arrayへ不要なsemantic orderを発明しなかった。このbounded resultに基づき、native Listは
`not-adopted`、sequence graphは`allowed`となった。これはKV／Pairのphysical encoding、canonical
encoding、distributed sequence merge ruleを決めない。MV11で一caseのoccurrence identityとprovenanceを
失わせると、sequence graphは8／9となり、typed Listを自動採用せずgateが`blocked`になった。

## E158 — safe fragmentとdiagnostic

selection、projection、composition、set union、stratified difference、typed predicate、finite monotone
positive fixed pointは、E159–E163のpositive caseと、削除した場合に失うexact observationへ結び付いた。
七primitiveをactual evaluator上で一つずつ削除し、対応するView、delegation、HeadSetのwitness lossを
全件観測した。
`emit_diagnostic`は同じmissing-Context inputについてFinding reason、witness、provenance、portable Result
relationsをResult envelopeだけで保持できたため、relation primitiveとしては採用しなかった。

これはsurface languageや任意のuser Definition全体の安全性を証明する結果ではない。確認したのは、
凍結したfinite fragmentとwitness relationに対するbounded retention decisionである。active-domain、
input-order independence、negative-cycle rejection、resource-limit時のpartial semantic relation不在は、
exact Git-object inventoryが不変なE125–E139のaccepted evidenceを継承した。さらにbounded resource
publication controlでは、complete caseがsemantic relations、Prepared artifact、Receiptをpublishする一方、
overflow caseはtyped `RESOURCE_LIMIT`と各publication count 0だけを返した。これはproduction resource policy
または一般的lifecycle安全性を主張しない。

## E159 — Context-dependent Identity

同じEntity `lef`について、employee、father、SOC operatorのexplicit Context bindingsから異なるIdentity
relationsを選択できた。purposeまたはaudienceのnear-missとmissing Contextはtyped rejectionとなり、
ambient Contextへfallbackしなかった。SOC Viewを含むnormal outputにはnon-selected
`SECRET-E159`が現れなかった。

ContextはEntity、tenant、Authority Domainのaliasではなく、purpose、relationship、acting role、audience、
evaluation instantを明示した選択inputとして扱った。

## E160 — delegationとdomain selection

Human、LLM Agent、workload、two-hop chainを同じordinary relation machineryで評価した。pinned instantに
おけるscope、audience、acting role、validity interval、retraction、parent chain、Authority Domainが一致した
caseだけがdelegated relationを返した。ambient clockは読んでいない。

co-residentな`corp`、`personal`、`external` dataからexplicit requestで選ばれた二domainだけを出力し、
同値literal `Lef`を理由にEntityやprovenanceをdomain越しに混合しなかった。これはauthorizationの
permit／deny、legal agency、Trust correctness、managed multi-tenant isolationの証明ではない。

## E161 — evolutionとportable backends

unknown Definition revisionはStoredのまま残し、understood validatorがない間はValidated、Prepared、Resultへ
昇格しなかった。later validatorによる新しいaccepted Receiptを追加した後もold Receiptを保持し、v1 historical
Receiptとv2 current Receiptを別のexact bindingとして再評価できた。

POSIX／awk executorとSQLite executorはexpectedをruntimeで読まず、E156およびE158–E162の十portable
relationsを独立に導出した。normal outputはfrozen expectedとbyte一致し、両executor間でもbyte一致した。
flat-file→SQLiteでは凍結cutをSQLite evaluatorへ実importし、SQLite→flat-fileでは17 fixtureをSQLite BLOBへ
格納してfresh treeへbyte-exact exportした後、そのtreeだけをPOSIX evaluatorへ入力した。両方向の五portable
Result／diagnostics／provenance relationはbyte-identicalだった。
比較対象はheader、columns、escaping、`LC_ALL=C` sortを固定したportable artifactsであり、Core Objectの
canonical bytesまたはwire formatではない。

## E162 — multi-Headとprotocol-neutral Evidence

merge前は`root-left`と`root-right`を同時に保持し、ambient winnerを選ばなかった。explicit `root-merge`だけが
HeadSetを一件へ収束させた。

actual OIDCとM2Mから得た二つのEvidence occurrencesは、explicit mappingによって同じ
`lef / authenticated-as / lef` semantic associationへ到達した一方、occurrenceとprovenanceは各二件として
分離して保持された。Core portable relation中のprotocol vocabulary観測は0だった。これはOIDC／M2Mの
protocol bytes、signature、crypto、Trust判断をCore意味論へ取り込むものではない。

## E163 — detached archive replay

Root、Definition、Context、Semantics、Receipt closure、Evidenceを含む完全なfixture closureをarchiveへ分離し、
fresh locationでhistorical Identity View、delegation relations、diagnostics、provenanceをbyte-identicalに再生できた。
restore後もCurrentとHeadSetは`root-current`のままだった。wrong archiveは
`ARCHIVE_CLOSURE_MISMATCH`、missing historical inputは`HISTORICAL_INPUT_MISSING`となり、current stateで代替
しなかった。fixture hash observationをcanonical encodingまたはcryptographic Trustとはみなしていない。

## E164 — falsificationとliving impact

11 mutationsは各normal positive preconditionを先に確認し、actual decision siteを変更して得た指定illegal
observationをdetectorが読んだ。対象はContext secret leakage、delegation scope omission、retracted delegation
inclusion、cross-domain leakage、ambient latest、wrong Receipt reuse、backend drift、ambient Head winner、
restore publication、missing-history substitution、occurrence／provenance collapseである。11件全てがfrozen markerへ
byte一致した。mutation名、case ID、generic nonzero、aggregate `cmp`だけをkill evidenceにはしていない。

living-test inventoryは既存14 referencesを保持し、新capstoneを一件追加した。明示したbounded dependency rootsを
Git objectから全leaf pathへ展開した2,884-row inventoryをprior/currentでbyte比較し、既存14 suiteを`INHERIT`、
public-candidate capstoneだけを`RUN`とした。これはshell call graphの自動推論ではなく、宣言root内を完全列挙する
保守的なclosure modelである。unchangedな二つの
extended-heavy leafを含め、heavy run数は0だった。

## 実行証拠

- normal component: POSIX／SQLiteの共有十relation、E157 matrix／decision、E161 portabilityがfrozen expectedへ一致;
- archive: complete replay、wrong archive、missing historical inputの三caseがfrozen expectedへ一致;
- mutations: `E164_MUTATIONS_VALID mutations=11`;
- quick: `E156_E164_QUICK_VALID`;
- living inventory: existing references 14、capstone 1;
- impact: inherited suites 14、new capstone run 1、inherited path rows 2,884、heavy runs 0;
- static: pinned dev-sh profile、ShellCheck、yash／dash／BusyBox sh syntax、各shellのShellSpec 5 examplesがGREEN;
- actual OIDC Authorization Code + PKCEおよびM2M Evidence integration:
  `E118_E124_VERIFY_VALID`、`E162_ACTUAL_PROTOCOL_CAPSTONE_VALID`、`E156_E164_INTEGRATION_VALID`、
  resource-guard SID `3052868`、remaining 0。

上のintegrationはheavy testではない。heavy evidenceは変更されていないexact closureと過去のevidence bindingを
検証して継承し、今回再実行していない。

## 実装中に保持した訂正

初期実装がcode内のcase label推測を必要としたため、最初のGREENより前にE158 deletion observation、E159
Context-selection binding、E160 selected-domain request、E161 case／Receipt／Definition bindingをfixture authorityへ
追加した。portable expected rowsは変更していない。

SQLite report helperがpipeline末尾の`sort` statusだけを見てSQL errorを空bodyとして通せるfalse-GREEN経路も、
SQL完了後にだけsort／publishする二段階へ訂正した。これらの旧状態と訂正はTDD ledgerとjj historyに残っている。

## Claim boundary

この結果が支持するのは、凍結したfinite fixturesと使用したtool boundaryにおいて、exact Semantics bindingから
Context／Delegation／Evidence／replayまでのportableな因果経路を構成し、SQLiteとPOSIX実装で再現し、指定した
11 decision faultsを観測できることに限られる。

支持しないもの:

- production readiness、durability、performance、capacity、GC／retention、DoS resistance;
- arbitrary topology、unbounded liveness、consensus、Byzantine behavior;
- cryptographic integrity、signature correctness、authenticated producer、Trust Framework;
- managed multi-tenant security、final authorization、legal agency;
- Rust type implementation、Spanner、stable API、surface language、formal proof;
- `Licium 0.0.1`のrelease、public candidate eligibility、publication authorization。

## 未完了gate

- independent final implementation review: pending;
- CS-MD: 9 files、0 MUST／40 SHOULDでGREEN;
- Contextus: `binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/`でGREEN;
- Exit Audit、version manifest、claim-to-evidence map: present。final review判定待ち。

これらが閉じても、public sibling preparation、public `main` push、annotated `v0.0.1` tagには、それぞれ既存promotion
state machineに従うhuman reviewと明示authorizationが別途必要である。

## Final-review correction implementationのcurrent update

このsectionは上の実行履歴を削除せず、final reviewで指摘されたA19、A44、A59および
MV09–MV11の因果経路を訂正した現行working treeのstatusを記録する。現行artifact setに対する
final aggregate、static、CS-MD、Contextus、independent final reviewはまだ完了していないため、
public-candidate eligibilityは引き続き確定しない。

### Resource failure時のactual artifact publication

POSIXとSQLite evaluatorはresource decision後のprivate staging directoryへResult、Prepared、Receipt、
typed statusのactual filesを生成し、case directory単位でpublishする。complete caseではResult 8 rows、
Prepared 1、Receipt 1を観測し、overflow caseでは`RESOURCE_LIMIT` statusだけが存在し、Result、Prepared、
Receipt filesは存在しない。verifierは両executorのartifact bytesも比較し、SQLite reportへ注入したfailureが
partial reportをpublishしないことも確認する。

```text
E158_RESOURCE_PUBLICATION_VALID complete=3 overflow=0 executors=2
```

これは二つのfinite casesとfilesystem staging modelに限定され、production transaction、capacity、DoS、
任意のlifecycle failureに対する一般的atomicityを支持しない。

### A41の限定

flat-file→SQLite方向はTSV rowsをfresh SQLite evaluator tablesへimportする。一方、SQLite→flat-file方向は
17 fixture filesのexact bytesをSQLite BLOB storeでtransportし、fresh flat-file treeへexportした後に
POSIX evaluatorが読む。この後者はSQLite relational schemaから論理rowsをexportする証拠ではなく、
SQLite backend state、relational migration、canonical storage format、一般backend portabilityも支持しない。

### A44とMV09–MV11

actual OIDC／M2M mapping observationは、同じsemantic association 1へ収束しながらproducer identities 2、
binding refs 2、occurrences 2、provenance refs 2を分離し、Core fields中のprotocol vocabulary 0を返す。
adapter decisionでproducerまたはbindingだけをcollapseする二controlは、actual mapping observationの
対応count 1から検出され、association／occurrence／provenance／protocol boundaryは不変である。

MV09はactual restore stateとpublication artifactを`root-merge`へのimplicit publicationへ変更する。
MV10はmissing historical inputを`root-current`へ代替してactual POSIX Identity Viewを生成する。
MV11はactual sequence-graph projectionを二occurrences／二provenanceから一件／一件へcollapseし、そこから
matrix 8／9とblocked decisionを導出する。既存11 mutation marker relationは不変である。

```text
E162_CONNECTED_MAPPING_VALID semantic_associations=1 producers=2 bindings=2 occurrences=2 provenance=2 protocol_vocabulary=0
E162_CONNECTED_MAPPING_CONTROLS_VALID controls=2
E164_MUTATIONS_VALID mutations=11
```

### A59とcurrent runtime boundary

base-to-current Git diffの各pathをcapstone executable closureまたはgovernance evidenceへ写す87-row
changed-path expected reportとfail-closed verifierを追加した。ただしA44、MV09–MV11、resource artifact、
本sectionを含む現行working treeはまだfinal exact commitではない。したがって87 rowsは準備中のsnapshotであり、
final exact commitに対するpath set再生成、exact marker、impact aggregateは`PENDING`である。

既知のguarded evidenceは次のように分ける。

- `sid=3134500 remaining=0`: resource-boundary commit後、現行final-review corrections前のfull integration;
- `sid=3190340 remaining=0`: fresh actual OIDC／M2MからA44 mapping controlsとE162 evaluatorまでのtargeted path;
- 現行全correctionsを含むfinal integration aggregate: `PENDING`;
- 現行全filesに対するstatic、exact manifest、CS-MD、Contextus binding: `PENDING`。

したがって、Results、Exit Audit、claim mapは現行実装境界へ更新されたが、final review acceptance、
public-candidate eligibility、public preparation、push、tag、releaseはいずれも主張またはauthorizeしない。

## Exact current closure evidence (`a9e63576`)

上のpending記録と旧SIDは実行履歴として保持する。exact commit `a9e63576`に対する現行の権威ある
再実行では、quick、changed-path／closure、static、CS-MD、Contextus、full integrationが全てGREENとなった。

```text
E156_E164_QUICK_VALID
E164_CHANGED_PATHS_VALID rows=94
E164_IMPACT_CLOSURE_VALID
E156_E164_MANIFEST_VALID files=83
yash examples=6 failures=0
dash examples=6 failures=0
busybox examples=6 failures=0
E156_E164_STATIC_VALID
CS_MD_STATUS=0 MUST=0 SHOULD=40 FILES=10
contextus-binding-check: ok: binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/
E162_CONNECTED_MAPPING_VALID semantic_associations=1 producers=2 bindings=2 occurrences=2 provenance=2 protocol_vocabulary=0
E162_CONNECTED_MAPPING_CONTROLS_VALID controls=2
E162_ACTUAL_PROTOCOL_CAPSTONE_VALID evidence_occurrences=2 protocol_vocabulary=0
E156_E164_INTEGRATION_VALID
E140_RESOURCE_GUARD_VALID sid=3291954 remaining=0
```

integrationはstatus 0で終了し、A44のconnected mapping／二collapse controlsとE162 actual capstoneを含む。
これにより、上で`PENDING`としていたfinal aggregate、exact changed paths、static、CS-MD、Contextusの
current rerunはsupersedeされた。SID `3134500`と`3190340`はそれぞれ当時のfull／targeted evidenceとして
履歴に残るが、現行aggregateのauthorityはSID `3291954`、remaining 0である。

ただしcorrection後exact commitに対するindependent final implementation reviewはまだpendingである。
したがって`ACCEPTED`、public-candidate eligibility、public preparation、push、tag、releaseは主張または
authorizeしない。

## Final independent review binding (`326afd82`)

独立reviewerはexact commit `326afd82e630f6908eb89cfecb12f8b51f687272`をread-onlyで再検査し、
最終判定を`ACCEPTED`とした。初回reviewのH1–H4、M1–M3、D1／D2は全てresolvedであり、
Acceptance 1–67およびC01–C08は、文書化された有限fixture、tool、non-production境界内でGREENである。
したがってAcceptance 68のsemantic public-candidate eligibility条件は成立した。

この判定は0.0.1がinitial candidateであることを変えず、released、stable specification、production-ready、
一般backend portability、production resource policyを意味しない。Acceptance 69–70の非主張境界も維持する。
Acceptance 71のpublic sibling preparationは未実施で、Acceptance 72のpublic `main` push、annotated tag、
releaseはいずれも別の明示authorizationが必要であり、本結果はそれらをauthorizeしない。

## References

- [Plan](PLAN-E156-E164.md)
- [Acceptance](ACCEPTANCE-E156-E164.md)
- [TDD Ledger](TDD-E156-E164.md)
- [Semantic Versioning Policy](../docs/semantic-versioning-policy.ja.md)
- [English Results](RESULTS-E156-E164.en.md)
