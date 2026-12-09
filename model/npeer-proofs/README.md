# Agreement proofs without a fixed number of peers: records

Records of the follow-up work that restated the agreement proofs of
[`../tla/`](../tla/) so that the number of peers and slots is not fixed.
The files are copied unmodified from the working repository. Links in them
that point outside this directory do not resolve here.

Start with `RESULT.ja.md` (Japanese). `LINEAGE.ja.md` explains how the
indexed modules relate to the fixed two-peer ones.

| Path | What it is |
|---|---|
| `P4InputsN.tla`, `P4CandidateN.tla`, `P4StatementsN.tla` | The indexed model and the statements. |
| `indexed-proof/` | `P4LocalSuccessN`, `P4RecordedOutputsN`, the script `run-indexed-once.sh`, and one directory per recorded run. |
| `agreements-proof/` | `P4SameHistoryAgreementN` and `P4IndependentAgreementN`. |
| `isolated-final/`, `three-peer-draft/`, `independent-draft/`, `evidence/` | Earlier attempts and supporting runs, kept as they were. |
| `x86_64-rerun/*.stderr` | Output of the run described below. |

## What the records show

- Four modules are checked by TLAPS: `P4LocalSuccessN` (259 obligations
  proved), `P4RecordedOutputsN` (122), `P4SameHistoryAgreementN` (43) and
  `P4IndependentAgreementN` (70).
- TLC on the indexed model with two peers gives the same 68,041 distinct
  states as the fixed model; with three peers and one slot each, 382,509.

## What they do not show

- The proofs are run on an overlay of `P4InputsN.tla` in which three
  recursive definitions (`CommaTokens`, `AsciiLess`,
  `SerializeConflictRows`) are replaced by unconstrained `CONSTANT`
  operators. No axiom is added, so the results hold for any such operators,
  but nothing is proved about the recursive definitions themselves.
- What is arbitrary is the peer and slot index. The fixture rows and the
  command stay fixed.
- Nothing here is about liveness, a network or an implementation.

## Re-run on x86_64

On 2026-12-09, on Linux x86_64 with the rolling TLAPS `1.6.0-pre` build
(tlapm `f2d6489`), the recorded overlay was rebuilt (the diff and the
sha256 of every input matched the recorded `independent-opaque-02` run) and
the four modules were run with
`tlapm --strict --threads 1 --nofp --stretch 4`. All four ended with exit 0:
259, 122, 43 and 70 obligations proved, in 50, 17, 8 and 44 seconds. That
build is replaced upstream from time to time, so a later build may behave
differently. The recorded runs were on Linux ARM64 with an earlier build.

The model and proofs were written mostly by LLMs (mainly Codex).
