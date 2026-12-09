# Licium

**Identity as key-value. No User table.**  
**A git-like identity model.**

Key:Value の対を積み上げて、書き換えません。  
git のように、peer それぞれが履歴を持って独立に書き、過去も食い違いもそのまま持ちます。  
SQLite のように小さく始められ、backend を替えてスケールさせる設計です。

[English](README.md)

**ひとことで言えば、identity の git です。**
directory service は、いまの値を持ち、それを書き換えます。Licium は対を積み上げ、見るたびに状態を組み立てます。だから過去に戻れて、食い違いも消えません。

## これは何？

identity の定義は、ISO の規格に一文で書いてあります。「entity に関連する属性の集合」。
集合なら、Key:Value の対で書けます。だから User table を捨てました。保存するのはこれだけです。

```text
ID -> { Value, Value, Value, ... }
```

Alice について知っていることを、対で入れます。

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

対は書き換えずに積み上げます。積み上げ方は、git を知っていればほぼそのまま読めます。

```text
Object   対を入れた、不変の data です。一度入れたら変わりません
Root     「この時点の Object はこれで全部」という snapshot です。親の Root を指します（git の commit）
Head     受理された Root のうち、まだ誰の親にもなっていない先端です（git の branch の先端）

R1 <- R2 <- R3     head A
        ^
        └-- R4     head B
```

R3 と R4 はどちらも R2 の続きで、どちらも正しい先端です。Licium はここで片方を捨てず、両方を材料にして評価します。

時系列には時系列の store があり、地理には地理の store があります。identity はずっと、RDB の行や directory の木に自分を合わせてきました。Licium は逆に、identity の定義から storage の形を決めます。

## 本当に成り立つの？

本物の実装（Rust）を一行も書く前に、AI agent に大量の token を注ぎ込んで、この設計を壊しにいきました。identity store の設計に、ふつうここまではしません。

- **197 batch の実験**（shell、SQLite、flat-file）。6 peer、72 通りの配送順まで。
- **取りうる状態の総当たり**（TLC）。場面を固定して、到達できる状態を機械が全部たどりました。いちばん大きい場面（3 peer、各 2 slot）は 17,585,261 状態、深さ 35 で、検査した不変条件への違反はゼロでした。わざと壊した 5 つの設計はすべて捕まえました。
- **形式証明**（TLAPS）。4 モジュール・8 定理、417 の proof obligation をすべて機械が検査しました。そのあと、multi-head の規則の証明と、peer の数を固定しない形の証明も足しました。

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

