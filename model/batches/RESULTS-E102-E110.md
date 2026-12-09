---
Type: RESULT
Updated: 2026-08-09T00:00+09:00
Status: confirmed
Tags: licium, experiment, oidc, federation, topology, evidence
Description: E102–E110のsix-component actual OIDC topologies、pinned Evidence evaluation、cycle controlsの詳細結果。
---

# E102–E110 Detailed Results

## Executed Result

`oidc-provider` 9.11.1と`openid-client` 6.8.4を使い、別々のloopback HTTP serverとして
六componentを構成した。Chain `A→B→C→D→E→RP`は五つのactual Authorization Code + S256
PKCE legsを完了した。StarはA1–A4の四routeを明示選択し、3+3はORと二つの独立rootを要求する
AND、2+4は二legと四legの非対称経路を完了した。

全brokerはToken発行前に同じPOSIX evaluatorを呼んだ。20 requestsはすべて12 fieldsで、Root、
Definition、Profile、Trust revision、input assurance、parent refs、root refs、producer authority、
evidence subject、join modeを渡した。evaluatorはexact pinsとassurance non-escalationを検査し、
broker自身のsubjectとassuranceを返した。

## Topology Findings

- Chainは六components、五protocol legs、AからEまで五つの異なるissuer-owned subjectsを持った。
- EのEvidenceから四parent linksでAのroot Evidenceまで辿れた。
- Starの四upstreamsはambient selectionやfirst-success raceではなくscenarioの明示routeで選ばれた。
- 3+3 ORは選択branchを受理し、ANDは異なる二rootを受理した。同一root refを二経路へ置いた
  negativeは`insufficient-independent-evidence`で拒否された。
- 2+4の短経路と長経路はどちらも明示mappingの`aal1`になり、path lengthはassuranceを昇格
  しなかった。

protocol token、state、nonce、cookie、redirect、PKCE verifierはsemantic evaluator requestへ
入らず、upstream Tokenはdownstream Tokenへcopyされなかった。semantic artifactsに
`forbidden-secret`またはtoken／protocol artifact名がないことをassertした。二fresh runsの
scenario、Evidence、evaluator request、routing observationはbyte-identicalだった。

## Cycle Controls

self-loop、2-node、3-nodeのstatic graphをacyclic validatorが拒否した。runtime route guardは
repeated issuerと五hopを超えるrouteを有限failureにした。ただしruntime negativeは同じrunner内の
guardを直接実行したもので、悪意あるactual broker同士にredirect loopを発生させた試験ではない。

## Supported Conclusions

- RP+OP broker primitiveは六componentの異なるEvidence graph shapesへdata-drivenに展開できる。
- protocol処理とpinned Repository evaluationを全actual broker hopで接続できる。
- parent／root ancestry、explicit branch selection、independent-root AND、assurance non-escalationを
  protocol-neutral Evidence境界で評価できる。
- 六component化そのものはLicium CoreへOIDC型を導入する理由にならない。

## Non-conclusions and Model Handoff

全serverは一つのNode process、in-memory adapter、development keysを使う。parallel branchは
Evidence graph上の並列であり、browserはbranchを順次取得する。OpenID Federation、dynamic
registration、logout、real network、HA、performance、production securityは検証していない。

Evidence registryはprocess-localである。検証済みTokenのsubjectからEvidenceをlookupしており、
ancestryとpinsを独立process間で運ぶ、またはRepositoryから解決するcontractは未設計である。
closureも固定TSV fixtureから解決し、E98の同期済みRepository closureをこのrunnerへ直接結線して
はいない。したがって支持されるのはactual brokerとpinned evaluatorの結線であり、distributed
Repository lookupを含むend-to-end pathではない。
shared-rootは同じroot evidence refの構造的重複であり、実世界の二認証が独立していることの証明
ではない。Evidence envelope、join semantics、routing observationをCore objectにするかも未決である。

## Evidence

- [Plan](PLAN-E102-E110.md)
- [Acceptance](ACCEPTANCE-E102-E110.md)
- [TDD ledger](TDD-E102-E110.md)
- [Executable fast aggregate](oidc-evidence-topologies/verify-all.sh)
- [Executable exit aggregate](oidc-evidence-topologies/verify-exit.sh)
