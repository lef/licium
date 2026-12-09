---
Type: ANALYSIS
Updated: 2026-12-05
Status: prediction
Tags: licium, p4, tlc, state-space, prediction
Description: 二つの正常系拡大を、全グラフの探索とは独立のローカル状態の数え方で比較する。checker の代用ではない。
---

# peer を増やすのと slot を増やすのは、同じ「一つ増やす」ではない

**Peer3 の予測は 17,585,261 distinct、Slot3 は 402,397 distinct。** 二つの予測は C 第二弾の当該ケースの起動前に固定した。第一弾の途中経過、N・Dup2・Dup3・Row3 の完走結果は既知であり、盲検ではない。時間、生成された遷移の数、完走、不変条件の成否は予測していない。

### 数え方

1. 発行済みの claim と検証履歴は共有されているが、N の下では「未発行／発行済み」の二通り。まず二群に分ける。初期状態で Issue を先に実行できるので、発行後の到達に特定の peer の事前作業は必須ではない。
2. 各 peer の可変な受信在庫は、相手の Root と member が届いたかの二つの bit で表す。Row3 の E だけは選択されない行の bit も持つ。どの受信対象も指定された送信元が初めから持ち、行は消えない。この固定構成であれば、受信を可能にするために他の peer の進行を待つ必要がない。Root があれば、重複の回数 0 からその上限までを区別する。
3. 未発行なら各 peer で先頭 slot の Open までは可能。Open はその時点の受信在庫を丸ごと覚える。発行後は Open/Apply、Resolve の在庫と、その cut が完全かによって failed または ready/done を区別する。Use は後着行を読み直さない。次の slot が開けるのは直前が terminal/sealed の時だけなので、次の Open 在庫は直前の Resolve 在庫の上位集合に限る。固定入力では terminal seal は terminal record のコピーで独立の選択肢を増やさない。
4. 各群で独立に組み合わせられるローカル状態数の**積**を取り、最後に二群を足す。これは全 peer の交錯を列挙する方法ではない。たとえば N の各 peer は発行前 21、発行後 260 のローカル形になり、合計は `21² + 260²`。Peer3 は独立に進む第三の読み手を持つので `21³ + 260³`。Slot3 は各 peer のローカル形が 21 と 634 に増えるだけなので `21² + 634²`。

|構成|予測（distinct）|固定時点での比較対象|
|---|---:|---|
|N|68,041|完走値と一致|
|Dup2|98,369|第一弾の完走値と一致|
|Dup3|128,697|第二弾の完走値と一致。先行の[回数層による予測](../DUP3-PREDICTION.ja.md)とも一致|
|Row3|335,037|第二弾の完走値と一致。選択に影響しない行でも Open/Resolve の在庫記録には残る|
|Peer3|17,585,261|第二弾の長時間 TLC の結果待ち|
|Slot3|402,397|同上|

repo root から `awk -f model/prepublic-p4-wider-2/count-projection/count.awk`。入力ログ、期待件数、TLA+ モジュールをプログラムに渡さない。素朴な有限部分集合と順序制約だけで計算し、各群の小計も出す。[Peer3 の定数・受信先](../host/cases/Peer3/P4Inputs.tla)、[Resolve・Use と受信 guard](../host/cases/Peer3/P4Candidate.tla)、[Slot3 の直列化](../host/cases/Slot3/P4Candidate.tla)が source 上の対応箇所。

**限界。** 新鮮な claim が何度も発行される、remote 側の cut を借用する、行が取り消される、delivery の可否が相手の後続受信に依存する、といった系にはこの積を使えない。件数一致は状態間の全単射を機械証明したことにならず、guard や出力の正しさを証明しない。TLC が時間切れなら、予測値を埋めて「尽くした」とは書かない。
