---
Type: EVIDENCE
Updated: 2026-12-05
Status: draft
Tags: licium, verification, multi-head, p4, assumptions
Description: P4証明群が入力、初期状態、定理前提として置く条件の行番号付き棚卸し。
---

# P4 の入力・初期状態・定理前提

## 範囲と出典固定

これは REQUEST-2 D の手順 1 の棚卸しであり、MultiHead と P4 を接続する
証明や checker 実行ではない。P4 原本は
[revision-02 artifact](../../publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz)
から取り出し、変更せず [P4 sources](source/p4/proofs/) に置いた。
MultiHead 原本も変更せず
[MultiHead.tla](source/multihead/MultiHead.tla) に置いた。SHA-256 は
[SHA256SUMS](SHA256SUMS) に記録した。元 tarball の SHA-256 は
dfb1bc803382e29d89d16981b787388207933301dc4e40b3107e58c9f40f768b。

P4 の依存鎖は P4EffectiveCut → P4IndependentHistories → P4Agreement →
P4LocalSuccess → P4Candidate → P4Inputs。このため、対象とされた三証明
以外に P4LocalSuccess.tla も正確な依存原本として同梱した。

## モジュール全体に置かれた条件

| 原本と行 | 条件の種類 | 実際の前提 |
|---|---|---|
| P4Inputs.tla:67-68 | 抽象演算子 | CommaTokens(_,_) は未定義の定数演算子。Root の第9列から member ID 集合を得る構造を表すが、tokenize の正しさ・全域性をここで公理化していない。 |
| P4Inputs.tla:75 | 抽象演算子 | AsciiLess(_,_) は未定義の定数演算子。Conflict 出力の順序比較に使う。 |
| P4Inputs.tla:79 | 抽象演算子 | SerializeConflictRows(_) は未定義の定数演算子。stdout の具体的符号化をこのモジュールで定義していない。 |
| P4Candidate.tla:6-18 | 定数と状態 | Case, Mode, FaultPeer, TargetSlot, DuplicatePeer, NoRecord が外部定数。状態は D/E の2 peer、各2 slot、15個の状態変数に固定。 |
| P4Candidate.tla:57-73 | Init | 初期 inventories は固定 fixture の InitialRowsD/E。claim は NoRecord、validation trace は空、4 slot は UnusedAttempt、seals は NoRecord、duplicate flags は FALSE。arrival window は Case により FALSE または NoRecord。 |
| P4Inputs.tla:7-63 | 固定入力 | Root/member/Definition の十列行、r-d / r-e の親 r0、各 Root が宣言する members、D/E の初期 inventory、root order、root ID 集合、pin text、peer/slot 集合、receive 候補が固定。 |
| P4Inputs.tla:99-122 | 固定 claim/request | Claim ID c-e76、conflicts command、E76-two-root-fixed-rules-v1 semantic profile、4つの checked Definition rows、2つの実装 source path+digest pins、assumed-fixed-e76-checker が固定。request は rootOrder=<<r-d,r-e>>、rootIds={r-d,r-e}、pinText=r-d,r-e。 |
| P4LocalSuccess.tla:6-7 | 明示述語・定理前提 | SentinelSeparated は NoRecord が D/E の admissible inventory domain のどの inventory にも含まれない、という条件。これは定数の値そのものではなく、いくつかの定理が要求する前提。 |
| P4Candidate.tla:377-389 | 検証用述語 | ConfigValid は Case/Mode/peer/slot の整合条件として定義される。ただし、下記の agreement 定理の明示前提に ConfigValid は現れない。 |
| P4Candidate.tla:316,390-464 | 振る舞い・不変条件 | Spec == Init /\ [][Next]_vars。NormalSafety は別途定義された述語で、Agreement 定理の明示前提や Spec の定義に連言されていない。 |

ASSUME のモジュール全体宣言はこの依存鎖にない。上表の抽象演算子、
定数、および証明中の局所 ASSUME を、暗黙の実装事実や checker 実行と
読み替えない。

## Agreement 系の定理前提

