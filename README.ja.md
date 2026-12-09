# Licium

**Identity as key-value. No User table.**
SQLite のように小さく始められ、backend を替えればスケールします。

[English](README.md)

identity の定義は、ISO の規格に一文で書いてあります。「entity に関連する属性の集合」。
集合なら、Key:Value の対で書けます。だから User table を捨てました。

そして実装を一行も書く前に、AI agent に大量の token を注ぎ込んで、この設計を壊しにいきました。identity store の設計に、ふつうここまではしません。

- **197 batch の実験**（shell、SQLite、flat-file）。6 peer、72 通りの配送順まで。
- **取りうる状態の総当たり**（TLC）。小さく固定した場面の正常系 68,041 状態を尽くし、わざと壊した 5 つの設計はすべて捕まえました。
- **形式証明**（TLAPS）。4 モジュール・8 定理、417 の proof obligation をすべて機械が検査しました。

いちばん驚いたのは、これです。

> **入力が 1 行足りない peer が、健全な peer と byte 単位で同じ答えを返しました。**
> 足りない行をよそから借りて、同じ 89 byte に辿り着いたのです。出力だけを見る test は、これを通します。Licium は止めます。

30 秒で確かめられます。POSIX shell と `sqlite3` だけで動き、手元では 4 秒かかりません。

```sh
git clone https://github.com/lef/licium && cd licium
sh model/run-reference-slice-tests.sh
# 6 reference-slice targeted tests and 25 negative identities passed
```

