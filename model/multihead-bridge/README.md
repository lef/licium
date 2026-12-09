# Multi-head model to agreement proofs: the conditional bridge, records

Records of the work that asked whether the multi-head model in
[`../multihead-tlaps/`](../multihead-tlaps/) connects to the agreement
proofs in [`../tla/`](../tla/). The files are copied unmodified from the
working repository. Links in them that point outside this directory do not
resolve here.

Start with `RESULT.ja.md`, then `ASSUMPTIONS.ja.md` and `MAPPING.ja.md`
(all Japanese).

| Path | What it is |
|---|---|
| `bridge/proof/` | `BridgeProof.tla` and the modules it uses. 31 proof obligations. |
| `bridge/tlc/`, `bridge/connected.cfg` | A concrete TLC example in which the conditions hold. |
| `bridge/prepare.py`, `verify.py`, `checks.py`, `full-controls.py` | The scripts that staged and checked the runs. |
| `bridge/runs/` | Recorded outputs, including the control variants. Inputs are kept as `.gz`. |
| `free-schedule/`, `source/` | Supporting runs and the sources the bridge was built from. |
| `x86_64-rerun/BridgeProof.stderr` | Output of the run described below. |

## What the records show

- Having the same Heads is not enough to give the premise of the agreement
  proofs (the same inputs). There is a counterexample
  (`NoDifferentInventory`).
- When two further conditions are supplied (`RootEncodingAgreement` and
  `FixedShellInputAgreement`: the mapping of Root names, and the row
  inventory with the applied claim), the connection is proved: 31 of 31
  obligations.
- Variants with a condition removed or the conclusion broken fail to prove.

## What they do not show

- The bridge is conditional. The two conditions are assumed, not derived
  from the multi-head model.
- This is not a refinement: it is not shown that one model correctly
  implements the other.
- Nothing here is about liveness, a network or an implementation.

## Re-run on x86_64

On 2026-12-09, on Linux x86_64 with the rolling TLAPS `1.6.0-pre` build
(tlapm `f2d6489`), from a copy of `bridge/proof/`:

```text
tlapm --strict --threads 1 --nofp --stretch 4 BridgeProof.tla
```

ended with exit 0 and `All 31 obligations proved` in a few seconds. That
build is replaced upstream from time to time, so a later build may behave
differently. The control variants and the TLC example were not re-run then.

The model and proofs were written mostly by LLMs (mainly Codex).
