# Multi-head rules: TLC liveness checks, records

Records of the TLC runs that asked whether two peers eventually reach the
same result under the multi-head rules of
[`../multihead-tlaps/`](../multihead-tlaps/). The files are copied
unmodified from the working repository. Links in them that point outside
this directory do not resolve here.

Start with `RESULT.ja.md` and `FAIRNESS.ja.md` (Japanese).

## What the records show

- The property checked is `<>[](AllReceived /\ SameResult)`: eventually
  both peers have received everything and compute the same result, and it
  stays that way.
- With 2 peers, a fixed set to send, and weak fairness on delivery, TLC
  finds no violation. The largest runs are 4 branches for the Versions rule
  (139,391 distinct states) and 3 branches for the Published rule (86,527).
- Without the fairness assumption, or with delivery blocked, TLC gives
  counterexamples in which nothing more happens.

## What they do not show

- This is a TLC check of fixed small scenes, not a proof.
- "The same result" can be the same conflict. It does not mean that a
  single winner is chosen.
- Weak fairness is an assumption about delivery. Nothing here shows that a
  real network provides it.
- These runs were made on one machine and were not re-run for this
  publication.

The models and runs were made mostly by LLMs (mainly Codex).
