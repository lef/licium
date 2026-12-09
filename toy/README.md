# toy/

`licium-go-idp/` is a small OIDC OP and RP demo written in Go on SQLite. It
is a verification toy. Do not use it in production. It has not been through an
OIDC conformance suite, and its key handling and resistance to attack have not
been examined.

Its own documents are in Japanese: start at
[`licium-go-idp/README.md`](licium-go-idp/README.md), then
[`RESULT.ja.md`](licium-go-idp/RESULT.ja.md).

What was observed with it:

- two OPs, each with its own SQLite file, were given the same changes in
  opposite orders and returned the same subject and claims on login;
- a recorded trace of 16 operations was accepted by TLC against the
  multi-head model in `licium-go-idp/tracecheck/`, and 3 deliberately altered
  traces were rejected. That trace is from a separate run, and it covers one
  of the two multi-head rules.

To build and test (Go 1.26 or later; modules are fetched from the network):

```text
cd toy/licium-go-idp
CGO_ENABLED=0 go test ./...
```

On 2026-12-09, on Linux x86_64 with Go 1.26.0, the tests of all three
packages passed and `go vet` was clean.

The directory is placed as it was in the working repository, unmodified. A few
links in its documents point to files that are not published here. `evidence/`
and `tracecheck/runs/` are records from one machine. The code was written
mostly by LLMs (mainly Codex).
