------------------------- MODULE P4IndependentHistories -------------------------
EXTENDS P4Agreement

\* Two independent, unchanged instances (30 variables). Only the three overlay
\* operators, NoRecord and ordinary fixture vocabulary are shared. RHS scheduling,
\* requests, role assignments and case controls are not coupled to the left.
CONSTANTS RightCase, RightFault, RightTarget, RightDup
VARIABLES rRowsD,rRowsE,rClaim,rTrace,rD1,rD2,rE1,rE2,rSD1,rSD2,rSE1,rSE2,rDuD,rDuE,rArrival
Right == INSTANCE P4Agreement WITH
  Case <- RightCase, FaultPeer <- RightFault, TargetSlot <- RightTarget, DuplicatePeer <- RightDup,
  availableRowsD <- rRowsD, availableRowsE <- rRowsE, claim <- rClaim, validationTrace <- rTrace,
  dFirstAttempt <- rD1, dSecondAttempt <- rD2, eFirstAttempt <- rE1, eSecondAttempt <- rE2,
  dFirstSeal <- rSD1, dSecondSeal <- rSD2, eFirstSeal <- rSE1, eSecondSeal <- rSE2,
  duplicateRootSeenD <- rDuD, duplicateRootSeenE <- rDuE, arrivalWindowSeen <- rArrival

LEMMA SameSlots == Right!Slots = Slots
  BY DEF Right!Slots, Slots, Right!SlotD1, SlotD1, Right!SlotD2, SlotD2,
         Right!SlotE1, SlotE1, Right!SlotE2, SlotE2
LEMMA SameSentinel == Right!SentinelSeparated = SentinelSeparated
  BY DEF Right!SentinelSeparated, SentinelSeparated, Right!InventoryDomain, InventoryDomain,
         Right!PeerD, PeerD, Right!PeerE, PeerE, Right!InitialRows, InitialRows,
         Right!ReceiveRows, ReceiveRows, Right!RemoteRootRow, RemoteRootRow,
         Right!RemoteFactRow, RemoteFactRow, Right!InitialRowsD, InitialRowsD,
         Right!InitialRowsE, InitialRowsE, Right!BaseRows, BaseRows,
         Right!CheckedDefinitionRows, CheckedDefinitionRows, Right!RowRD, RowRD,
         Right!RowRE, RowRE, Right!RowUE, RowUE, Right!RowUD, RowUD, Right!RowG0, RowG0,
         Right!RowR0, RowR0, Right!RowDefCompatible, RowDefCompatible,
         Right!RowDefResolution, RowDefResolution, Right!RowDefStrict, RowDefStrict,
         Right!RowDefUnique, RowDefUnique
LEMMA SharedProjection ==
  \A x : Right!Output(x) = Output(x)
  BY DEF Right!Output, Output, Right!ProjectConflictRows, ProjectConflictRows
LEMMA SharedIds == \A l : Right!RowIds(l) = RowIds(l)
  BY SMT DEF Right!RowIds, RowIds
LEMMA SharedRowsForIds == \A l,ids : Right!RowsForIds(l,ids) = RowsForIds(l,ids)
  BY SMT DEF Right!RowsForIds, RowsForIds
LEMMA SharedParse == \A x : Right!ParseMembers(x) = ParseMembers(x)
  BY SMT DEF Right!ParseMembers, ParseMembers
LEMMA SharedRow == \A l,id : Right!LocalRow(l,id) = LocalRow(l,id)
  BY SharedIds, SMT DEF Right!LocalRow, LocalRow
LEMMA SharedRoot == \A l,id : Right!CheckedRoot(l,id) = CheckedRoot(l,id)
  BY SharedRow, SMT DEF Right!CheckedRoot, CheckedRoot
LEMMA SharedScan == \A l,o : Right!ScanLocal(l,o) = ScanLocal(l,o)
  BY SharedRoot, SharedParse, SMT DEF Right!ScanLocal, ScanLocal
LEMMA SharedCompleteness ==
  \A x : Right!CompleteLocalConsumption(x) = CompleteLocalConsumption(x)
  BY SharedScan, SharedRowsForIds, SharedIds, SMT DEF Right!CompleteLocalConsumption, CompleteLocalConsumption

THEOREM IndependentTwoPeerAgreement ==
  ASSUME NEW ds \in {SlotD1,SlotD2}, NEW es \in {SlotE1,SlotE2}, NEW a, NEW b,
         Mode = "N", SentinelSeparated, a.phase = "done", b.phase = "done", EqualInputs(a,b)
  PROVE Spec /\ Right!Spec /\ <>(Attempt(ds) = a) /\ <>(Right!Attempt(es) = b)
           => Agree(a,b)
<1>1. ds \in Slots /\ es \in Slots BY SMT DEF Slots
<1>2. SeenRule(ds,a) BY <1>1, ObservedDone, SMT
<1>3. Right!SeenRule(es,b) BY <1>1, Right!ObservedDone, SameSlots, SameSentinel, SMT
<1>4. CompleteLocalConsumption(a) /\ Output(a) /\ Right!CompleteLocalConsumption(b) /\ Right!Output(b)
        => Agree(a,b) BY SnapshotComparison, SharedProjection, SharedCompleteness, SMT
<1>5. QED BY <1>2, <1>3, <1>4, PTL DEF SeenRule, Right!SeenRule
===============================================================================
