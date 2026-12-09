---
Type: INVENTORY
Updated: 2026-12-05
Status: draft
Tags: licium, toy, dependencies, go, licenses
Description: Go module graph versions and source-license audit for the toy IdP.
---

# Dependency inventory

This inventory is for the non-production toy only. It does not assert license
compatibility for a distribution or binary; retain each dependency's license
and notices when distributing.

## Basis and limits

The final module graph was queried from this module with Go `go1.27.4 linux/arm64`,
`GOTOOLCHAIN=local`, and `go list -m all`, after the code owner ran `go mod tidy`
to record the adapter's public signature imports. The proxy and checksum
database were the official Go services, and the audit Go module/cache
directories were isolated from the user's normal cache. This audit did not
change the repository's `go.mod` or `go.sum`. The result was 62 modules total:
this local main module and 61 external modules below. The graph includes
requirements brought in by dependency module metadata, including modules not
necessarily imported by this program.

The source owner finalized `go.mod` at commit `301eefaf`; `go-jose` is an
indirect requirement (it remains in the resolved graph). Unit tests and `go
vet` passed according to the committed owner receipts. Final-source Linux
arm64 and amd64 builds have exit-0 receipts described below. The later amd64
retry supersedes the earlier resource-stop attempt for build success, while
that original attempt remains preserved in the evidence. A later final-source
Darwin/arm64 build also has an exit-0 receipt; its module metadata is listed
below. The earlier Darwin observer-stop receipt remains preserved. No
linker-level closure is inferred from build metadata.

License identifiers below were read from each exact version's source license
file (`LICENSE`, or `LICENSE.txt` where noted). For the 12 graph-only modules
whose source was not already cached, the exact-version module ZIP was fetched
from the official Go module proxy outside the repository and `go mod download`
validated its hashes with `sum.golang.org`; the repository's `go.sum` was not
changed. No license was inferred from a project name or a different version.

`go list -deps` for `./cmd` was queried with `GOOS=linux`, `CGO_ENABLED=0`, on
both `GOARCH=arm64` and `GOARCH=amd64`. It returned the same 26 external
module package dependencies on both targets (listed below). Final-source
Linux artifact metadata reports the same 26 module name/version pairs in
both successful builds. This is package/build metadata, not proof that every
package contributes code after linker dead-code elimination; the table's
linker-level column therefore remains **unverified**.

## Modules in the `go.mod` requirement set

`Direct` and `Indirect` reflect the current `go.mod`. All versions are exact
module versions selected by the file.

| Module | Version | Requirement | License | Linker-level inclusion |
|---|---|---|---|---|
| `github.com/zitadel/oidc/v3` | `v3.53.2` | Direct | Apache-2.0 | Unverified |
| `modernc.org/sqlite` | `v1.64.0` | Direct | BSD-3-Clause | Unverified |
| `github.com/bmatcuk/doublestar/v4` | `v4.10.7` | Indirect | MIT | Unverified |
| `github.com/cespare/xxhash/v2` | `v2.3.0` | Indirect | MIT | Unverified |
| `github.com/dustin/go-humanize` | `v1.1.0` | Indirect | MIT | Unverified |
| `github.com/go-chi/chi/v5` | `v5.5.0` | Indirect | MIT | Unverified |
| `github.com/go-jose/go-jose/v4` | `v4.1.9` | Indirect | Apache-2.0 | Unverified |
| `github.com/go-logr/logr` | `v1.4.4` | Indirect | Apache-2.0 | Unverified |
| `github.com/go-logr/stdr` | `v1.2.2` | Indirect | Apache-2.0 | Unverified |
| `github.com/google/uuid` | `v1.6.0` | Indirect | BSD-3-Clause | Unverified |
| `github.com/gorilla/securecookie` | `v1.1.2` | Indirect | BSD-3-Clause | Unverified |
| `github.com/mattn/go-isatty` | `v0.0.24` | Indirect | MIT | Unverified |
| `github.com/muhlemmer/gu` | `v0.3.1` | Indirect | Unlicense | Unverified |
| `github.com/muhlemmer/httpforwarded` | `v0.1.0` | Indirect | BSD-3-Clause | Unverified |
| `github.com/ncruces/go-strftime` | `v1.1.0` | Indirect | MIT | Unverified |
| `github.com/remyoudompheng/bigfft` | `v0.0.0-20230129092748-24d4a6f8daec` | Indirect | BSD-3-Clause | Unverified |
| `github.com/rs/cors` | `v1.11.1` | Indirect | BSD-3-Clause | Unverified |
| `github.com/zitadel/schema` | `v1.3.2` | Indirect | BSD-3-Clause | Unverified |
| `go.opentelemetry.io/auto/sdk` | `v1.2.1` | Indirect | Apache-2.0 | Unverified |
| `go.opentelemetry.io/otel` | `v1.46.0` | Indirect | Apache-2.0 | Unverified |
| `go.opentelemetry.io/otel/metric` | `v1.46.0` | Indirect | Apache-2.0 | Unverified |
| `go.opentelemetry.io/otel/trace` | `v1.46.0` | Indirect | Apache-2.0 | Unverified |
| `golang.org/x/oauth2` | `v0.38.0` | Indirect | BSD-3-Clause | Unverified |
| `golang.org/x/sys` | `v0.49.0` | Indirect | BSD-3-Clause | Unverified |
| `golang.org/x/text` | `v0.44.0` | Indirect | BSD-3-Clause | Unverified |
| `modernc.org/libc` | `v1.80.1` | Indirect | BSD-3-Clause | Unverified |
| `modernc.org/mathutil` | `v1.7.1` | Indirect | BSD-3-Clause | Unverified |
| `modernc.org/memory` | `v1.12.1` | Indirect | BSD-3-Clause | Unverified |

