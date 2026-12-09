---
Type: EVIDENCE
Updated: 2026-12-05
Status: draft
Tags: licium, verification, multi-head, p4, mapping
Description: MultiHead評価結果とP4入力レコードの対応可能範囲および欠落フィールド。
---

# MultiHead と P4 の field-by-field 対応

## 判定

これは D の手順 2 の mapping inventory だけである。値の変換定義、P4 input
equality の成立、定理、到達可能性はまだ示していない。表の「候補対応」は
同じ意味だという主張ではない。意味の違い・欠落は別欄に記した。

P4 の入力は固定した E76 fixture（10列 rows、P4Inputs.tla:7-42）であり、
MultiHead は有限 event fixture（MultiHead.tla:12-89）。本表は
Mode = "versions" を P4 の strict/compatible/conflictWitness と比較する候補
として読む。published は別規則であり、観測レコードも異なる。

## 評価 record と state

| MultiHead field / source | P4 側の候補 field | 対応状況・未解決差 |
|---|---|---|
| inbox[p], MultiHead.tla:91-97,99-115: peer ごとの受信済 typed-event 集合 | availableRowsD/E, P4Candidate.tla:8-18,57-73; P4Inputs.tla:28-33 | 直接対応なし。MultiHead の受信 cut は Root/Fact event を分けた集合。P4 は十列の完全 row 集合で、初期値に shared base rows とローカル Root/member rows がある。MultiHead の base は Stored に暗黙に含まれ初期 inbox には無い。MultiHead は Root と member event の到着を別々に表す一方、P4 の各 Root row は declared-member ID リストも含む。 |
| VersionHeads(inbox[p]), MultiHead.tla:45-52 | ScanLocal の rootOrder/rootRows, P4Candidate.tla:76-99 | 意味上の候補は「ローカル cut から見える Root」だが、変換は定義されていない。MultiHead Heads は parent を持つ stored numeric Root ID の最大 frontier set。P4 ScanLocal は request が指定する最大2 Root ID を順序付きで探索し、full row payload を記録する。 |
| result[p].heads, MultiHead.tla:68-79 | checkedRootRows, resolvedRootRows, consumedRootRows, P4Candidate.tla:181-245 | 未対応。unordered Root ID set と P4 の {rootD |-> row, rootE |-> row} record / full row set は異なる型。P4 は slot/request で指定した2 roots、MultiHead は同時に複数の branch heads を許す。 |
| result[p].basis, MultiHead.tla:61-79 | checkedRootOrder, resolvedMembers, resolvedMemberIds | 未対応。MultiHead の basis は selected Head ID set。P4 の checkedRootOrder は selector order sequence、member IDs は Root rows から parse した set。Basis が P4 の Root order や member closure である定義はない。 |
| result[p].rows, MultiHead.tla:68-79 | consumedMemberRows, resultRelation, P4Candidate.tla:203-245; P4Inputs.tla:84-97 | 未対応。MultiHead の rows は <<rootID, memberID>> の relation。P4 consumed rows は payload を含む元 ten-column records。P4 resultRelation は compatible / conflict-unique-login 等の四列出力 rows。Root-member incidence, source facts, and evaluated conflict output are three distinct shapes. |
| strict, compatible, conflictWitness, MultiHead.tla:71-79 | resultRelation, stdout, status, stderr, P4Agreement.tla:9-14,107-114 | 未対応。MultiHead の strict status は固定 grant/retract fragment、compatible は availability gate、witness は numeric pair {<<1,2>>}。P4 output is an E76 compatible row and a unique-login conflict row generated from identity/person facts (P4Inputs.tla:84-97). P4 has no matching strict status or grant/retract witness field. |
| diagnostic, MultiHead.tla:81-86 (published only) | no P4 field | 不在。P4 output does not define concurrent-heads; published diagnostics are not semantic conflict. |
| firstBranch[p], replay, MultiHead.tla:91-113 | no direct P4 field; P4 has duplicateRootSeenD/E and slot/attempt history | 未対応。P4 duplicate witness records a selected duplicated Root event at inventory level; replay is one model-wide last-action flag and firstBranch captures first delivered branch ID. They are not P4 per-attempt logs or a direct semantic input. |
| Events, Parents, Members, MultiHead.tla:21-43 | P4 root/member rows and parent fields | 部分的に似るが非同型。Both fixtures have two sibling branches over a shared base. P4 stores named Root rows and declared member IDs; MultiHead uses an abstract parent catalog and fixed member-value sets. P4 has no merge Root in this fixture; MultiHead defines a merge branch. |