| 原本と行 | 定理／補題 | 明示 premise と意味 |
|---|---|---|
| P4LocalSuccess.tla:301-307 | LocalSuccessThroughout | Mode = N, SentinelSeparated の下で Spec から SuccessLocalCompleteness /\ AllGood が常に成り立つ。Spec の N 以外の Case 排除、parser 実装検査、外部 evaluator の正しさを追加前提にしない。 |
| P4Agreement.tla:116-120 | CutEquality | 二つの done attempt が CompleteLocalConsumption を満たし、resolve 時 inventory と ordered request.rootOrder が等しい。結論は consumed root/member rows と member IDs の等しさ。 |
| P4Agreement.tla:121-125 | SnapshotComparison | 両 attempt が complete local consumption と Output を満たし、EqualInputs。結論は Agree。 |
| P4Agreement.tla:139-149 | ObservedDone | 任意 slot、rigid な snapshot x、Mode = N, SentinelSeparated, x.phase = done。Spec 上で attempt が x と観測されたなら complete local consumption と Output がある。 |
| P4Agreement.tla:151-159 | CrossTimeTwoPeerAgreement | ds ∈ {D1,D2}, es ∈ {E1,E2}, Mode = N, SentinelSeparated, a/b.phase = done, EqualInputs(a,b)。さらに両方の Spec と各 attempt の観測を含意の左辺に要求。 |
| P4IndependentHistories.tla:49-59 | IndependentTwoPeerAgreement | 上と同じ ds/es, N, sentinel, done, EqualInputs。追加で左右独立 instance Spec /\ Right!Spec と両側の観測を要求。Right インスタンスは別の状態変数、Case/Fault/Target/Duplicate 定数を持つ。 |
| P4EffectiveCut.tla:19-23 | PhysicalRoots | ScanLocal(l,o).missingRoot = NoRecord の場合。完全な Root scan で resolved root rows が scan rootD/rootE 行集合になる。 |
| P4EffectiveCut.tla:24-30 | ActualNamedRows | CompleteLocalConsumption(a) を premise とし、consumed root rows, member rows, IDs を source scan と結ぶ。 |
| P4EffectiveCut.tla:31-35 | EffectiveComparison | 二 attempt の complete consumption と Output、および EqualEffectiveInputs(a,b) を要求して Agree(a,b) を導く。 |
| P4EffectiveCut.tla:36-47 | IndependentEffectiveCutAgreement | 二 slot 集合、N、sentinel、二つの done snapshot、EqualEffectiveInputs。別個の Spec / Right!Spec と各観測を含意の前件に要求。 |
| P4EffectiveCut.tla:48-57 | SameHistoryEffectiveCutAgreement | 同じ Spec 内の二 slot について、N、sentinel、done、EqualEffectiveInputs と各観測条件。 |

## 局所 lemma にある全 ASSUME clauses

次は上記の agreement 定理そのものに追加される公理ではなく、依存する
proof lemma ごとの局所 premise である。行番号は同梱した原本のもの。