## Additional modules resolved by `go list -m all`

These are in the resolved module graph but are not explicit requirements in the
current `go.mod`. They are listed so the graph's transitive and other
metadata-reached modules are visible. A graph-only module is not thereby
claimed to be linked into the selected target.

| Module | Version | License | Linker-level inclusion |
|---|---|---|---|
| `cloud.google.com/go/compute/metadata` | `v0.3.0` | Apache-2.0 | Unverified |
| `github.com/davecgh/go-spew` | `v1.1.1` | ISC | Unverified |
| `github.com/golang/mock` | `v1.6.0` | Apache-2.0 | Unverified |
| `github.com/google/go-cmp` | `v0.7.0` | BSD-3-Clause | Unverified |
| `github.com/google/go-github/v31` | `v31.0.0` | BSD-3-Clause | Unverified |
| `github.com/google/go-querystring` | `v1.2.0` | BSD-3-Clause | Unverified |
| `github.com/google/gofuzz` | `v1.2.0` | Apache-2.0 | Unverified |
| `github.com/google/pprof` | `v0.0.0-20261016150608-1facf8f91b50` | Apache-2.0 | Unverified |
| `github.com/hashicorp/golang-lru/v2` | `v2.0.7` | MPL-2.0 | Unverified |
| `github.com/jeremija/gosubmit` | `v0.2.8` | MIT | Unverified |
| `github.com/kr/pretty` | `v0.3.1` | MIT | Unverified |
| `github.com/kr/text` | `v0.1.0` | MIT | Unverified |
| `github.com/pmezard/go-difflib` | `v1.0.0` | BSD-3-Clause | Unverified |
| `github.com/rogpeppe/go-internal` | `v1.14.1` | BSD-3-Clause | Unverified |
| `github.com/stretchr/testify` | `v1.12.1` | MIT | Unverified |
| `go.yaml.in/yaml/v3` | `v3.0.5` | MIT | Unverified |
| `golang.org/x/crypto` | `v0.53.0` | BSD-3-Clause | Unverified |
| `golang.org/x/mod` | `v0.42.0` | BSD-3-Clause | Unverified |
| `golang.org/x/net` | `v0.55.0` | BSD-3-Clause | Unverified |
| `golang.org/x/sync` | `v0.25.0` | BSD-3-Clause | Unverified |
| `golang.org/x/tools` | `v0.52.0` | BSD-3-Clause | Unverified |
| `gopkg.in/check.v1` | `v1.0.0-20201130134442-10cb98267c6c` | BSD-3-Clause | Unverified |
| `gopkg.in/yaml.v3` | `v3.0.1` | MIT / Apache-2.0 by file | Unverified |
| `modernc.org/cc/v4` | `v4.30.6-0.20261101114202-1b9d1a076f6b` | BSD-3-Clause | Unverified |
| `modernc.org/ccgo/v4` | `v4.38.1` | BSD-3-Clause | Unverified |
| `modernc.org/fileutil` | `v1.4.0` | BSD-3-Clause | Unverified |
| `modernc.org/gc/v2` | `v2.6.5` | BSD-3-Clause | Unverified |
| `modernc.org/gc/v3` | `v3.2.0` | BSD-3-Clause | Unverified |
| `modernc.org/goabi0` | `v0.2.0` | BSD-3-Clause | Unverified |
| `modernc.org/opt` | `v0.2.0` | BSD-3-Clause | Unverified |
| `modernc.org/sortutil` | `v1.2.1` | BSD-3-Clause | Unverified |
| `modernc.org/strutil` | `v1.2.1` | BSD-3-Clause | Unverified |
| `modernc.org/token` | `v1.1.0` | BSD-3-Clause | Unverified |