## P4 request, pin, and lifecycle fields

| P4 field / source | MultiHead candidate | 判定 |
|---|---|---|
| request.rootOrder = <<"r-d","r-e">>, P4Inputs.tla:34,114-122 | heads / basis | 不在。P4 order is an ordered pair; MultiHead observations are sets. No default sorting/ordering is introduced here. |
| request.rootIds = {"r-d","r-e"}, P4Inputs.tla:35,114-122 | heads | 型だけの類似。P4 root IDs are semantic requested inputs, while MultiHead heads are computed outputs. Equality of one does not establish equality of the other. |
| request.pinText = "r-d,r-e", P4Inputs.tla:36,114-122 | no field | 不在。No serialization or textual pin in MultiHead. |
| implementationSourcePins, P4Inputs.tla:99-109,114-122 | source hash / mode constants | 不在。P4 has two path+digest pins for implementation source; MultiHead fixture has no source revision/hash field. |
| checkedDefinitionRows, semanticProfile, command, claimId, checkerAssumption, appliedClaim, P4Inputs.tla:99-122 | Mode, Fault, event kinds | 不在。They name a P4 selected/assumed evaluator contract and claim application. MultiHead Mode chooses one of two model rules; it is not a checked Definition, profile, or admission result. |
| P4 claim, validationTrace, ApplyEnabled, ResolveEnabled, UseEnabled, P4Candidate.tla:8-18,100-125,160-245 | inbox, New, Repeat, Observe | 不在 / 非同義。P4 has claim issuance, applicability, per-slot lifecycle, resolve/use and terminal seals. MultiHead only receives immutable events and recomputes observation. |
| P4 localAtResolveRows, availabilityAtOpenRows, remoteAtResolveRows, borrowedRows, consumed*, P4Candidate.tla:20-38,181-245 | inbox[p] | 不在 / 非同義。P4 distinguishes inventory at open, local snapshot at resolve, remote availability, borrowed rows, and actually consumed rows. MultiHead tracks one received event set per peer, with no snapshot-stage or row provenance. |
| P4 NoRecord, SentinelSeparated, P4Candidate.tla:6; P4LocalSuccess.tla:6-7 | Base=0, Ghost, Foreign, empty set | 不在 / 非同義。P4 sentinel is an external model value assumed not to collide with any inventory in the admissible domain. MultiHead uses numeric fixture IDs and empty sets; no P4 sentinel constraint is encoded. |
| P4 admission and completeness (LocalResolveOnly, CompleteLocalConsumption, P4Candidate.tla:406-460) | Stored, Published, VersionHeads, PublishedHeads | 不在 / 非同義。Versions storage/head calculation immediately reflects received Root events; Published has explicit Root/Publication/Attestation acceptance in a separate rule. P4 local resolution requires requested full Roots and all named member rows locally available, then freezes consumed rows. These are not interchangeable notions of admission or completeness. |

## Unmapped prerequisites and stop point

In particular, there is currently no mapping for (1) P4's ordered root pair and
text pin, (2) its full local inventory and stage-specific snapshot fields, or
(3) its checked/admitted claim and semantic request. Those are inputs to
P4's equal-input predicates, not cosmetic metadata. Therefore, this inventory
does not establish that any pair of equal MultiHead cuts yields P4's
EqualInputs or EqualEffectiveInputs.

No default row encoding, order, pin, admission result, or proof assumption has
been invented. This is the semantic-review handoff; D steps 3-5 remain outside
this artifact.
