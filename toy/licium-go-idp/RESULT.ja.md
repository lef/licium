---
Type: EVIDENCE
Updated: 2026-12-05
Status: draft
Tags: licium, toy, oidc, sqlite, trace
Description: 固定 Versions/Roots fixture の Go/SQLite OIDC demo と一実行の model 照合。
---

# B: 実装・検証結果

これは固定した合成 fixture の非 production demo であり、安定仕様、full Contextus 適合、OIDC
conformance、security review を主張しない。選定・境界・engine metadata の既知制約は
[DESIGN](DESIGN.ja.md)、locked module/license graph は [DEPENDENCIES](DEPENDENCIES.md) を参照。

## 別プロセスでも同じ主体・claimを返したか

**返した。** [TestIndependentOPProcesses](cmd/process_e2e_test.go) は同じテスト実行ファイルを別々の子プロセスとして順に起動する。各子は自分のSQLiteとloopback OP/RPを作り、四つのfixture変更をDには正順、Eには逆順で受信させてから、実際の認可コード＋PKCEログインを完了する。両方とも主体は `fixture-subject`、ID tokenとUserInfoの属性値はともに `["grant","retract"]`、refresh tokenなし。子は各値を独立に期待値と比較し、親も二つの結果を比較する。これはOP間のfederation、二プロセスの同時稼働、鍵や署名の一般的な正しさの検査ではない。

|今回のコマンド|実測|
|---|---|
|`go test -count=1 ./...`|[adapter・cmd・storeの3件がok](evidence/process-test-01/stdout)、[終了0](evidence/process-test-01/exit)、stderr 0バイト、9秒。テスト結果キャッシュを使わず、ビルドキャッシュは許容した。出力はpackage単位で、子のtokenや全会話ログは保存しない。|
|`go vet ./...`|[終了0](evidence/process-vet-01/exit)、[stdout](evidence/process-vet-01/stdout)・[stderr](evidence/process-vet-01/stderr)ともに0バイト、2秒。|

[同じ入力](evidence/process-test-01/inputs.sha256)であることを両回とも読戻した。既存の固定Go 1.27.4、Linux/arm64、CGOなし、依存のdownloadなし。1件ずつの専用scopeで試験とvetのpeakはそれぞれ426,967,040／47,702,016バイト、いずれもhigh/max/OOMイベント0、終了時swap 0。[実行器](evidence/run-process-check.sh)は各生streamを別々に保存する。以下の16操作TLC照合は既存の共有recorderを使った別の実行であり、この二子のtraceを結合して再照合したものではない。

## Store / trace

規則は `MultiHead.tla` の Versions/Roots (E74/E76) と BranchCount=2。
Root(1/2) は base 0 を親に持ち、Root(3) は 1/2 を親に持つ。変更の値は `change=grant` と
`change=retract`。Known Heads の Published (E44/E45) を含む authorization・trust・attestation・
publication 動作は実装しない。

| Go 操作 | model 対応 | trace/check の扱い |
|---|---|---|
| `Receive(event)` | 既受信なら `Repeat(p,e)`、未受信なら `New(p,e)` | event と全 result fields を一行で照合 |
| `Evaluate()` | model inbox を変えない同一 observation step | 観測 result が model の同じ state と一致することを照合 |
| DB 初期化の base 0 | `Init` | trace 外。照合は新規 SQLite file からの実行 |
| OIDC request/code/session/token/signature/userinfo | model 外 | Trace には protocol state・secret・時刻・host を含めない |

`evidence/trace.jsonl` は commit `2eae131f` の pre-demo two-store integration から保存した raw trace
(16 行、SHA-256 `81a0d32db75a9f32474e099f52c876a6eabf1108c83243cbd8d461f45dd86b30`)。この記録は D/E
という別 SQLite file・別 OP handler に対し、D が root/fact/root/fact、E が fact/root/root/fact の
順に受信し、重複受信、各 login-time Evaluate、Root(3) merge、merge 後 Evaluate を行う。
各 login で既存 RP library が ID Token と UserInfo の同じ fixture claim を検証する。両 issuer が
異なるため等しい `sub` 文字列は同一の OIDC issuer-scoped identity の証明ではない。test は二つの
HTTP server handler を一つの test process で起動し、別 SQLite file を使う。OS process 二つを
spawn した証拠ではない。

Pinned TLC/JRE と source/hash、command、全生 stdout/status は
`tracecheck/runs/actual-006/` に保存した。source `MultiHead.tla` と copy の SHA-256 はともに
`2d973ad45d9bcce8735d4629a1bc500e8edda3fe15e2da6847925ce629c3f2c6`。16 operation 全件後に
cursor が終端へ進み、TLC は exit 0、18 states generated / 17 distinct states found / queue empty、
No error で完了した。二つの別々な一行結果改変 (incomplete status を conflict に変更、login
observation に未受信 Head 99 を加算) はそれぞれ exit 11 / `Deadlock reached`。イベント multiset
を保って D の二イベントを swap し旧 result を維持した対照も deadlock。未知 field と重複 JSON key
は TLC 起動前に拒否した。試行履歴と parser/harness の中間失敗分類は
[`tracecheck-attempts.md`](evidence/tracecheck-attempts.md)。

