# Agreement experiment — prediction before execution (2026-12-01 23:41 UTC)

Private proof lane. Check the unmodified P4Candidate and the existing exactly
three-definition TLAPS overlay (abstract CommaTokens, AsciiLess, serializer).
Reuse the source-pinned local-completeness induction. Prove that actual Use
writes the actual relation by projecting its frozen rows and writes stdout
using the same serializer. Lift that postcondition through every action of
Spec. With Mode N and the inventory/sentinel separation, compare a selected D
slot with a selected E slot, each done at an arbitrary observed instant. Equal
full pre-Resolve local inventories and the same semantic request/root inputs
should imply equal consumed rows, actual stored relation and modeled stdout.
No result equality, completion, eventual receipt, fixed byte string, expected
output or evaluator correctness is an assumption. The peers/slots in the
request envelopes are distinct, so full envelope equality is not a premise.

Non-vacuity/negative before proof runs: inspect immutable original-recursion
TLC records H-complete-pair S14 and M-global-D S7; same successful stdout but
M-global-D lacks u-e locally and borrowed it. Do not rerun TLC, count old
observations as new runs, or rely on the model's CompletePairWitness predicate
(which already assumes the desired equality). Preserve interrupted/failed
attempts separately. Fresh strict, no fingerprints, one worker, 120s wall cap.
