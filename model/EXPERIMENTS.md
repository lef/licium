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

## E88–E197: scripts and fixtures as records

The scripts and fixtures of E88 through E197 are here as well. They are the
record of what Codex ran in the working repository. Unlike E1–E87, they are
not arranged to start from this repository alone: they expect `shellcheck`,
`shellspec`, `yash`, `busybox` and a pinned checkout and profile of a shell
tooling repository that is not part of this one. Read them together with the
per-batch records in `batches/`.

- `hostile-scheduler-federation/` (E88–E101)
- `protocol-neutral-evidence/`, `oidc-evidence-topologies/`,
  `authentication-evidence-resolution/`, `collision-result-transport/`
- `receipt-six-peer-convergence/` (E140–E147)
- `evaluation-algebra-validator/`, `public-candidate-semantics/`,
  `cross-product-semantic-coherence/`, `semantic-composition-audit/`
- `core-v1-integration/`, `conformance-pilot/`, `core-modeling-s3/`,
  `core-modeling-s4/`, `core-modeling-s6/`, `experiment-contract/`
- `semantic-saturation-e186-e193/`, `semantic-review-corrections-e194-e197/`

## The working records

These are kept because they are the important record of how the work went,
including the dead ends.

- `reviews/` holds 130 review documents written along the way.
- `worklogs/` holds 68 work logs.
- `prepublic-p4-wider/`, `prepublic-p4-wider-2/` and `prepublic-p4-full14/`
  hold the outputs of the TLC runs before publication. `tlc-runs/` is the
  summary of the seven scenarios taken from them.
- `prepublic-agreement/`, `prepublic-literal-bridge/` and
  `prepublic-multihead/` hold the working records behind the agreement
  proofs and the multi-head model.

## What is copied, and what was changed

The files are copied from the working repository as they were, with these
exceptions.

- Absolute paths to a home directory were replaced with `$HOME`, and the
  name of one private repository with `<private-cs-repo>`. This touches
  about 350 files, almost all of them outputs of runs.
- In `semantic-saturation-e186-e193/`, a script and a fixture use a home
  path as a pattern that must never appear in output. There the path became
  `/home/example`, and the two matching lines of `EXPECTED-MANIFEST.tsv`
  were updated to the new checksums.
- `six-peer-conflict/verify-all.sh` contained an absolute path to a home
  directory in two lines. I replaced that prefix with `"$HOME"`.

Because of the first change, other checksum lists inside the records
(`*.sha256`, manifests) can disagree with the files next to them. The lists
are left as they were recorded.

The records name the working repository, `licium-private`, and files in it
that are not here. Those links do not resolve.

## What is not here

- **`verify-all.sh` in `six-peer-conflict/` and `filesystem-sync-contract/`
  was not run by me.** It needs the same tools as E88–E197. I ran
  `verify.sh` and `self-test.sh` only.
- **The requests to Codex before publication, and what Codex returned round
  by round, are not included.** Their results are in `tlc-runs/`,
  `multihead-tlaps/`, `npeer-proofs/`, `multihead-bridge/`,
  `multihead-liveness/` and `first-reader/`.
- **Five working directories of large run outputs are not included.** They
  hold about 80,000 files and more than 400 MB, mostly outputs of runs, and
  thousands of them contain local paths.