| 原本と行 | 補題 | 局所 premise |
|---|---|---|
| P4LocalSuccess.tla:43-44 | LookupOrigin | 任意の l, id。 |
| P4LocalSuccess.tla:52-53 | PhysicalRootTest | 任意の l, o、および o[1], o[2] が NoRecord でないこと。 |
| P4LocalSuccess.tla:71-72 | FullLocalMembers | ids ⊆ RowIds(l)。 |
| P4LocalSuccess.tla:83-84 | InventoryIntro | x ⊆ ReceiveRows(p)。 |
| P4LocalSuccess.tla:87-88 | InitialInventory | 任意の p。 |
| P4LocalSuccess.tla:92-93 | GrowInventory | l ∈ InventoryDomain(p), r ∈ ReceiveRows(p)。 |
| P4LocalSuccess.tla:157-158 | FactorIsActual | 任意の a,p,l,r。 |
| P4LocalSuccess.tla:169-170 | NoFaultBranch | br と part がともに FALSE。 |
| P4LocalSuccess.tla:178-179 | CaptureHeader | Shape(a)。 |
| P4LocalSuccess.tla:182-183 | PreserveHeader | Header(c,req,l)。 |
| P4LocalSuccess.tla:186-188 | MemberCutReady | Header(c,req,l)、requested roots の missingRoot が無く、scan member IDs が RowIds(l) の部分集合。 |
| P4LocalSuccess.tla:193-194 | FinishReady | Header(c,req,l) と Cut(c,l)。 |
| P4LocalSuccess.tla:197-199 | FinishFail | Header(c,req,l)。 |
| P4LocalSuccess.tla:202-203 | ComputeResolve | Shape(a), Mode = "N"。 |
| P4LocalSuccess.tla:243-245 | ComputeUse | Shape(a) と Cut(a,a.localAtResolveRows)。 |
| P4LocalSuccess.tla:268-269 | OpenFields | Shape(a)。 |
| P4LocalSuccess.tla:272-273 | ApplyFields | Shape(a)。 |
| P4Agreement.tla:17-20 | ActualUseValue | Well(a)。 |
| P4Agreement.tla:69-70 | OutResolveValue | Well(a)。 |
| P4Agreement.tla:116-120 | CutEquality | 二つの CompleteLocalConsumption、同じ localAtResolveRows と同じ request.rootOrder。 |
| P4Agreement.tla:122-125 | SnapshotComparison | 二つの CompleteLocalConsumption と Output、EqualInputs。 |
| P4Agreement.tla:133-138 | SnapshotExclusion | s ∈ Slots, x.phase = "done", かつ x が complete-and-output ではないという否定。 |
| P4EffectiveCut.tla:20-23 | PhysicalRoots | ScanLocal(l,o).missingRoot = NoRecord。 |
| P4EffectiveCut.tla:25-30 | ActualNamedRows | CompleteLocalConsumption(a)。 |
| P4EffectiveCut.tla:32-35 | EffectiveComparison | 二つの CompleteLocalConsumption と Output、EqualEffectiveInputs。 |

EqualInputs の全比較フィールドは P4Agreement.tla:97-106: resolve 時 inventory
rows、ordered rootOrder、rootIds 集合、pinText、command、claim ID、semantic
profile、checked Definition rows、implementation source pins、checker assumption、
applied claim。EqualEffectiveInputs は P4EffectiveCut.tla:7-17 で semantic
request tuple、scanned Root rows、選択された member rows を比較する。二つの
比較 predicate は同じものではなく、どちらも P4 内部の request/source field を
比較する。

P4 の rootOrder は長さ2の順序列、rootIds はその集合、pinText は固定文字列で
あり、互いに同じ欄ではない。MultiHead の heads は受信 cut から計算する
unordered set で、ordered roots、pin text、semantic request、claim/admission を
持たない。MultiHead の inbox も full ten-column row inventory ではなく typed
event の集合である。この差分は mapping に残す。

A の SameCutAgreement は「同じ受信 event set なら model observation records が
等しい」という別の claim であり、上記 P4 field equality を含意するものとして
使用していない。

## 正誤注：原本との読戻し

- `CrossTimeTwoPeerAgreement` の行（上表の「両方の Spec」）：正しくは**同一の `Spec` 一つ**と、その同一履歴における
  `<>(Attempt(ds) = a)`、`<>(Attempt(es) = b)` の二つの観測。
  [`P4Agreement.tla:151–154`](source/p4/proofs/P4Agreement.tla) を参照。二つの `Spec` を要求するのは別履歴の
  [`P4IndependentHistories.tla:49–54`](source/p4/proofs/P4IndependentHistories.tla) の定理。
- `SentinelSeparated` の行（上表の「どの inventory にも含まれない」）：正確な式は
  `NoRecord \notin (InventoryDomain(PeerD) \cup InventoryDomain(PeerE))`。
  `NoRecord` が可能な **inventory 値そのもの**のいずれとも等しくない、という仮定であり、各 inventory に格納された
  row の要素検査ではない。[`P4LocalSuccess.tla:6–7`](source/p4/proofs/P4LocalSuccess.tla) と
  [`P4Inputs.tla:60–61`](source/p4/proofs/P4Inputs.tla) を参照。

この注は棚卸しの文言を訂正するもので、定理・前提・source・実行結果を変更しない。
