# Live bounded TLC replay / TLC による有界な再実行

From the [artifact root](../README.md) on Linux ARM64, with `out` set to an
absolute path of an existing writable directory:

```sh
sh tlc/provision.sh "$out/tools"
JAVA_HOME="$out/tools/jre" TLC_JAR="$out/tools/tlc.jar" sh tlc/run.sh "$out/tlc"
```

Both output directories must be new. Provisioning downloads only the two
entries in [tools.tsv](tools.tsv), verifies their SHA-256 digests, and installs
nothing system-wide. Supply the exact local archives instead with
`sh tlc/provision.sh "$out/tools" JRE_ARCHIVE TLC_JAR`. Provisioning needs
GNU-compatible core utilities, tar, gzip, and (only for downloads) curl and
CA certificates. Replay is offline and also needs awk and util-linux prlimit.
It checks Temurin 17.0.20.1+1 and the exact tla2tools 1.7.4 JAR.

The four modules and fourteen configs are pinned in
[source.sha256](source.sha256); [cases.tsv](cases.tsv) records expected
observations. Replay uses one worker, fingerprint index 0 and seed 1.
Per-case limits include a 512 MiB heap, 2 GiB process address space,
600 CPU seconds and a 900-second wall-clock timeout with a five-second grace
period. Each case gets its own state directory and stdout, stderr and exit
records. The runner stops on the first mismatch.

N must finish with both invariants and an empty queue. The thirteen H/M
cases must stop at their specified invariant violation and terminal action
with status 12. Those are witnesses, not completed searches. The final line
is `PASS P4 TLC primary14 (14/14)` if all observations match.
Timing and full logs are not compared. No implementation correctness or
reproduction of the private custody workflow follows from these checks.

Linux ARM64 上で [ルートの README](../README.md) に従い、既存の書き込み
可能なディレクトリの絶対パスを `out` に設定して、上のコマンドを実行
してください。ツール取得時だけネットワークが必要です。取得済みの
ファイルを使う場合も、固定された SHA-256 と一致する必要があります。
再実行では N のみが2つの不変条件を満たして探索を完了します。残りの
13件は意図した不変条件違反で停止することを照合するもので、探索完了
ではありません。実装の正しさや内部の証拠管理手順を示す結果でも
ありません。
