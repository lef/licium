---------------------- MODULE P4SameHistoryAgreementN ----------------------
EXTENDS P4RecordedOutputsN

\* REQUEST-2 E4 source draft, not a proof receipt. Fixed comparison sources:
\* publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/proofs/
\* P4Agreement.tla (full inputs) and P4EffectiveCut.tla (effective inputs).
\* Check P4LocalSuccessN first (especially LocalSuccessThroughout), then
\* P4RecordedOutputsN (RecordedOutputsThroughout, ObservedDoneAt and the
\* exact ObservedDone wrapper), then this module, then independent agreement.
\* ObservedDoneAt is the per-occurrence export used to prove ObservedDone;
\* no temporal invariant is added as an assumption. All indexed obligations
\* require actual TLAPS closure after N2 admission; the fixed proof receipts
\* and the finite TLC state count do not discharge any of these obligations.

\* The comparison is between rigid snapshots, not current attempts. Cut
\* equality and recorded output are separate: neither is an input premise.
LEMMA CutEquality ==
  ASSUME NEW a, NEW b, CompleteLocalConsumption(a), CompleteLocalConsumption(b),
         a.localAtResolveRows = b.localAtResolveRows,
         a.request.rootOrder = b.request.rootOrder
  PROVE /\ a.consumedRootRows = b.consumedRootRows
        /\ a.consumedMemberRows = b.consumedMemberRows
        /\ a.consumedMemberIds = b.consumedMemberIds
  BY SMT DEF CompleteLocalConsumption

LEMMA SnapshotComparison ==
  ASSUME NEW a, NEW b, CompleteLocalConsumption(a), CompleteLocalConsumption(b),
         Output(a), Output(b), EqualInputs(a,b)
  PROVE Agree(a,b)
  BY CutEquality, SMT DEF EqualInputs, Agree, Output

LEMMA PhysicalRoots ==
  ASSUME NEW l, NEW o, ScanLocal(l,o).missingRoot = NoRecord
  PROVE LET sc == ScanLocal(l,o)
        IN sc.resolvedRootRows = {sc.rootRows.rootD, sc.rootRows.rootE}
  BY SMT DEF ScanLocal

LEMMA ActualNamedRows ==
  ASSUME NEW a, CompleteLocalConsumption(a)
  PROVE LET sc == SourceScan(a)
        IN /\ a.consumedRootRows = {sc.rootRows.rootD, sc.rootRows.rootE}
           /\ a.consumedMemberRows = SelectedSource(a)
           /\ a.consumedMemberIds = RowIds(a.consumedMemberRows)
  BY PhysicalRoots, SMT DEF SourceScan, SelectedSource, CompleteLocalConsumption

LEMMA EffectiveComparison ==
  ASSUME NEW a, NEW b, CompleteLocalConsumption(a), CompleteLocalConsumption(b),
         Output(a), Output(b), EqualEffectiveInputs(a,b)
  PROVE Agree(a,b)
  BY ActualNamedRows, SMT DEF EqualEffectiveInputs, Agree, Output

THEOREM CrossTimeTwoPeerAgreement ==
  SameHistoryClaim
<1>1. SUFFICES ASSUME NEW p \in Peers, NEW q \in Peers,
                      NEW s \in Slots, NEW t \in Slots, NEW a, NEW b
               PROVE NormalPremises /\ p # q /\ SlotPeer(s) = p /\ SlotPeer(t) = q
                     /\ a.phase = "done" /\ b.phase = "done" /\ EqualInputs(a,b)
                     /\ Spec /\ <>(Attempt(s) = a) /\ <>(Attempt(t) = b) => Agree(a,b)
  BY DEF SameHistoryClaim
<1>2. NormalPremises /\ a.phase = "done" /\ SeenDone(s,a) => CompleteLocalConsumption(a) /\ Output(a)
  BY ObservedDoneAt, SMT
<1>3. NormalPremises /\ b.phase = "done" /\ SeenDone(t,b) => CompleteLocalConsumption(b) /\ Output(b)
  BY ObservedDoneAt, SMT
<1>4. EqualInputs(a,b) /\ CompleteLocalConsumption(a) /\ Output(a) /\ CompleteLocalConsumption(b) /\ Output(b)
      => Agree(a,b)
  BY SnapshotComparison, SMT
<1>5. QED BY <1>2, <1>3, <1>4, PTL DEF SeenDone

THEOREM SameHistoryEffectiveCutAgreement ==
  SameHistoryEffectiveCutClaim
<1>1. SUFFICES ASSUME NEW p \in Peers, NEW q \in Peers,
                      NEW s \in Slots, NEW t \in Slots, NEW a, NEW b
               PROVE NormalPremises /\ p # q /\ SlotPeer(s) = p /\ SlotPeer(t) = q
                     /\ a.phase = "done" /\ b.phase = "done" /\ EqualEffectiveInputs(a,b)
                     /\ Spec /\ <>(Attempt(s) = a) /\ <>(Attempt(t) = b) => Agree(a,b)
  BY DEF SameHistoryEffectiveCutClaim
<1>2. NormalPremises /\ a.phase = "done" /\ SeenDone(s,a) => CompleteLocalConsumption(a) /\ Output(a)
  BY ObservedDoneAt, SMT
<1>3. NormalPremises /\ b.phase = "done" /\ SeenDone(t,b) => CompleteLocalConsumption(b) /\ Output(b)
  BY ObservedDoneAt, SMT
<1>4. EqualEffectiveInputs(a,b) /\ CompleteLocalConsumption(a) /\ Output(a) /\ CompleteLocalConsumption(b) /\ Output(b)
      => Agree(a,b)
  BY EffectiveComparison, SMT
<1>5. QED BY <1>2, <1>3, <1>4, PTL DEF SeenDone

=============================================================================
