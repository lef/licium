# Runnable experiments (E1–E87)

This file explains the test scripts and fixtures of the early experiment
batches, and how to run them. The per-batch plans, acceptance criteria and
results are in [`batches/`](batches/).

## What you need

- POSIX `sh`
- `sqlite3`
- the usual POSIX utilities (`sed`, `awk`, `sort`, `diff`, `cmp`), plus `sha256sum`

No Perl, Python or Rust is used.

## Run

From the repository root:

```sh
sh model/run-experiments.sh              # E1–E73R as SQL evaluations
sh model/run-pair-tuple-tests.sh         # pair / tuple comparison (PT1–PT5)
sh model/six-peer-conflict/verify.sh     # E74–E80, six peers
sh model/filesystem-sync-contract/verify.sh   # E81–E87, filesystem sync
```

Every `run-*.sh`, `test-*.sh` and `self-test-*.sh` directly under `model/`
is an entry point. A `self-test-*.sh` breaks something on purpose and checks
that the matching test notices.

## What I observed

On 2026-12-09 I copied the repository into an empty directory on Linux
x86_64 (`sh` is dash, `sqlite3` 3.45.1) and ran all 125 entry points. All
125 exited 0, in about three minutes in total, and the runs left no files
behind in the tree.

| Command | Last line of output |
|---|---|
| `sh model/verify.sh` | `3 cases passed` |
| `sh model/run-experiments.sh` | `188 evaluations passed` |
| `sh model/run-state-contract-tests.sh` | `4 state contract checks passed` |
| `sh model/run-distributed-repository-tests.sh` | `6 targeted tests and 8 negative identities passed` |
| `sh model/run-repository-kernel-tests.sh` | `6 targeted tests and 11 negative identities passed` |
| `sh model/run-kernel-prototype-tests.sh` | `13 kernel prototype checks passed` |
| `sh model/run-publication-view-tests.sh` | `7 publication/view targeted tests and 10 negative identities passed` |
| `sh model/run-identity-evaluation-tests.sh` | `8 identity-evaluation targeted tests and 32 negative identities passed` |
| `sh model/run-trust-temporal-tests.sh` | `6 trust-temporal targeted tests and 28 negative identities passed` |
| `sh model/run-evaluation-kernel-tests.sh` | `6 evaluation-kernel targeted tests and 28 negative identities passed` |
| `sh model/run-reference-slice-tests.sh` | `6 reference-slice targeted tests and 25 negative identities passed` |
| `sh model/run-epoch-rotation-tests.sh` | `1 ER4 positive and 4 negative identities passed` |
| `sh model/run-pair-tuple-tests.sh` | `1 pt5-decision-record artifact check passed` |
| `sh model/six-peer-conflict/verify.sh` | `E74_E80_VERIFY_VALID` (19 s) |
| `sh model/six-peer-conflict/self-test.sh` | `E74_E80_SELF_TEST_VALID` (10 s) |
| `sh model/filesystem-sync-contract/verify.sh` | `E81_E87_VERIFY_VALID` (80 s) |
| `sh model/filesystem-sync-contract/self-test.sh` | `E81_E87_SELF_TEST_VALID` (41 s) |

The other 108 entry points are the individual `test-*.sh`,
`self-test-*.sh` and `assert-e73r-source.sh`.

This is one machine and one day. It says the scripts run here and agree with
their recorded expected output. It does not say the design is correct.

## Layout

- `schema.sql`, `cases/`, `verify.sh`: the first three cases.
- `experiments/`: one directory per experiment, each with a `manifest.tsv`,
  the source SQL, the evaluation SQL and the expected output.
- `tdd/`: the tests that the `run-*.sh` files call.
- `kernel-prototype/`, `publication-view/`, `identity-evaluation/`,
  `trust-temporal/`, `evaluation-kernel/`: helpers for those tests.
- `*-self-test/`, `harness-self-test/`: the deliberately broken inputs.
- `six-peer-conflict/`: E74–E80. Three SQLite peers and three flat-file peers.
- `filesystem-sync-contract/`: E81–E87.
- `DECISION-PAIR-TUPLE.md` and
  `../docs/pair-tuple-spanner-candidate-mapping.*.md`: two documents that the
  pair / tuple tests read. The Spanner mapping is an unverified desk mapping.

## What is copied, and the one change

The files are copied from the working repository as they were, with one
exception. `six-peer-conflict/verify-all.sh` contained an absolute path to
a home directory in two lines. I replaced that prefix with `"$HOME"`.

Some files link to documents that are not in this repository. Those links do
not resolve.

## What is not here

- **`verify-all.sh` in the two directories above was not run by me.** It
  also needs `shellcheck`, `shellspec`, `yash`, `busybox` and a pinned
  profile from another repository. I ran `verify.sh` and `self-test.sh`
  only.
- **The scripts and fixtures of E88–E197 are not included yet.** For E88–E101
  the first half ran here and the second half stopped on a file that differs
  from the public copy. E140–E147 needs tools I do not have here. I have not
  tried the rest. Their per-batch records are in `batches/`.
- **Large run outputs are not included.** Five working directories hold
  about 80,000 files and more than 400 MB, mostly outputs of runs, and
  thousands of them contain local paths.