この TLC 結果が示すのは、**この一件の記録された実行**が選択 model の許す振る舞いであり、指定した
破損例が照合を通らないことだけ。store 実装の全実行が model に従うこと、認証の正しさ、claim の
意味的な承認を証明しない。

## OIDC demo / checks

CLI は固定 fixture を seed し loopback のみで listen する。`/demo/` の first-party RP は同じ ZITADEL
`rp` library を使い、ephemeral PKCE cookie key を利用する。選択画面の query text は HTML template
で escape。trace file は新規作成のみで、SQLite と同一 resolved path は refuse する。focused smoke
は `/demo/` から RP discovery、code+PKCE、UserInfo まで辿り、single-branch `grant` だけを表示して
`retract` や token 値を出さず、strict conflict は権限決定ではない文を含むことを検査する。

Go 1.27.4 linux/arm64、`CGO_ENABLED=0`, `GOMAXPROCS=1`, `GOFLAGS='-p=1 -mod=readonly'` で
post-safety `go test -count=1 ./...` は exit 0 (`evidence/go-test-final.*`)、`go vet ./...` は
exit 0 (`evidence/go-vet-final.*`)。Focused demo / escaping / path-collision tests は
`evidence/demo-safety-final.*` にある。

| Target / state | Result |
|---|---|
| `linux/arm64`, post-safety source, `CGO_ENABLED=0`, `-trimpath` | build exit 0; static AArch64 ELF; normalized `go version -m` metadata and SHA-256 under `evidence/build-linux-arm64-after-safety.*` |
| `linux/amd64`, post-safety source | resumed build exit 0; static x86-64 ELF; SHA-256 and normalized module/build metadata under `evidence/build-linux-amd64-resume-01/` |
| `darwin/arm64`, post-safety source | first one-worker attempt stopped at the shared memory guard (observer exit 130, not a compiler result); after restoring the exact pinned Go toolchain, one offline retry succeeded and produced a Mach-O arm64 executable. SHA-256 and normalized module/build metadata are under `evidence/build-darwin-arm64-resume-02/` |

An earlier target-setup command was run outside the module and exited before build (`build-linux-arm64.*`); a
successful pre-safety arm64 build is retained separately as `build-linux-arm64-final.*` and is not substituted
for the post-safety receipt. The original amd64 attempt was stopped below the 2500 MiB guard; the later clean
resume is the successful receipt above. The first darwin attempt was also interrupted by shared memory
pressure; the single guarded retry after toolchain restoration passed offline. All three requested final-source
targets now have successful receipts. The commands below record the cross-build invocations; each used a fresh
external output directory and a single compile worker.

```sh
GOMAXPROCS=1 GOFLAGS='-p=1 -mod=readonly' GOTOOLCHAIN=local \
  GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -buildvcs=false -o "$OUT/idp" ./cmd
GOMAXPROCS=1 GOFLAGS='-p=1 -mod=readonly' GOTOOLCHAIN=local \
  GOOS=darwin GOARCH=arm64 CGO_ENABLED=0 go build -trimpath -buildvcs=false -o "$OUT/idp" ./cmd
```

No OIDC conformance suite, security-attack test, production key handling, or general-purpose login was run.
The demo is restricted to a fixed synthetic user/client/scope and is not a production identity provider.

## 依頼 B 手順2：store の test-first の記録

開発中の記録は `git show fe5b820705f9100de5522f393e64e2ec8d56c475:toy/licium-go-idp/RESULT.ja.md` の14–18行。
テストを先に置いた後、`CGO_ENABLED=0 go test -count=1 ./store` は **store の実装ファイルがまだないため**失敗し、実装後に同じコマンドで終了 0 と記録している。
この RED は assertion の不一致ではない。これは当時の開発記録であり、独立した RED の生ログ、数値終了値、テストだけの先行コミットは確認できていない。

[store のテスト](store/store_test.go)では、`TestSameCutAndDuplicate` が別々の SQLite に異なる順で同じ集合を入れた結果と、同じイベントを再受信した結果を比較する。
`TestNoPhantomOrPartialRows` は fact だけが届いた時点で未受信の Root が head に現れないことを検査する。
これらを含む最終版の [全 package の出力](evidence/go-test-final.stdout)と[終了値](evidence/go-test-final.exit)は保存済み。今回の照合でテストは再実行していない。
