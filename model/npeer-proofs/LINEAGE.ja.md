---
Type: DESIGN
Updated: 2026-12-05
Status: draft
Tags: licium, p4, tlaps, tlc, lineage
Description: 依頼 E の固定 P4 から有限添字 P4 への写像・検査順序。
---

# P4 の有限 peer/slot 化：対応表と証明の依存関係

## どの証明がどの証拠を使うか（2026-12-05 更新）

もとの2 peer構成との照合は[具体的な入力のTLC実行](evidence/n2-after-isolated-01/stdout)。以下は別の検査であり、どれも同じ三演算子を抽象化したproof overlayを使う。各行の全閉鎖・終了0は、その**行の対象モジュール**の記録である。後段の成功を前段の再証明として二重に数えない。

|対象|その段階で得たもの|固有の実行証拠|
|---|---|---|
|P4LocalSuccessN|正常な成功なら、Resolveでそのpeerにあった行から決めた完全な入力をUseが消費する|[259全閉鎖](indexed-proof/local-opaque-03/raw-stderr)（260生成）|
|P4RecordedOutputsN|記録した出力はその試行の消費行から計算した結果。上段と合わせて、実際に観測した成功に適用できる|[122全閉鎖](indexed-proof/recorded-opaque-02/raw-stderr)|
|P4SameHistoryAgreementN|同一履歴内の異なる二者について、全入力一致／実効入力一致の各条件から出力一致|[43全閉鎖](indexed-proof/same-opaque-02/raw-stderr)|
|P4IndependentAgreementN|左右で七つの状態変数と四つのcase制御を分ける。それぞれの実際の成功観測から同じ二条件で比較する|[70全閉鎖](indexed-proof/independent-opaque-02/raw-stderr)|

consumerが参照するファイルのdigestを各段で照合した。最初のstageにも当時のP4RecordedOutputsNのコピーはあるが、P4LocalSuccessNはそれをimportしない。逆方向の依存はない。二履歴の証明は右側用にP4RecordedOutputsNを別の状態変数でINSTANCEし、共有してよい静的なfixtureの条件、行集合・評価演算の対応を別に証明した。

**外から要求するもの：** 有限peer/slotとowner・順序・配送元の条件（FixtureShape）、正常モード、sentinelの分離。二者比較ではそれぞれの成功の観測と入力の比較条件も要る。成功への到達や両者の出力一致自体を前提にはしていない。入力が等価でない場合、実運用の配送、具体serializerの正しさや異なる意味規則についてはこの証明鎖から要求を外せない。下記の準備時の照合・未実行という記載は、その時点の履歴である。

起点は [revision-02 配布物](../../publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz)
の `tlc/` と `successor/tlaps/proofs/`。配布物内の両 `P4Candidate` は byte 同一で、proof の `P4Inputs`
だけに 3 演算子の[公開済み overlay](../../publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/lineage/three-spans.diff)
がある。第一弾 [Peer3](../prepublic-p4-wider/cases/Peer3/) は関数表現の既存の例として写して使うが、
3 peer に固定されたその `P4Inputs` を proof の母体にしない。

## パラメーターの境界

`Peers`、`Slots` は `CONSTANT` の有限集合。各 slot の owner と直列 index、peer ごとの初期在庫の側と
唯一の受信元は定数として指定する。slot index は正整数、owner 内で重複・順位の欠けなし。各 peer の受信元
は反対側の初期在庫を持つ。個数は 2/4 に固定しないが、二つの固定 Root・十行・一つの claim・Definition
解釈・pin はそのまま。三つめの peer は新しい Root の writer ではない。任意の配送トポロジや rule への拡張ではない。

## 元の定義と対応する定義

