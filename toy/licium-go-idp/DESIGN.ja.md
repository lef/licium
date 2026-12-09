---
Type: DESIGN
Updated: 2026-12-05
Status: draft
Tags: licium, toy, oidc, sqlite, trace
Description: Versions 二枝の固定 fixture と既存 OIDC engine の境界。選定時の仮定と実装後の証跡を区別する。
---

# Go/SQLite toy IdP の設計

対象は [依頼 B](../../publication/pre-publication-verification-requests/REQUEST-2.ja.md) の
`90e18f3f` 以降の版。独自に OIDC OP/RP を書かない。

## Engine 選定（2026-12-05、実装前の比較）

以下の「未検査」は選定時点の記録。採用後は ZITADEL adapter を実装し、`CGO_ENABLED=0` で Linux/arm64・Linux/amd64・Darwin/arm64 のビルドが通った。[実装後の test・trace・target 別結果](RESULT.ja.md)を参照。実ログインを確認したのは Linux/arm64 で、他の二対象はビルドのみ。採用しなかった engine がこの設定で動くかは検査していない。

| 候補 | storage の差替え・cgo | license と保守 | OpenID Foundation の認定一覧 |
|---|---|---|---|
| [ZITADEL OIDC v3.53.2](https://github.com/zitadel/oidc/releases/tag/v3.53.2) | [op.Storage](https://github.com/zitadel/oidc/blob/v3.53.2/pkg/op/storage.go) に認証・キー・主体情報のアダプタを渡せる。同モジュールに既存 `rp`。タグ構成と全体の `CGO_ENABLED=0` build は未検査。 | [Apache-2.0](https://github.com/zitadel/oidc/blob/v3.53.2/LICENSE)。タグ公開 2026-12-01。機能レビューの余力に制限がある旨を [README](https://github.com/zitadel/oidc/blob/v3.53.2/README.md) に明記。 | [Basic RP / Config RP](https://openid.net/certification/certified-openid-relying-parties-profiles/) に CAOS OIDC v0.15.7。現在の Go OP の認定は未確認。[Basic OP の ZITADEL 1.53.1](https://openid.net/certification/certified-openid-providers-profiles/) は別製品。 |
| [Ory Fosite v0.49.0](https://github.com/ory/fosite/releases/tag/v0.49.0) | [差替え可能な永続化](https://github.com/ory/fosite/blob/v0.49.0/storage/memory.go)。[README](https://github.com/ory/fosite/blob/v0.49.0/README.md) は独自のアプリ側認証・session・一部 OIDC 機能の実装が必要と明記。Go SDK だがこの構成で cgo なしの実ビルドは未確認。 | [Apache-2.0](https://github.com/ory/fosite/blob/v0.49.0/LICENSE)。確認時の最新タグは 2024-12-12、GitHub の最終 push 表示は 2025-11-20。 | [OP 一覧](https://openid.net/certification/certified-openid-providers-profiles/) に ORY Hydra v1.0.0。Fosite 単体は未確認。 |
| [Dex v2.46.1](https://github.com/dexidp/dex/releases/tag/v2.46.1) | [storage](https://dexidp.io/docs/configuration/storage/) と認証 connector を持つ独立したサービス。公式 [Dockerfile](https://github.com/dexidp/dex/blob/v2.46.1/Dockerfile) は `CGO_ENABLED=1`。採用候補の cgo なし SQLite 構成は未確認。 | [Apache-2.0](https://github.com/dexidp/dex/blob/v2.46.1/LICENSE)。タグ公開 2026-10-21。 | [OP 一覧](https://openid.net/certification/certified-openid-providers-profiles/) で Dex 単体は未確認。 |

ZITADEL OIDC を選ぶ。OP の主体情報への接続面が明示され、RP にも同一の既存ライブラリを
使えるため。認定の有無はこの toy の適合性を決めない。

## Store と trace

[MultiHead.tla](../../model/prepublic-multihead/MultiHead.tla) と
[規則](../../model/prepublic-multihead/RULES.ja.md) の **Versions/Roots (E74/E76)**、
BranchCount=2 を選ぶ。Root と Fact の別配送による未完了、Head 並立時の strict conflict、
compatible の別結果を一つの固定 fixture で観察できる。Published Known Heads (E44/E45) の
Authority、Trust、attestation、Publication、推移的な ancestor 除外は実装しない。

SQLite の各 file に `roots`、`root_parent`、`root_member`、`pair`。base Root/Fact = 0 は初期化に含む。
Root 1/2 は親 0 を、merge Root 3 は親 1、2 を持つ。Fact 1/2 は中立の `change` キーに対する
合成値 `grant`/`retract`。ID を受け取ると固定 fixture の bytes を挿入する。任意 bytes の入力、
同じ ID で異なる bytes の扱い、永続ファイルの外部改変は対象外。Root の直接の親だけを除外し、
すべての Head の member が揃うまでは rows を返さない。二つの status と witness は別々に残す。

`Receive` は一取引で受信と結果の読出しを行う。`Evaluate` は同じ投影を読み取るだけ。
共有 `Recorder` の指定時に成功した観測を JSON Lines で記録する。受信と読取りの順は recorder が
直列化する。全行に `store` (D/E)、`op`、`result`、受信行だけに `event` (kind/id)。
`result` は `heads`、`basis`、`rows`、`strict`、`compatible`、`conflictWitness`。ID/組は数値順。
SQLite commit 後の writer 障害は trace 失敗（入力 rollback や crash-safe 保証ではない）。
空の file から始めた synthetic 実行だけを再生する。trace に fact の値、鍵、認証情報、時刻を含めない。

## 上位 adapter と制限

`adapter` は `op.Storage` を実装し、公開 surface は `store.Repository.Evaluate` 一つだけにする。
認証 request、code、token mapping、RSA signing key、AES crypto key はプロセス memory のみ。
固定 client・完全一致 redirect URI・`openid` 単独 scope・authorization code・PKCE S256 以外を拒否し、
利用者選択は固定 fixture subject のみ。token 作成時の `Evaluate` 一回で受信結果を freeze し、同じ
`licium_values` を ID Token と UserInfo に渡す。issuer が違うと OIDC subject は別スコープであり、
同じ `sub` 文字列は一般に同一人物の証拠ではない。strict Conflict を認可成功の根拠には使わず、
compatible complete な観測だけをこの toy の token 発行条件とする。

HTTP は loopback listen のみ。ZITADEL router の discovery、authorize、authorize callback、token,
userinfo、JWKS だけを外部に出す。refresh、client credentials、JWT-profile、token exchange、device,
introspection、revocation、end-session はこの adapter/allowlist では利用しない。client は code のみ、
request object は無効。ただし v3.53.2 の discovery 実装は `implicit` grant と `id_token` / `id_token token`
response type を固定広告する。Code challenge methods の広告は S256 のみ。ここは実際の engine
metadata と fixed client policy の不一致として残し、conformance 適合とは扱わない。

ZITADEL の `op.Storage.SignatureAlgorithms(context.Context) ([]jose.SignatureAlgorithm, error)` と
`op.Storage.GetKeyByIDAndClientID(...)(*jose.JSONWebKey, error)`、`op.Key` の公開 port は
engine closure 内の `go-jose/v4` 型を返す。adapter は exported method expression から generic
type parameter を推論し、その必要な port だけを実装するため go.mod に JOSE を direct dependency
として置かない。`go-jose/v4` は ZITADEL の indirect closure と license inventory には残るが、
独立した protocol/crypto implementation を選んでいない。direct requirements は engine と cgo-free
SQLite driver の二つ。

RP 側は同一 repository の `rp.AuthURLHandler` / `rp.CodeExchangeHandler` /
`rp.UserinfoCallback` を使用する。独自の OAuth/OIDC parser や token verifier は実装しない。
