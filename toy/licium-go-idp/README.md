検証用の toy。production で使わない。conformance の認定は受けていない

固定した合成 fixture を使う小さな OIDC OP + RP demo です。RP と OP の protocol 処理は
選定済み [ZITADEL OIDC library](https://github.com/zitadel/oidc) に任せます。Go 1.26 以上が必要です。

モジュール directory から一つの binary を build し、SQLite file と一緒に loopback で起動します。

```sh
cd toy/licium-go-idp
CGO_ENABLED=0 go build -trimpath -o licium-go-idp ./cmd
./licium-go-idp -listen 127.0.0.1:8080 -db ./toy.sqlite -trace ./trace.jsonl
```

ブラウザで `http://127.0.0.1:8080/demo/` を開くと固定の合成 user を選び、authorization code + PKCE
(S256) の local flow を実行します。既定 listen address は `127.0.0.1:8080` で、loopback 以外は拒否します。
起動時に固定 fixture を idempotently seed します。SQLite file、RSA signing key、AES key、PKCE cookie key は
各ローカル起動用です。key は disk に保存しません。`-trace` は受信・評価の JSONL を mode 0600 で作ります。
`-trace` の file は新規で、database と別の path にしてください。既存 trace file や同一 path は変更前に拒否します。

画面に出る subject と values は固定 fixture の表示専用です。Strict conflict は認可根拠・権限判定では
ありません。trace には OIDC session/code/token の内容、key、時刻、host 名を記録しません。

検査状況は [RESULT](RESULT.ja.md)、engine/source boundary は [DESIGN](DESIGN.ja.md)、
module/license inventory は [DEPENDENCIES](DEPENDENCIES.md)、trace 再生は
[tracecheck](tracecheck/README.md) を参照してください。OIDC conformance suite、攻撃耐性、鍵管理の
production 適性は検査していません。