### Package and target artifact module sets

These 26 external module versions occur in `go list -deps ./cmd` for both
`linux/arm64` and `linux/amd64` with `CGO_ENABLED=0`. The `go version -m`
metadata embedded in each successful final-source Linux artifact reports the
same exact module name/version set. The other 35 external modules in the
61-module graph are not reported in either Linux artifact's metadata. The
final-source Darwin/arm64 artifact reports 28 external module pairs: those
same 26 plus `github.com/mattn/go-isatty v0.0.24` and
`github.com/ncruces/go-strftime v1.1.0`. The graph-only remainder is 35 for
each Linux artifact and 33 for Darwin. Darwin's package import closure was
not independently queried. This does not assert that metadata-listed modules
all contribute linked code after dead-code-elimination.

Committed receipt paths and SHA-256 values (all paths repository-relative):

| Target | Exit receipt | Artifact hash receipt | `go version -m` summary | Result |
|---|---|---|---|---|
| `linux/arm64` | `toy/licium-go-idp/evidence/build-linux-arm64-after-safety.exit` (0) | `toy/licium-go-idp/evidence/build-linux-arm64-after-safety.sha256` (`e6d8e0fb3a9be398d8d6ebd80e169c89d3b0c81698cb71905893f1b0e373bc3e`) | `toy/licium-go-idp/evidence/build-linux-arm64-after-safety.version.summary.txt` | Successful final-source static Linux artifact; metadata reports 26 external modules below |
| `linux/amd64` | `toy/licium-go-idp/evidence/build-linux-amd64-resume-01/exit` (0) | `toy/licium-go-idp/evidence/build-linux-amd64-resume-01/sha256.txt` (`1870e3700e7c99ff90adc8aaa1f3b1d1a211836bd38b733e1016d73fb34b8371`) | `toy/licium-go-idp/evidence/build-linux-amd64-resume-01/version.summary.txt` | Successful final-source static Linux artifact; metadata reports the same 26 external modules below |
| `darwin/arm64` | `toy/licium-go-idp/evidence/build-darwin-arm64-resume-02/exit` (0) | `toy/licium-go-idp/evidence/build-darwin-arm64-resume-02/sha256.txt` (`9aa86686388575f79aa06f11c585a787efc75009d207fabf0cafe4f498ffb15e`) | `toy/licium-go-idp/evidence/build-darwin-arm64-resume-02/version.summary.txt` | Successful final-source Mach-O artifact; metadata reports 28 external modules |

The earlier Darwin/arm64 observer-stop receipt remains at
`toy/licium-go-idp/evidence/build-darwin-arm64-resume-01/exit` (130), with
stop state in `toy/licium-go-idp/evidence/build-darwin-arm64-resume-01/state.txt`.
It is superseded for build outcome by the successful receipt above, not
deleted or rewritten. Earlier failed/interrupted Linux receipts likewise
remain intact and are not replaced by successful retries.

```text
github.com/bmatcuk/doublestar/v4 v4.10.7
github.com/cespare/xxhash/v2 v2.3.0
github.com/dustin/go-humanize v1.1.0
github.com/go-chi/chi/v5 v5.5.0
github.com/go-jose/go-jose/v4 v4.1.9
github.com/go-logr/logr v1.4.4
github.com/go-logr/stdr v1.2.2
github.com/google/uuid v1.6.0
github.com/gorilla/securecookie v1.1.2
github.com/muhlemmer/gu v0.3.1
github.com/muhlemmer/httpforwarded v0.1.0
github.com/remyoudompheng/bigfft v0.0.0-20230129092748-24d4a6f8daec
github.com/rs/cors v1.11.1
github.com/zitadel/oidc/v3 v3.53.2
github.com/zitadel/schema v1.3.2
go.opentelemetry.io/auto/sdk v1.2.1
go.opentelemetry.io/otel v1.46.0
go.opentelemetry.io/otel/metric v1.46.0
go.opentelemetry.io/otel/trace v1.46.0
golang.org/x/oauth2 v0.38.0
golang.org/x/sys v0.49.0
golang.org/x/text v0.44.0
modernc.org/libc v1.80.1
modernc.org/mathutil v1.7.1
modernc.org/memory v1.12.1
modernc.org/sqlite v1.64.0
```

