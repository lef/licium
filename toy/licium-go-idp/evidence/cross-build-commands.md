# Cross-build command and receipt index

Tool: pinned executable reported `go version go1.27.4 linux/arm64`. All builds
use `GOMAXPROCS=1`, `GOFLAGS='-p=1 -mod=readonly'`, `GOTOOLCHAIN=local`,
`CGO_ENABLED=0`, `-trimpath`, and `-buildvcs=false`. Outputs were created in
fresh external temporary directories; no binary is committed. `go version -m`
was run from each output directory as `go version -m ./idp` so its retained
metadata does not include the workspace or temporary absolute path.

Post-safety final source command:

```sh
GOOS=linux GOARCH=arm64 go build -trimpath -buildvcs=false -o "$OUT/idp" ./cmd
```

Exit 0; `file` identifies a statically linked ELF 64-bit LSB AArch64 executable.
SHA-256 is in `build-linux-arm64-after-safety.sha256`, with normalized module/
build metadata in `build-linux-arm64-after-safety.version.summary.txt`. The raw
`go version -m` stdout remains locally available as `version.txt`; it has a
trailing tab emitted by the Go tool, so the committed summary trims line-end
whitespace without changing fields or values.

The first post-safety linux/amd64 attempt used `GOOS=linux GOARCH=amd64` and
was interrupted by the controller after two consecutive reads showed
`MemAvailable` below the 2500 MiB floor. Its exit 130 is an observer/resource
stop, not a compiler result; see `build-linux-amd64-after-safety.state`. After
the resource gate recovered, a fresh linux/amd64 build succeeded (exit 0),
producing a static x86-64 ELF. Its neutral file observation, digest, and
normalized module/build metadata are in `build-linux-amd64-resume-01/`. The
raw `command.txt` and `file.txt` in that local working directory contain a
temporary output path and are excluded from the retained checkpoint. The
initial arm64 command run from a temporary directory before locating the
module exited before compilation with “go.mod file not found”; its raw
bootstrap receipt is `build-linux-arm64.*`.

A darwin/arm64 build was started only after two spaced readings showed at
least 3200 MiB available and full memory PSI at zero. As the remaining C Java
job ran, available memory fell toward the shared floor; the controller
interrupted that first build (exit 130). This is an observer/resource stop,
not a compiler result; its attempt and stop conditions remain recorded in
`build-darwin-arm64-resume-01/`.
The earlier successful arm64 artifact `build-linux-arm64-final.*` predates the
HTML/path-safety fixes and is not counted as a final-source receipt.

Post-reboot restoration: the previous temporary toolchain was gone, while
the module and build caches remained. Official go.dev release metadata listed
`go1.27.4.linux-arm64.tar.gz` with SHA-256
`3392582988a273a87ab5043ee1b2c9c17a2c3c00580bf9326c47a2e0aaaeac92`. The
archive was downloaded over HTTPS from go.dev (redirecting to dl.google.com),
its exact digest was checked before extraction into a fresh private cache, and
the restored executable reported `go version go1.27.4 linux/arm64`. The
restoration details are in `toolchain-go1.27.4-restoration.txt`.

After two spaced readings showed at least 3200 MiB available with full memory
PSI at zero and no other heavy job active, one `darwin/arm64` build was run
with the pinned toolchain, `GOTOOLCHAIN=local`, `GOPROXY=off`,
`GOSUMDB=off`, and one worker. It succeeded (exit 0), producing a Mach-O
64-bit arm64 executable. Its SHA-256 and normalized module/build metadata are
in `build-darwin-arm64-resume-02/`. This was the single post-reboot retry; no
further target build is pending.

The build invocations were:

```sh
GOMAXPROCS=1 GOFLAGS='-p=1 -mod=readonly' GOTOOLCHAIN=local GOPROXY=off GOSUMDB=off \
  GOOS=darwin GOARCH=arm64 CGO_ENABLED=0 go build -trimpath -buildvcs=false -o "$OUT/idp" ./cmd
```