> **Pre-implementation concept release.** Rust の実装はこの次に来ます（[このあとの予定](#このあとの予定)）。実験、model、証明、文書の多くは LLM（主に Codex、Claude も）と一緒に書いたので、主張は LLM の言葉ではなく、誰でも再実行できる検査に預けています。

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

- **schema さえ data です。** 「社員番号とは何か」という定義も、社員番号そのものと同じ対として入っています。だから定義の変更も履歴に残り、評価は「どの Definition で見たか」まで固定できます。あとで schema が変わっても、過去の結果が黙って読み替えられることはありません。
- **収束を前提にしません。** 二つの拠点が同じ人について違うことを書いても、どちらかで上書きしません。両方を並べたまま持ち、見るときに両方を材料にします（multi-head）。
- **対は、クラウドが最もよくスケールさせ方を知っている形です。** DynamoDB、Bigtable、FoundationDB はもちろん、Spanner や CockroachDB も Key:Value の層の上に建っています。Licium は engine ではなく model なので、backend を替えれば同じ model がそのまま大きくなると見込んでいます（分散 KVS の上ではまだ動かしていません）。

### 2. それを、実装の前に壊しにいきました

きれいな話ほど疑わしいものです。僕は SQLite が大好きで、Licium をそれに似たものにしたいと思っています。その SQLite は、本体よりはるかに多い [test](https://www.sqlite.org/testing.html) で信頼を得ました。Licium はまだそこには遠く及びません。それでも同じ方向を向いて、実装より前の設計の段階から壊しにいくことにしました。

この量を一人でこなせたのは、AI agent（主に Codex）に大量の token を使わせて、実験と検査を回し続けたからです。設計の検証に AI を注ぎ込むとどこまで行けるか、という記録でもあります。

**まず、動かして試しました（実験）。**

- 実行可能な実験を、E1 から E197 まで番号を振った batch として重ねました。batch ごとに、受け入れ基準、結果、言えないことを記録しています。この batch ごとの記録は [`model/batches/`](model/batches/) に置きました（計画、受け入れ基準、結果、監査の記録で、158 file）。いちばん試行錯誤が残っているのはここです。E1 から E87 までの試験の script と fixture も入れました。手元の空の写しで入口 125 本を走らせて、125 本とも通りました。E88 から E197 までの script、review、作業の log も、作業の記録としてここに置きました。こちらは、この repository には無い道具と checkout を前提にしています。E1〜E87 の動かし方、記録の一覧、まだ入れていない物（公開前の Codex とのやり取り、大きな実行出力）は [`model/EXPERIMENTS.ja.md`](model/EXPERIMENTS.ja.md) に書きました。
- 6 peer、72 通りの schedule、意地悪な配送順で、分散の実験をしました。
- 64² 通りと 64³ 通りの graph の組を全部調べて、反例を探しました。
- SQLite の provider と、それとは独立に作った flat-file/POSIX の provider の、二つを用意しました。
- 実物の OIDC engine（`oidc-provider`）を adapter 越しにつなぎ、63 suite を走らせました。OIDC と署名つきの機械間認証（M2M）を、同じ core に載せました。
- Go と SQLite で、小さな OIDC の IdP も作りました（ZITADEL の library を使っています）。SQLite を持つ二つの OP に同じ変更を逆の順で渡すと、同じ subject と claim を返しました。別に取った 16 操作の記録を TLC に読ませると受理され、わざと変えた 3 つの記録は拒否されました（対象は multi-head の規則の片方だけです）。OIDC の適合試験は通していません。code は [`toy/licium-go-idp/`](toy/licium-go-idp/) にあります。

**そのあとで、設計そのものを機械で検査しました。**

- 実験で固めた設計を、code ではなく数学の言葉（TLA+）で書き直しました。
- 固定した一つの場面（2 peer、各 2 slot、claim 一つ）の正常系を、TLC で尽くしました。生成 203,441、distinct 68,041 で、検査した不変条件への違反も deadlock もありませんでした。
- そこから場面を広げ、どれも最後まで尽くしました。違反はありませんでした。実行記録は [`model/tlc-runs/`](model/tlc-runs/) にあります。
  - 同じ Root が二度届く場面: **98,369 状態**
  - 同じ Root が三度届く場面: **128,697 状態**
  - 行を一つ足した場面: **335,037 状態**
  - 3 slot の場面: **402,397 状態**
  - 3 peer、各 1 slot の場面: **382,509 状態**
  - 3 peer、各 2 slot の場面: **17,585,261 状態、深さ 35**
- ただし 3 peer の二つは、途中の checkpoint から再開して終えたものです。17,585,261 状態の方は JDK 17 で JVM が落ち（原因は分かっていません）、JDK 21 に替えて続きを走らせました。この二つは生の出力が repository に無く、受領記録だけです。どれも一台の機械での結果です。
- わざと欠陥を入れた設計を 5 構成つくると、すべてで反例が出ました。
- 4 モジュール、8 定理の証明を書き、TLAPS が 417 の proof obligation をすべて検査しました。TLC は場面を固定して、状態を一つずつ数え尽くします。証明はその外側、つまり何手続いても成り立つことを示します。対象は固定した小さな model（2 peer、4 slot）上の条件付きの安全性です。
- 証明が空振りしていないことも確かめました。8 定理すべてに前提を満たす具体例があり、結論をわざと壊した 24 の変種は、どれも証明が通りませんでした。
- 配布物だけを初見の読み手に渡し、network を切った状態で証明を再現してもらいました（105 秒、Linux ARM64）。記録は [`model/first-reader/`](model/first-reader/) にあります。このとき使った TLAPS の build は、上流の配布が差し替わったため、今は同じ URL から取れません。
- そのあと、再現の条件を調べ直しました。証明は変えずに、TLAPS に `--stretch 4` を付けて走らせます。付けないと、機械が混んでいる時に、TLAPS 自身の内部の時間切れで落ちることがあります。Linux x86_64 では、script 一本で空の directory から四つの証明が閉じ、偽の行を一つ入れた写しは拒否されました（全部で約 5 分）。その script が [`model/reproduce-tlaps.sh`](model/reproduce-tlaps.sh) です。
- Linux ARM64 の一台では、160 回のうち 158 回が閉じました。証明が閉じなかった回はありません。残りの 2 回は、TLAPS が証明と関係なく異常終了しました。原因は分かっていません。その時はもう一度走らせます。

**公開の前に、足りないところを足しました。**

- multi-head（Head が複数ある時）の規則を二つ、固定した形の model にしました。Base から N 本の枝が出て、Merge が一つ、よその Root が一つ、という形です。TLC で尽くしたうえで（2 peer で、Root 4 枝と Publication 3 枝まで）、TLAPS で証明しました（proof obligation は 86 と 94）。peer の数と枝の数は、有限ならいくつでも構いません。受け取った集合が同じなら評価は同じになり、同じものが重ねて届いても結果は変わらず、受け取っていない Head を出すことはありません。前提を外したり結論を壊したりした 36 の変種は、どれも証明が通りませんでした。model と証明は [`model/multihead-tlaps/`](model/multihead-tlaps/) にあります。任意の形の DAG についての証明ではありません。
- 合意の証明を、peer と slot の数を固定しない形に広げました（同じ履歴で 43、独立な履歴で 70 の proof obligation）。fixture の条件を満たす有限の構成なら、どの二つの peer についても成り立ちます。任意なのは peer と slot の添字で、fixture の行と command は固定のままです。再帰的な定義三つは、中身を開かずに扱っています。
- multi-head の model と合意の証明がつながるかも調べました。Head が同じというだけでは、合意の証明の前提（同じ入力）は出てきません。反例があります。Root の名前の対応と、行の一覧、適用済みの claim を別に与えた場合に限って、つながることを証明しました（31 の proof obligation）。
- いずれ揃うか（liveness）を TLC で調べました。2 peer で、送る集合を固定し、届けるべきものはいつか届くという仮定（弱公平性）を置くと、結果はいずれ一致し、一致したままになりました。仮定を外すと反例が出ます。これは TLC での確認で、証明ではありません。
- 残りの三つの記録も repository に入れました。peer の数を固定しない証明は [`model/npeer-proofs/`](model/npeer-proofs/)、橋渡しは [`model/multihead-bridge/`](model/multihead-bridge/)、liveness は [`model/multihead-liveness/`](model/multihead-liveness/) です。証明の二つは、Linux x86_64 でもう一度走らせて、同じ数の proof obligation が閉じることを確かめました。liveness の TLC は走らせ直していません。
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

いつもの言葉に置き換えると、こうなります。

| いつもの言葉 | Licium では |
|---|---|
| user の行 | ID |
| 属性 | Key:Value の対 |
| SCIM schema、claim mapping | Definition |

決めるのは「対である」という論理の形までです。それをどの backend に置くかも、上にどの protocol を載せるかも、model からは切り離してあります。

```text
protocol   OIDC、M2M、...            差し替えられます
   |
 model     ID -> Values、Definition   Licium はここだけです
   |
backend    SQLite、flat-file、...     差し替えられます
```

いまある参照実装は製品の試作ではなく、コンセプトが動くことの確認です。Rust 実装ができたあとも、比較の oracle として残します。

## どこへ向かうの？

ここは確かめた結果ではなく、この model がどういうもので、どこへ向かうのかの話です。

**冒頭で「identity の git」と書きました。** 正確には、手本は git の次の世代にあたる jj（Jujutsu）です。git は食い違いを解くまで先へ進めませんが、jj は食い違いを履歴の中にそのまま持てます。Licium が倣ったのはそこです。

directory service は、X.500 から続く世界観の上にあります。schema が形を決める木があり、いまの値を持ち、書き換えます。Licium は、対を積み上げて書き換えません。schema も同じ対です。食い違いは消さずに持ちます。状態は保存されているものではなく、「どの Head を、どの Definition で見たか」の結果です。directory service にも変更の記録は残りますが、そこから過去の任意の時点の状態を取り出す操作はありません（消した object を戻す、backup から戻す、といった部分的な手段があるだけです）。version 管理のない共有 folder に、変更の log だけがあるのに近い形です。Licium は identity に version 管理を持ち込みます。残している履歴なら、どの時点も取り出せます。しかも中央に一つの正があるのではなく、peer がそれぞれ履歴を持ち、交換します。小ささは SQLite に、data の持ち方は git と jj に倣っています。

そこから、次のことが起きると考えています。

- **「お決まり」は、server の作り込みから data に移ります。** directory service が互いに話せるのは、同じ protocol と、決まった schema を全員が共有しているからです。Licium の store は `cn` が何かを知りません。人の schema も、SCIM の schema も、OIDC の claim も、配って版を管理できる Definition になります。git が programming 言語を知らないのと同じです。
- **directory は、store ではなく view の一つになります。** 同じ対から、LDAP の形の木も、関係の graph も、人事の名簿も、並べて出せます。LDAP は、これまでの世界との橋になります。ただし薄い橋ではありません（下に書きます）。
- **組織のあいだで、identity の data を持ち合えるようになります。** X.500 は組織をまたぐ分散 directory を設計に含んでいましたが、広まりませんでした。実際には、組織をまたいで directory を同期することは、ほとんどできていませんでした。できていたのは、login の瞬間に主張を渡す federation、相手側に作る guest の account、片方向の provisioning、そして合併のときの一度きりの移行です。履歴を交換できる store なら、合併、出向、委託のように「双方が自分を正しいと思っている」状況を、どちらかの上書きにせず、並んだ Head として持てます。
- **schema の移行が要らなくなります。** 古い対は古い Definition のまま正しく、新しい Definition は両方を読みます。あとから schema が変わっても、過去の結果は黙って読み替えられません。
- **時間が、普通の操作になります。** 「あの日の権限は何だったか」「なぜこの値なのか」「取り消す」は、あとから足す監査ではなく、store の基本の操作です。
- **書き手が人間の管理者だけではない世界に合います。** agent、device、離れた拠点がそれぞれ書き、あとで出会います。identity は秒単位の遅れを許すので、それで足ります。

代わりに手放すものもあります。「値は X です」と即答できる単純さと、全員が同じ形を見ているという安心です。store は相互運用性を持ちません。それを取り戻すのは Definition と view の慣習で、そこがこれからの設計の中心になります。LDAP のように data の形そのものを相手に見せる protocol は、OIDC のような薄い adapter では済まないはずです。それは欠点というより、世代の違いだと考えています。

積み上げて書き換えないなら、際限なく大きくなるのでは、という疑問は当然出ます。ここは考えてあります。手本は backup の restic / rustic です。data は不変で一意に定まるので、古い履歴はまとめて固め、安くて遅い置き場（cold）に移せます。手元に置くのは、いまの評価に要る分と、作り直せる index だけです。過去が要るときは、cold から取り出します。cold に移すのは、捨てることではありません。消すのは、「ここから先は残さない」と明示して決めた物だけです。何を残すか（retention）と、残さないと決めた物を実際に消すこと（prune）は、同じ一つの判断の表と裏として設計します。個人の data を消してほしいという要求も、この判断の中で扱います。監査のために残す義務とぶつかるときは、黙ってどちらかに倒さず、衝突として見せます。どの object が手元に無いのかを「無い」と分かることが、その土台です。設計の方針であって、まだ作っても試してもいません。

### このあとの予定

いまあるのは model と、それを確かめる使い捨ての参照実装（shell と SQLite）です。本物の実装は、これから Rust で書きます。

1. **いま。** コンセプトを公開して、反例を集めます。実装の前に設計を直せる、いちばん安い時期です。
2. **次。** Rust で core を書きます。Rust を選ぶのは、型で「ここまでの検査を通った値」と「まだ通っていない値」を取り違えないようにするためです。最初は参照実装の一部分だけを Rust に置き換え、残りの参照実装と同じ検査で比べます。shell の code を一行ずつ移すことはしません。
3. **その先。** 分散した Key:Value store の backend、protocol ごとの adapter、directory の形の view に進みます。古い履歴を cold に移す仕組みと retention も、ここで作ります。

日付は決めていません。

## まだ確かめていないこと

いちばん意見の欲しいところです。

- 配布物の証明は、与えられた Root の集合から始まります。Head の決まり方は、固定した二つの形でだけ証明しました。任意の形の DAG と、任意の Definition では証明していません。
- multi-head の model と合意の証明は、条件付きでしかつながっていません。Head が同じというだけでは足りません。片方がもう片方を正しく実現していること（refinement）は示していません。
- いずれ全員に届いて揃うことは、2 peer と弱公平性の仮定の下で、TLC で確かめただけです。証明はしていません。network が届けてくれることの保証でもありません。
- TLC の結果は、固定した場面ごとのものです。3 peer・各 2 slot より大きい場面は尽くしていません。
- pin（評価に使う入力を固定する指定）は、model の中では名札として固定しています。別の pin の要求でも同じになるかは未確認です。
- 証明の対象は model であり、まだ無い Rust 実装ではありません。model と実装の対応は示していません。
- 収束しない Head の Conflict をどう表すか、Conflict のときの default result をどうするかは未決です。
- 一意性の制約（同じメールを二人に持たせない、など）をどう表すかは未決です。
- LDAP、AD、SCIM からの移行は考えていません。
- 分散した Key:Value store（分散 KVS）の上で動かした結果は、まだありません。

### それでも、行けそうだと考えています

ここからは結果ではなく、見込みです。

**分散 KVS の上でも動くはずです。** model が backend に求めることの中心は三つです。不変の Object を衝突なく入れること、固定した Root を一貫して読むこと、Current（いまの先端を指す印）を条件付きで更新すること。POSIX shell と `sqlite3` だけの参照 slice がその検査を数秒で通すくらい、要求は小さいです。Spanner の文書化された機能に机上で対応づけると足りそうに見えます。ただし実機では未検証で、速度についても何も測っていません。判定には、SQLite で 83/83 だったのと同じ black-box 検査を使います。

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

**model/tlc-runs/** は、TLC の実行記録です。七つの場面の設定、出力、受領記録があります。

**model/multihead-tlaps/** は、multi-head の二つの規則の model と証明です。

**model/batches/** は、E1 から E197 までの batch ごとの記録です。

**model/EXPERIMENTS.ja.md** は、E1 から E87 までの実験の動かし方です。E88 から E197 までの script と、作業の記録（`model/reviews/`、`model/worklogs/`、公開前の TLC の出力）の一覧もここにあります。script と fixture は `model/` の直下、`model/experiments/`、`model/tdd/`、`model/six-peer-conflict/`、`model/filesystem-sync-contract/` などにあります。

**toy/licium-go-idp/** は、Go と SQLite で作った小さな OIDC の IdP です。検証用で、製品に使う物ではありません。

**model/npeer-proofs/** は、peer の数を固定しない合意の証明の記録です。

**model/multihead-bridge/** は、multi-head の model と合意の証明の、条件付きの橋渡しの記録です。

**model/multihead-liveness/** は、liveness を TLC で調べた記録です。

**model/first-reader/** は、初見の読み手による再現の記録です。うまくいかなかった最初の回も入れています。

この四つは、作業していた時の file をそのまま写したものです。directory の外を指す link は、ここではつながりません。

## 参考にしたもの

ゼロから考えたものではありません。次のものから、考え方を借りています。

- **ISO/IEC 24760-1**: identity の定義。「entity に関連する属性の集合」を、そのまま model にしました。
- **[jj](https://github.com/jj-vcs/jj)**（version 管理）: conflict を失敗ではなく一級の data として扱うこと。名前のない head が複数あってよいこと（Mercurial 由来の考え方）。
- **[restic](https://restic.net/) / [rustic](https://rustic.cli.rs/)**（backup）: 不変の data と、作り直せる index という repository の作り。足りない object を「足りない」と検出できること。
- **git**: commit と branch の先端という、graph の見方。
- **[SQLite](https://www.sqlite.org/testing.html)**: 小さく始められること。そして、test で信頼を得るという姿勢。
- **TLA+ / TLC / TLAPS**（Leslie Lamport ほか）: 実装の前に、設計そのものを検査すること。

MIT License