| 固定版 | 有限添字版の source | 保存するもの |
|---|---|---|
| `Peers == {PeerD,PeerE}` | `CONSTANT Peers` | N2 で `{D,E}` |
| `Slots == {SlotD1,SlotD2,SlotE1,SlotE2}` | `CONSTANT Slots` | N2 で `{D1,D2,E1,E2}` |
| `SlotPeer(s)` の二分岐 | `SlotOwner[s]` | N2 の各 slot の owner は同じ |
| `FirstSlot(p)` / `SecondSlot(s)` | `Previous(s)` で同 owner の直前。先頭は自己を返す | N2 の 2 番目だけが既存 1 番目の terminal + seal を要求 |
| `OtherPeer(p)` | `DeliveryPeer[p]` | N2 では E→D、D→E。受信計算に既定の fallback は足さない |
| `InitialRows(p)` | `StartsD` への所属で既存 D/E literal の片方 | N2 では D のみ D 側、E は E 側 |
| `RemoteRootRow(p)` | `StartsD` への所属で反対側の既存 root literal | 同じ ID、同じ bytes |
| `RemoteFactRow(p)` | `StartsD` への所属で反対側の既存 fact literal | 同じ ID、同じ bytes |
| `ReceiveRows` / `InventoryDomain` | 定義は同じ、上記定数を参照 | 任意到着順、同じ行だけ |
| `RequestBody(s)` | 定義は同じ、`SlotPeer(s)` が関数参照になる | slot 名と owner 以外の request pin は同じ |
| `availableRowsD, availableRowsE` | `inventory[p]` | 在庫は peer ごと。N2 の D/E aliases は射影 |
| `dFirstAttempt,dSecondAttempt,eFirstAttempt,eSecondAttempt` | `attempts[s]` | 試行の全 field を保持 |
| `dFirstSeal,dSecondSeal,eFirstSeal,eSecondSeal` | `seals[s]` | terminal 初回だけ封印 |
| `duplicateRootSeenD,duplicateRootSeenE` | `seen[p]` | 受信済み Root の exact duplicate を独立に一度観測 |
| `claim`, `validationTrace`, `arrivalWindowSeen` | scalar のまま | N2 では arrivalWindow は `NoRecord` のまま |
| `Init` | 上記 key ごとの関数 comprehension | 未使用 slot、未受信 duplicate、初期在庫、claim の初期状態 |
| `PutAttempt(s,next)` | `attempts`/`seals` の `EXCEPT ![s]` | 指定 key 以外を保存、既存 seal を保持 |
| `Issue` | 置換後の変数群を `UNCHANGED` | claim の一度だけの発行 |
| `Open(s)` | `OpenEnabled` の参照と `PutAttempt` が上記 | 同じ request と open 時点在庫 |
| `Apply(s)` | `PutAttempt` と `UNCHANGED` の引き上げ | claim 照合 guard を足さない／削らない |
| `Resolve(s)` | `Rows(SlotPeer(s))` と `Rows(OtherPeer(SlotPeer(s)))` | parser、scan、元の Resolve 本体・欠落分岐と保持 field |
| `Use(s)` | `PutAttempt` と `UNCHANGED` の引き上げ | 上書き済み cut を読まず、元の frozen record を消費 |
| `ReceiveNew(p,row)` | `inventory` の `EXCEPT ![p]` | 受信元保有・未受信 ID の guard、target 外の在庫は不変 |
| `DuplicateRoot(p)` | `seen` の `EXCEPT ![p]` | 在庫を変えない。既存条件を使う |
| `AllArrivalsConsumed` / `QuiesceEnabled` | 全 peer の到着と duplicate を量化 | N2 の終了時のみ自己ループ、無条件 stutter を追加しない |
| `Next` / `Spec` | 同じ action の選択を有限集合上で使用 | 順序制約・fairness・state constraint を追加しない |
| `TypeOK` / `InventoryIntegrity` | 配列 domain と全 peer/slot の同じ field 検査 | 4 固定名だけで候補を判定しない |
| `NormalSafety` | 元の全 conjunct を保持。定数構成の妥当性を別途点検 | 成功条件を guard に移さない |
| `P4Judge.NormalTerminalOutput` | `\A s \in Slots` で同じ外部判定 | `P4Expected` は byte 同一の独立 literal、まだ未完了と出力なしを区別 |

対応の source は [P4InputsN](P4InputsN.tla)、[P4CandidateN](P4CandidateN.tla)、[P4JudgeN](P4JudgeN.tla)。
`FixtureShape` は全て定数に関する `ConfigValid` の conjunct で、`Init` や `Next` の guard ではない。
[P4N2](P4N2.tla)・[N2.cfg](N2.cfg) が N2 に定数を具体化する。
H/M の固有の probe alias は N2 の比較に使わない。受理対象は N のみ、H/M の任意構成での再現は主張しない。
元と違う `Distinct` が出た場合は後段に進まない。N2 の 68,041 一致は必要条件で、同数だけで bisimulation
や任意サイズへの精密化を証明したとは扱わない。

## 証明段階（後段の予定）