The Darwin/arm64 artifact metadata has exactly two additional module entries
compared with that Linux set:

```text
github.com/mattn/go-isatty v0.0.24
github.com/ncruces/go-strftime v1.1.0
```

For `gopkg.in/yaml.v3@v3.0.1`, the root `LICENSE` assigns MIT to
`apic.go`, `emitterc.go`, `parserc.go`, `readerc.go`, `scannerc.go`,
`writerc.go`, `yamlh.go`, and `yamlprivateh.go`; it assigns Apache-2.0 to the
remaining project files. Its `NOTICE` also records Canonical Ltd. copyright.
The other rows use the license named by their exact-version root `LICENSE` (or
`LICENSE.txt`). No SPDX-License-Identifier marker was present in the 12
previously uncached module source trees; the declared license files, not a
heuristic or SPDX scan result, are the basis for those identifiers.

The Go proxy ZIP hashes below are the values returned by `go mod download -json`
for those 12 exact-version modules, with checksum database verification. They
are recorded here because some graph-only source ZIPs do not have a source hash
in the repository's `go.sum`:

| Module@version | Go module ZIP checksum |
|---|---|
| `cloud.google.com/go/compute/metadata@v0.3.0` | `h1:Tz+eQXMEqDIKRsmY3cHTL6FVaynIjX2QxYC4trgAKZc=` |
| `github.com/davecgh/go-spew@v1.1.1` | `h1:vj9j/u1bqnvCEfJOwUhtlOARqs3+rkHYY13jYWTU97c=` |
| `github.com/golang/mock@v1.6.0` | `h1:ErTB+efbowRARo13NNdxyJji2egdxLGQhRaY+DUumQc=` |
| `github.com/google/go-github/v31@v31.0.0` | `h1:JJUxlP9lFK+ziXKimTCprajMApV1ecWD4NB6CCb0plo=` |
| `github.com/google/go-querystring@v1.2.0` | `h1:yhqkPbu2/OH+V9BfpCVPZkNmUXhb2gBxJArfhIxNtP0=` |
| `github.com/kr/pretty@v0.3.1` | `h1:flRD4NNwYAUpkphVc1HcthR4KEIFJ65n8Mw5qdRn3LE=` |
| `github.com/kr/text@v0.1.0` | `h1:45sCR5RtlFHMR4UwH9sdQ5TC8v0qDQCHnXt+kaKSTVE=` |
| `github.com/pmezard/go-difflib@v1.0.0` | `h1:4DBwDE0NGyQoBHbLQYPwSUPoCMWR5BEzIk/f1lZbAQM=` |
| `github.com/rogpeppe/go-internal@v1.14.1` | `h1:UQB4HGPB6osV0SQTLymcB4TgvyWu6ZyliaW0tI/otEQ=` |
| `golang.org/x/crypto@v0.53.0` | `h1:QZ4Muo8THX6CizN2vPPd5fBGHyogrdK9fG4wLPFUsto=` |
| `gopkg.in/check.v1@v1.0.0-20201130134442-10cb98267c6c` | `h1:Hei/4ADfdWqJk1ZMxUNpqntNwaWcugrBjAiHlqqRiVk=` |
| `gopkg.in/yaml.v3@v3.0.1` | `h1:fxVm/GzAzEWqLHuvctI91KS9hhNmmWOoWu0XTYJS7CA=` |

## Refresh condition

Refresh this inventory if `go.mod`/`go.sum`, selected module versions, import
sets, or build targets change. The `cmd` import closure is not a binary linker
map; use successful build evidence for both target triples before claiming
which modules are retained by the binaries. Keep graph-only modules distinct
from the package import closure, and do not silently update lock files as part
of this audit.