壊せたら、ぜひ教えてください。いま欲しいのは利用者よりも[反例](#反例をください)です。

> **Pre-implementation concept release.** Rust の実装はこの次に来ます。順番は、code の実験が先、TLA+ による検証が後です。
> 実験、model、証明、文書の多くは LLM（主に Codex、Claude も）と一緒に書きました。だから主張は LLM の言葉ではなく、誰でも再実行できる検査に預けています。

## これは何？

identity を、行でも木でもなく、対で持つ store の model です。保存するのはこれだけです。

```text
ID -> { Value, Value, Value, ... }
```

User という record はありません。Alice について知っていることを、対で入れます。

```text
alice -> employee-number:12345
alice -> department:security-operations
alice -> work-email:alice@example.com
alice -> public-key:key-7
alice -> manager-id:manager-42
```

identity は保存されていません。Definition で見たときに現れます。

```text
Employment Definition  ->  社員番号、部署、上司との関係
Login Definition       ->  勤務先メール、公開鍵
```

時系列には時系列の store があり、地理には地理の store があります。identity はずっと、RDB の行や LDAP の木に自分を合わせてきました。Licium は逆に、identity の定義から storage の形を決めます。

いつもの言葉に置き換えると、こうなります。

| いつもの言葉 | Licium では |
|---|---|
| user の行 | ID |
| 属性 | Key:Value の対 |
| SCIM schema、claim mapping | Definition |
| replica | Head |

決めるのは「対である」という論理の形までです。それをどの backend に置くかも、上にどの protocol を載せるかも、model からは切り離してあります。

```text
protocol   OIDC、M2M、...            差し替えられます
   |
 model     ID -> Values、Definition   Licium はここだけです
   |
backend    SQLite、flat-file、...     差し替えられます
```

## 何がすごいの？

**定義を一文だけ信じて、実装の前にそれを機械で壊しにいったことです。**

### 1. 出発点は、ISO の一文だけです

> entity に関連する属性の集合（ISO/IEC 24760-1）

人でも service でも機械でも、「それについて分かっていることの集まり」が identity だ、という意味です。**属性の集合なら、そのまま Key:Value の対で書けます。** 難しい発明ではありません。定義を読めば誰でも気付けることを、本当にそのままやっただけです。

```text
identity は、属性の集合です
  └ 属性の集合 = Key:Value の対なので、ID -> Values をそのまま保存します
      ├ User table が要らなくなります
      ├ 人も、人以外（service、workload、device）も、同じ形で入ります
      ├ 見方（Definition）も schema も、同じ store の普通の data になります
      └ 対なので、backend を選びません
```

分散処理が好きで、いろいろな実装の model を眺めてきました（version 管理の jj、backup の restic / rustic など）。その目でこの store の分散を設計しているときに、二つのことに気付きました。

```text
Object は不変で、一意に定まります
  └ だから、全員が全部を同期している必要はありません（backup の repository と同じです）
      └ 足りないものは「足りない」と分かり、評価はもっともらしい答えを返さずに止まります

identity は秒単位の遅れを許します（token もふつう数分〜数時間は有効なままです）
  └ だから、書き込みのたびの合意を捨てられます
      ├ 複数の head（書き込みの先端。git の branch の先端と同じ考え方です）が独立に書けます
      └ 食い違いは消えずに Conflict として残り、勝者は黙って選ばれません
```

<details>
<summary>Object、Root、Head（git を知っていればほぼそのまま読めます）</summary>

```text
Object   対を入れた、不変の data です。一度入れたら変わりません
Root     「この時点の Object はこれで全部」という snapshot です。親の Root を指します（git の commit）
Head     受理された Root のうち、まだ誰の親にもなっていない先端です（git の branch の先端）

R1 <- R2 <- R3     head A
        ^
        └-- R4     head B
```

Root が親を指すので、全体は一本の列ではなく graph になります。R3 と R4 はどちらも R2 の続きで、どちらも正しい先端です。Licium はここで片方を捨てず、head の集合をそのまま評価の入力にします。

</details>

- **schema さえ data です。** Definition も、Definition についての Definition も同じ store に入り、特別な meta の階層はありません。だから評価は「どの Definition で見たか」まで固定でき、あとで schema が変わっても、過去の結果が黙って読み替えられることはありません。
- **収束を前提にしません。** git と jj を参考に分散の検証をしていくと、multi-master だけでなく、収束なしの **multi-head** も視野に入りました。head が複数のまま、その集合を入力にして評価します。
- **対は、クラウドが最もよくスケールさせ方を知っている形です。** DynamoDB、Bigtable、FoundationDB はもちろん、Spanner や CockroachDB も Key:Value の層の上に建っています。Licium は engine ではなく model なので、backend を替えれば同じ model がそのまま大きくなると見込んでいます（分散 KVS の上ではまだ動かしていません）。

### 2. それを、実装の前に壊しにいきました

きれいな話ほど疑わしいものです。僕は SQLite が大好きで、Licium をそれに似たものにしたいと思っています。その SQLite は、本体よりはるかに多い [test](https://www.sqlite.org/testing.html) で信頼を得ました。Licium はまだそこには遠く及びません。それでも同じ方向を向いて、実装より前の設計の段階から壊しにいくことにしました。

この量を一人でこなせたのは、AI agent（主に Codex）に大量の token を使わせて、実験と検査を回し続けたからです。設計の検証に AI を注ぎ込むとどこまで行けるか、という記録でもあります。

**まず、動かして試しました（実験）。**

- 実行可能な実験を、E1 から E197 まで番号を振った batch として重ねました。batch ごとに、受け入れ基準、結果、言えないことを記録しています。この batch ごとの記録は、まだこの repository に入れていません。順に公開します。
- 6 peer、72 通りの schedule、意地悪な配送順で、分散の実験をしました。
- 64² 通りと 64³ 通りの graph の組を全部調べて、反例を探しました。
- SQLite の provider と、それとは独立に作った flat-file/POSIX の provider の、二つを用意しました。
- 実物の OIDC engine（`oidc-provider`）を adapter 越しにつなぎ、63 suite を走らせました。OIDC と署名つきの機械間認証（M2M）を、同じ core に載せました。

**そのあとで、設計そのものを機械で検査しました。**

- 実験で固めた設計を、code ではなく数学の言葉（TLA+）で書き直しました。
- 固定した一つの場面（2 peer、各 2 slot、claim 一つ）の正常系を、TLC で尽くしました。生成 203,441、distinct 68,041 で、検査した不変条件への違反はありませんでした。重複を入れた場面（distinct 98,369）も尽くしました。
- わざと欠陥を入れた設計を 5 構成つくると、すべてで反例が出ました。
- multi-head の model も TLC で尽くしました（2 peer で、Root 4 枝、Publication 3 枝）。届いた集合が同じなら、届く順番によらず評価は同じでした。こちらはまだ証明していません。
- 4 モジュール、8 定理の証明を書き、TLAPS が 417 の proof obligation をすべて検査しました。証明は振る舞いの長さを区切らずに性質を示します。ただし対象は固定した小さな model（2 peer、4 slot）上の条件付きの安全性で、peer 数やデータの大きさを一般化したものではありません。
- 証明が空振りしていないことも確かめました。8 定理すべてに前提を満たす具体例があり、結論をわざと壊した 24 の変種は、どれも証明が通りませんでした。
- 配布物だけを初見の読み手に渡し、network を切った状態で証明を再現してもらいました（105 秒、Linux ARM64）。このとき使った TLAPS の build は、上流の配布が差し替わったため、今は同じ URL から取れません。
- そのあと、再現の条件を調べ直しました。証明は変えずに、TLAPS に `--stretch 4` を付けて走らせます。付けないと、機械が混んでいる時に、TLAPS 自身の内部の時間切れで落ちることがあります。Linux x86_64 では、script 一本で空の directory から四つの証明が閉じ、偽の行を一つ入れた写しは拒否されました（全部で約 5 分）。その script が [`model/reproduce-tlaps.sh`](model/reproduce-tlaps.sh) です。
- Linux ARM64 の一台では、160 回のうち 158 回が閉じました。証明が閉じなかった回はありません。残りの 2 回は、TLAPS が証明と関係なく異常終了しました。原因は分かっていません。その時はもう一度走らせます。
- まだ示せていないこともあります。いま使える TLAPS の配布は中身が入れ替わる rolling release で、次の build でも通るかは分かりません。script は中身を固定できないので、実際に使った archive の sha256 と TLAPS の版を記録に残します。ほかの OS と、安定版の TLAPS 1.5.0 では試していません。

落ちた証明の試行も、自分の証拠を攻撃して訂正した batch も、消さずに記録しました。

<details>
<summary>TLA+、TLC、TLAPS とは</summary>

Leslie Lamport が始めた、設計を検証するための一揃いの道具です。言語が一つと、それを確かめる道具が二つあります。

- **TLA+** は言語です。system の設計を数学の言葉で書きます。code ではなく、「この system はどんな状態を取り、どう変わるか」を書きます。
- **TLC** はモデル検証の道具です。設計が取りうる状態を機械が全部たどり、「起きてはいけないこと」に至る道筋を探します。確かめられるのは、有限に区切った範囲です。
- **TLAPS** は形式証明の道具です。人が書いた証明を機械が一歩ずつ検査します。対象は証明を書いた性質と、その model だけです。

TLA+ は、AWS が S3 や DynamoDB の設計を確かめるのに使ったことで知られています（[How Amazon Web Services Uses Formal Methods](https://cacm.acm.org/magazines/2015/4/184701-how-amazon-web-services-uses-formal-methods/fulltext)）。Licium が AWS と同じ水準の保証に達した、という意味ではありません。

</details>

### 3. 壊しにいったら、発見がありました

**同じ出力は、同じ理由でそこに至った証拠ではありません。**

入力が 1 行足りない peer が、足りない行をよそから借りると、健全な peer と byte 単位で同じ 89 byte を返してしまいます。IdP で言えば、同期が遅れた replica が、たまたま正しい claim を組み立ててしまうようなものです。出力だけを見る test はこれを通します。Licium の model は、どの入力から組み立てたかまで固定しているので、これを失敗として止めます。

そのほかに分かったこと:

- Object の merge は set union に閉じました。identity の結果の union は一般には成り立たないと分かり、merge 後に評価し直す設計にしました。
- 同じ head の集合を二つの Definition で評価すると、片方だけが Conflict を出しました。Conflict は storage の故障ではなく、評価の結果です。
- OIDC と M2M の両方から同じ identity の情報に行き着き、根拠は二つとも残りました。

## 何ができるの？

- **何の identity でも同じ形で入れられます。** 人、NHI（人以外の identity）、workload（SPIFFE ID）、device。入れるのはどれも対です。
- **同じ entity から、目的ごとに別の identity を取り出せます。** 雇用の view と login の view は、同じ対から Definition を替えて出します。
- **複数の head が独立に書けます。** 書き込みのたびに合意しません。
- **backend を替えられます。** OIDC の Authorization Code + PKCE は、SQLite と flat-file の両方で完走しました。83 項目の black-box 検査は SQLite で行いました（83/83）。
- **protocol とは疎結合です。** Licium の core は OIDC を知りません。protocol は差し替えられる adapter の上に載ります。SAML などほかの protocol も同じ境界に載るはずですが、まだ試していません。
- **あとから説明できます。** どの Root を、どの Definition で、どの入力で見たかを固定すれば、評価は再現します。入力が欠けていれば、もっともらしい答えを返さずに止まります。

いまある参照実装は製品の試作ではなく、コンセプトが動くことの確認です。Rust 実装ができたあとも、比較の oracle として残します。

## まだ確かめていないこと

隠しません。ここが、いちばん意見の欲しいところです。

- 証明は、与えられた Root の集合から始まります。その集合の決まり方（HeadSet の計算、Publication の受理）は TLC と実験までで、証明の中にありません。
- TLC で確かめたのは、届いた集合が同じなら届く順番によらず評価が同じになることです。いずれ全員に届くことや収束は、まだ確かめていません。
- 3 peer、3 slot、行を足した場面の探索は、まだ決着していません。
- 証明は固定した小さな model の上だけです。別の pin の要求でも同じになるかは未確認です。
- 証明の対象は model であり、まだ無い Rust 実装ではありません。
- 収束しない Head の Conflict をどう表すか、Conflict のときの default result をどうするかは未決です。
- 一意性の制約（同じメールを二人に持たせない、など）をどう表すかは未決です。
- LDAP、AD、SCIM からの移行は考えていません。
- 分散した Key:Value store（分散 KVS）の上で動かした結果は、まだありません。

### それでも、行けそうだと考えています

ここからは結果ではなく、見込みです。

**分散 KVS の上でも動くはずです。** model が backend に求めることの中心は三つです。不変の Object を衝突なく入れること、固定した Root を一貫して読むこと、Current を条件付きで更新すること。POSIX shell と `sqlite3` だけの参照 slice がその検査を数秒で通すくらい、要求は小さいです。Spanner の文書化された機能に机上で対応づけると足りそうに見えます。ただし実機では未検証で、速度についても何も測っていません。判定には、SQLite で 83/83 だったのと同じ black-box 検査を使います。

**Conflict の見せ方も、土台はできています。** head が並んでいること自体は Conflict ではありません。Conflict は評価の結果で、根拠つきの普通の data として残せます。未決なのは、その表現と default result です。

## 反例をください

Rust に固める前の今が、誰でもこの設計に口を出せる最後の安い時点です。
「この model はこの場合に壊れる」を issue で教えてください。上の「まだ確かめていないこと」のどれかを突くものは、特に歓迎します。

## もっと読むなら

repo はこういう構成です。上から順に読むと、概念から証拠へ降りていけます。

```text
README.md        この文書です
docs/            読むもの
model/           動かすもの（POSIX shell と sqlite3）
evidence/        実行した結果の記録
```

**docs/** は、まず次の三つです。

- [Concept guide](docs/CONCEPT-GUIDE.ja.md): 考え方を順に説明します。最初に読むならこれです。
- [Model](docs/MODEL.ja.md): ID、Value、Definition、Root、Head などの定義です。
- [Core contract](docs/CORE-CONTRACT.ja.md): model が守ると約束することの一覧です。

その先に、裏付けがあります。

- [Evidence](docs/EVIDENCE.ja.md): どの主張をどの実験が支えているか、何は言えないか。
- [Backend conformance](docs/BACKEND-CONFORMANCE.ja.md) と [SQLite conformance](docs/SQLITE-CONFORMANCE.ja.md): backend に求める検査と、SQLite での結果です。
- [OIDC sample](docs/PROTOCOL-INTEGRATION-PROOF.ja.md): 実物の OIDC engine を載せた記録です。
- [Reference slice](docs/REFERENCE-SLICE.ja.md): 手元で動かせる範囲の説明です。

**model/** は、実行できる参照実装です。

- `run-reference-slice-tests.sh`: 冒頭の「30 秒で確かめられます」の入口です。
- `reference-slice/` と `tdd/`: 参照 slice の本体と、その test です。
- `backend-conformance-v0/`: backend の black-box 検査です。
- `protocol-integration-proof/`: OIDC の adapter と、その検査です。

**evidence/** は、実行結果そのものの記録です（いまは SQLite の参照実行）。

**model/tla/** は、TLA+ の model、TLC の 14 構成、TLAPS の証明をまとめた配布物です。固めた時のまま、手を入れずに置いています。

- TLAPS の証明を手元で確かめるには、Linux x86_64 で次を実行します。TLAPS は上流の配布から取ってきます。

  ```sh
  sh model/reproduce-tlaps.sh model/tla/successor/tlaps/proofs /tmp/licium-tlaps
  ```

- 配布物の中の `successor/tlaps/run.sh` は、固めた当時の手順の記録です。当時の TLAPS の build を前提にしていて、その build はもう取れないので、今はそのままでは動きません。
- TLC の実行記録と、初見の読み手による再現の記録は、まだこの repository に入れていません。順に公開します。

## 参考にしたもの

ゼロから考えたものではありません。次のものから、考え方を借りています。

- **ISO/IEC 24760-1**: identity の定義。「entity に関連する属性の集合」を、そのまま model にしました。
- **[jj](https://github.com/jj-vcs/jj)**（version 管理）: conflict を失敗ではなく一級の data として扱うこと。名前のない head が複数あってよいこと（Mercurial 由来の考え方）。
- **[restic](https://restic.net/) / [rustic](https://rustic.cli.rs/)**（backup）: 不変の data と、作り直せる index という repository の作り。足りない object を「足りない」と検出できること。
- **git**: commit と branch の先端という、graph の見方。
- **[SQLite](https://www.sqlite.org/testing.html)**: 小さく始められること。そして、test で信頼を得るという姿勢。
- **TLA+ / TLC / TLAPS**（Leslie Lamport ほか）: 実装の前に、設計そのものを検査すること。

MIT License
