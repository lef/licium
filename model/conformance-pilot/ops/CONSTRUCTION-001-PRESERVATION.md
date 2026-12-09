---
Type: EVIDENCE
Updated: 2026-09-13T03:00:00+09:00
Status: retained-invalid
Tags: licium, conformance, construction-red, preservation
Description: Mechanical preservation record for the invalid construction-red-001 attempt.
---

# Construction RED 001 preservation

This is preservation of a failed test-construction attempt, not a new test
result, semantic finding, accepted implementation, or independent review.
The raw run is retained unchanged. The original two ShellSpec examples passed
(`2 examples, 0 failures`, guard exit 0) because the spec asserted the
intentional stub failure (`INVALID<TAB>UNIMPLEMENTED`) instead of asserting
the required normal construction contract. The later-corrected spec was not
rerun, so there is no valid construction RED and no source-stable PASS here.

## Exact raw inventory and bytes

All eight files currently present under
`model/conformance-pilot/runs/construction-red-001/` are untracked at this
checkpoint:

| Path | SHA-256 |
|---|---|
| `exit-status` | `9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa` |
| `guard/abort-reason` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `guard/command.log` | `3a2a639d6fc486b835f0900d12767ba956d75f2c7285651d1596f7ae67a2c25e` |
| `guard/resource-metrics.tsv` | `6c1b2eefdb7397ec5883f8939e2b59f869554168eaf0e47007894c408887c9c0` |
| `source-after.sha256` | `11a520ca53db37a768c3249bb28231dc83aa9ef5a8dd30d113dd2616cc4e7a96` |
| `source-before.sha256` | `11a520ca53db37a768c3249bb28231dc83aa9ef5a8dd30d113dd2616cc4e7a96` |
| `stderr` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `stdout` | `2897bf4714c4d8345e9408548906f32bbf4237bc6447ad630a083e355999afa6` |

The raw `exit-status` is `0`. The raw source-before and source-after files
are byte-identical at present (both hash `11a520…e7a96`), despite the older
`CONSTRUCTION-RED.md` and WORK-LOG narrative saying they differ because of a
post-run spec edit. That narrative explains why the attempt is invalid, but
the retained digest pair does not itself prove a post-run source change; this
discrepancy is preserved rather than repaired or inferred.

The tracked explanatory files are:

- `model/conformance-pilot/ops/CONSTRUCTION-RED.md`
- `model/conformance-pilot/ops/CONSTRUCTION-RED-002.md`
- `model/conformance-pilot/ops/CONSTRUCTION-RED-002-RESULT.md`

The exact raw `construction-red-001` paths above need explicit inclusion by
the sole Git-writing `luna_commands` agent if they are to become durable
repository evidence. No staging or commit was performed by this audit.

## Scope and references

The source packet is `model/conformance-pilot/ops/CONSTRUCTION-RED.md`; its
recorded source checkpoint is `3b25f7444800b3215b9a9bf8dd6b8a7d35e5fd6a`.
The later corrected construction attempt is recorded by
`CONSTRUCTION-RED-002.md` and `CONSTRUCTION-RED-002-RESULT.md`; this record
does not merge either attempt or promote either to semantic evidence.

This file records path inventory, hashes, trackedness and the invalid status
only. It does not authorize rerun, cleanup, expected changes, S5/S8 runtime,
or claims of model/implementation conformance.

## Addendum: manifest/spec binding check

The read-only check retained under `ops/preservation-001/` confirms
`cmp(source-before.sha256, source-after.sha256)` exit `0`. Both manifests bind
construction-spec hash
`54c9714f66bea7228b5f092f90d2eb8cd16d7b62117c48786d94fe8f94437109`, which
matches the Git blob at `893a358065fb7934f43f43984cc82a9cbe3f6229`.
It does not match the corrected-spec blob at
`9fd688dd9ee06e793c15b402a745428fca224ebd` (`0e3dc3…b9317`); the current
working-tree spec matches the separately supplied `41fbb3a5b36a22b0098f3abdb0962bae7f40f56f`
blob (`bfa213…a006`). Therefore the manifests bind the same original spec on
both sides and do not establish that a post-run edit occurred. Execution order
is not reconstructed. The original narrative's explanation remains historical
context, while this byte-level discrepancy is the current mechanical finding.

## Future REPORT wording / 将来のREPORT用文面

**English:** Construction-red-001 is retained as invalid evidence: the initial
spec expected the intentional stub failure, so ShellSpec reported 2 examples
and 0 failures. The retained before/after manifests compare equal and both
bind the original bad-spec revision; they do not establish a post-run source
edit. No valid construction RED or source-stable PASS is claimed.

**日本語:** construction-red-001 は無効な証拠として保持する。初回specは
意図したstub失敗を期待していたため、ShellSpecは2 examples/0 failuresを
報告した。保持されたbefore/after manifestは一致し、双方とも元のbad-spec
revisionをbindしているため、実行後のsource編集は立証しない。有効な
construction REDやsource-stable PASSは主張しない。