1. `RecordedOutputsThroughout`：`Spec => []OutputSlots`、任意の slot。`PutAttempt` の選択 key とそれ以外の
   保存を別 lemma にし、`Open/Apply/Resolve/Use` と passive action を分離する。固定変数版と異なり `EXCEPT`
   の選択 key は domain 外なら書かれないため、`DOMAIN attempts = Slots` は `Init` と `Next` で帰納的に確保する。
   結論や外部の前提として条件を足すのでなく、必要な補助不変条件を証明する。
2. N での `ObservedDone`：元の `LocalSuccessThroughout` の一般化から、実際に観測した done の local completeness
   と output を得る。同一履歴にある二つの snapshot、相異なる `p,q \in Peers` とそれが所有する slots を比較する。
   inventory 等しさと effective-cut 等しさは別定理のまま。
3. 二つの independent histories：二つの添字付き変数群を `INSTANCE` で分け、両側の固定演算子を共用する。
   同じ記録を両側で選ぶ制約や、両者が done をいつか満たすという仮定は追加しない。

### 命題の source 草案（未検査）

[P4StatementsN.tla](P4StatementsN.tla) は `RecordedOutputsClaim`、`ObservedDoneObligation`、任意の異なる
`p,q` の `SameHistoryClaim` と `SameHistoryEffectiveCutClaim` を演算子定義として書いた。証明済み `THEOREM`
も `ASSUME` も置いていない。`FixtureShape` は静的な引数の整合性で、保存、出力、成功を仮定していない。
`Output`、`EqualInputs`、`Agree`、`EqualEffectiveInputs` の個々の条件は固定版を保つ。将来の proof で三抽象演算子の
overlay を使うとしても、現時点の草案は concrete `P4InputsN` を参照し、TLC/TLAPS で未検査。

| 既存の証明箇所 | 必要な置換・追加 obligation |
|---|---|
| `SelectWrite` | scalar の名の case 分割を `DOMAIN attempts = Slots`、対象 key の `EXCEPT` 選択と domain 保存で置換する。`OutputInv` の中で domain を実際に帰納証明する。 |
| `OtherWrite` | 名つき四変数の `UNCHANGED` から、`s # t` で `t` だけを更新する任意添字版へ。 |
| `Passive` | `Issue`/各 receipt/`Quiesce`/stutter が `attempts` **全体**を保存することを実 action から示す。 |
| `OutInit` / `OutStep` | slot ごとの `OutputOK` のほか関数 domain を base/step の両方で示す。元の結論は `OutputSlots` のまま。 |
| `InventoryInitial` / `InventoryReceipt` / `InventoryStep` | 全ての `p` について `inventory[p]` を検査。別 peer を更新したときの成分保存を示す。 |
| `InventoryIsNotSentinel` / `ResolveGood` | `FixtureShape` から `SlotPeer(s) \in Peers` を示し、全 peer の `SentinelSeparated` を該当 peer に具体化する。受信予約や成功は仮定しない。 |
| `InitialGood` / `GoodStep` / `Consequence` | 全 slot の `Shape` と切断保存で `SuccessLocalCompleteness` を導く。旧 `OutResolveValue` / `ComputeUse` の record 内補題は action と切り離して比較する。 |
| `ObservedDone` / `SnapshotExclusion` | 任意の slot に対し実際に到達した snapshot にだけ `CompleteLocalConsumption` と `Output` を搬送する。 |
| `CrossTimeTwoPeerAgreement` / `SameHistoryEffectiveCutAgreement` | D/E 個別の slot membership でなく、相異なる `p,q` と `SlotPeer(s)=p`、`SlotPeer(t)=q`。異時点の二つの diamond を残す。 |

先に [既存の 3 演算子の抽象化](../../publication/pre-rust-89-candidate/nonvacuity/RESULT.ja.md#三演算子の抽象化)
を保持し、それ以上の違いは別記する。未証明 lemma を使う定理は閉じたものに含めない。
3 peer の非空振り検査は 3/6 の再探索でなく 3/3 を予定し、定理の仮定が同時に成立する到達例と安全性を区別する。

**三演算子の置換範囲の読戻し（2026-12-05、source のみ）。** repo root で
`patch --dry-run --batch --forward --fuzz=0 model/prepublic-p4-npeer/P4InputsN.tla publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/lineage/three-spans.diff`
を実行。三つの hunk はいずれも元の削除対象の行と一致し、行番号の差はすべて +13 だった（終了 0）。したがって現時点では新しい置換規則を作らずに元の差分を再利用できる。これは置換箇所の照合であり、実ファイルの変更、proof 用 module の生成、parse、TLC/TLAPS、E1 の通過はない。N2 の TLC には引き続き具体版を使う。
