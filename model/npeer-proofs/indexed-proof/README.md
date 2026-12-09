# Indexed proof follow-up (E4)

These proof modules extend the indexed candidate via the unchanged
P4StatementsN. There is no P4N2 instance, finite slot enumeration,
Expected/Judge import, expected stdout fixture, or behavior-existence
premise. The finite fixture data and fixed command of P4InputsN remain in
scope; “arbitrary peers” refers to its parameters, not arbitrary fixture
rows or commands.

- P4LocalSuccessN classifies actual Resolve as missing-root, missing-member,
  or ready under Mode = "N", using pre-Resolve Rows(SlotPeer(s)). The frozen
  cut and consumption are preserved by actual Use. Its temporal theorem
  uses the exact NormalPremises: FixtureShape, Mode = "N", and the
  inventory-domain sentinel separation.
- P4RecordedOutputsN states RecordedOutputsThroughout without
  NormalPremises. It proves the output predicate from the values written
  by Use, not from the truth or external behavior of the evaluator.
  ObservedDoneAt is the pointwise interface to snapshot consumers; the
  quantified ObservedDone targets the exact ObservedDoneObligation.
- Init and the step proof derive DOMAIN attempts = Slots. The shared
  OtherWrite lemma requires that invariant. It does not claim the bare
  P4StatementsN OtherWriteObligation from out-of-domain function selection.

The exact dialect stages the original three modules byte-for-byte. If the
pinned TLAPM cannot process their recursive operators, the separate
opaque-three dialect replaces **only** the three declarations and bodies
of CommaTokens, AsciiLess, and SerializeConflictRows with unconstrained
operator constants of the same arity. It adds no axioms, equations, or
assumptions about them. The runner checks the three canonical input
hashes, records the overlay diff, and verifies a byte-identical reversal.
P4CandidateN and P4StatementsN are always byte-identical to the pinned
original files. The proof obligations in the opaque dialect must hold for
all interpretations of those operators, so a closed result applies in
particular to their recursive interpretations. It would not validate the
operators' bodies, termination, bytes, or agreement with an implementation.

Run only after explicit worker release and workload drain. Each invocation
admits one module and uses a new capture path, fresh scratch/cache, the
pinned tool, a single thread, no fingerprint reuse, a wall timeout, and
an unshared network namespace. The output is a receipt, not automatic
admission: check the target's obligations and every dependency, including
lemmas from imported proof modules, which a target-module run alone need
not prove.
