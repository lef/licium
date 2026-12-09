---------------------------- MODULE P4EffectiveCut ----------------------------
EXTENDS P4IndependentHistories

\* Only input observations: the original inventory, its requested Root IDs
\* and their order, and fully selected rows. Ignore inventory outside the
\* requested closure, unlike EqualInputs. No held/consumed/result fields.
SemanticRequest(a) ==
  LET r == a.request
  IN <<r.rootOrder,r.rootIds,r.pinText,r.command,r.claimId,r.semanticProfile,
       r.checkedDefinitionRows,r.implementationSourcePins,r.checkerAssumption,a.appliedClaim>>
SourceScan(a) == ScanLocal(a.localAtResolveRows,a.request.rootOrder)
SelectedSource(a) ==
  RowsForIds(a.localAtResolveRows,SourceScan(a).memberIds)
EqualEffectiveInputs(a,b) ==
  /\ SemanticRequest(a) = SemanticRequest(b)
  /\ SourceScan(a).rootRows = SourceScan(b).rootRows
  /\ SelectedSource(a) = SelectedSource(b)

LEMMA PhysicalRoots ==
  ASSUME NEW l, NEW o, ScanLocal(l,o).missingRoot = NoRecord
  PROVE LET sc == ScanLocal(l,o)
        IN sc.resolvedRootRows = {sc.rootRows.rootD, sc.rootRows.rootE}
  BY SMT DEF ScanLocal
LEMMA ActualNamedRows ==
  ASSUME NEW a, CompleteLocalConsumption(a)
  PROVE LET sc == SourceScan(a)
        IN /\ a.consumedRootRows = {sc.rootRows.rootD,sc.rootRows.rootE}
           /\ a.consumedMemberRows = SelectedSource(a)
           /\ a.consumedMemberIds = RowIds(a.consumedMemberRows)
  BY PhysicalRoots, SMT DEF SourceScan, SelectedSource, CompleteLocalConsumption
LEMMA EffectiveComparison ==
  ASSUME NEW a, NEW b, CompleteLocalConsumption(a), CompleteLocalConsumption(b),
      Output(a), Output(b), EqualEffectiveInputs(a,b)
  PROVE Agree(a,b)
  BY ActualNamedRows, SMT DEF EqualEffectiveInputs, Agree, Output
THEOREM IndependentEffectiveCutAgreement ==
  ASSUME NEW ds \in {SlotD1,SlotD2}, NEW es \in {SlotE1,SlotE2}, NEW a, NEW b,
         Mode = "N", SentinelSeparated, a.phase = "done", b.phase = "done",
         EqualEffectiveInputs(a,b)
  PROVE Spec /\ Right!Spec /\ <>(Attempt(ds) = a) /\ <>(Right!Attempt(es) = b)
           => Agree(a,b)
<1>1. ds \in Slots /\ es \in Slots BY SMT DEF Slots
<1>2. SeenRule(ds,a) BY <1>1, ObservedDone, SMT
<1>3. Right!SeenRule(es,b) BY <1>1, Right!ObservedDone, SameSlots, SameSentinel, SMT
<1>4. CompleteLocalConsumption(a) /\ Output(a) /\ Right!CompleteLocalConsumption(b) /\ Right!Output(b)
        => Agree(a,b) BY EffectiveComparison, SharedProjection, SharedCompleteness, SMT
<1>5. QED BY <1>2, <1>3, <1>4, PTL DEF SeenRule, Right!SeenRule
THEOREM SameHistoryEffectiveCutAgreement ==
  ASSUME NEW ds \in {SlotD1,SlotD2}, NEW es \in {SlotE1,SlotE2}, NEW a, NEW b,
         Mode = "N", SentinelSeparated, a.phase = "done", b.phase = "done",
         EqualEffectiveInputs(a,b)
  PROVE Spec /\ <>(Attempt(ds) = a) /\ <>(Attempt(es) = b) => Agree(a,b)
<1>1. ds \in Slots /\ es \in Slots BY SMT DEF Slots
<1>2. SeenRule(ds,a) /\ SeenRule(es,b) BY <1>1, ObservedDone, SMT
<1>3. CompleteLocalConsumption(a) /\ Output(a) /\ CompleteLocalConsumption(b) /\ Output(b)
        => Agree(a,b) BY EffectiveComparison, SMT
<1>4. QED BY <1>2, <1>3, PTL DEF SeenRule
=============================================================================
