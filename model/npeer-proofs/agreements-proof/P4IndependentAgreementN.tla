---------------------- MODULE P4IndependentAgreementN ----------------------
EXTENDS P4SameHistoryAgreementN

\* REQUEST-2 E4 source draft, not a proof receipt. Fixed comparison sources:
\* publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/proofs/
\* P4IndependentHistories.tla (full inputs) and P4EffectiveCut.tla (effective).
\* After discharging the dependency chain in P4SameHistoryAgreementN, check
\* the instance/substitution obligations and both independent theorems in
\* TLAPS. Do not use the shared static proof facts as premises about a right
\* trace's live state. No independent-history witness has been exercised.
\* The two occurrences can be at different steps of the joint behavior;
\* each trace may advance while the other stutters.

\* Exact substitution boundary of independent-draft/P4IndependentClaimsN:
\* four case controls and all seven state variables are independent. The
\* peer/slot family, normal mode, sentinel, and row vocabulary are unchanged.
CONSTANTS RightCase, RightFault, RightTarget, RightDup
VARIABLES rInventory, rAttempts, rSeals, rSeen, rClaim, rTrace, rArrival
Right == INSTANCE P4RecordedOutputsN WITH
  Case <- RightCase, FaultPeer <- RightFault,
  TargetSlot <- RightTarget, DuplicatePeer <- RightDup,
  inventory <- rInventory, attempts <- rAttempts, seals <- rSeals,
  seen <- rSeen, claim <- rClaim, validationTrace <- rTrace,
  arrivalWindowSeen <- rArrival

IndependentHypotheses(p,q,s,t,a,b) ==
  /\ NormalPremises /\ p # q
  /\ SlotPeer(s) = p /\ Right!SlotPeer(t) = q
  /\ a.phase = "done" /\ b.phase = "done"

SeparateOccurrences(s,t,a,b) ==
  /\ Spec /\ Right!Spec
  /\ <>(Attempt(s) = a) /\ <>(Right!Attempt(t) = b)

IndependentFullClaim ==
  \A p,q \in Peers : \A s,t \in Slots : \A a,b :
    (/\ IndependentHypotheses(p,q,s,t,a,b) /\ EqualInputs(a,b)
     /\ SeparateOccurrences(s,t,a,b)) => Agree(a,b)

IndependentEffectiveClaim ==
  \A p,q \in Peers : \A s,t \in Slots : \A a,b :
    (/\ IndependentHypotheses(p,q,s,t,a,b) /\ EqualEffectiveInputs(a,b)
     /\ SeparateOccurrences(s,t,a,b)) => Agree(a,b)

\* The right snapshot rule uses right normality, not an assumption about
\* its live inventory. InventoryDomain is derived from static fixture rows.
LEMMA SharedLiteralRows ==
  /\ Right!CheckedDefinitionRows = CheckedDefinitionRows
  /\ Right!RowG0 = RowG0 /\ Right!RowR0 = RowR0
  /\ Right!RowRD = RowRD /\ Right!RowRE = RowRE
  /\ Right!RowUD = RowUD /\ Right!RowUE = RowUE
  BY DEF Right!CheckedDefinitionRows, CheckedDefinitionRows, Right!RowRD, RowRD,
         Right!RowRE, RowRE, Right!RowUE, RowUE, Right!RowUD, RowUD, Right!RowG0,
         RowG0, Right!RowR0, RowR0, Right!RowDefCompatible, RowDefCompatible,
         Right!RowDefResolution, RowDefResolution, Right!RowDefStrict, RowDefStrict,
         Right!RowDefUnique, RowDefUnique
LEMMA SharedInventoryIngredients ==
  \A p : /\ Right!InitialRows(p) = InitialRows(p)
          /\ Right!ReceiveRows(p) = ReceiveRows(p)
  BY SharedLiteralRows, SMT DEF Right!InitialRows, InitialRows,
         Right!ReceiveRows, ReceiveRows, Right!RemoteRootRow, RemoteRootRow,
         Right!RemoteFactRow, RemoteFactRow, Right!BaseRows, BaseRows,
         Right!InitialRowsD, InitialRowsD, Right!InitialRowsE, InitialRowsE
LEMMA SharedInventoryDomain ==
  \A p : Right!InventoryDomain(p) = InventoryDomain(p)
  BY SharedInventoryIngredients, SMT DEF Right!InventoryDomain, InventoryDomain
LEMMA SharedFixtureShape == Right!FixtureShape = FixtureShape
  BY DEF Right!FixtureShape, FixtureShape, Right!IsFiniteSet, IsFiniteSet,
         Right!Cardinality, Cardinality, Right!Seq, Seq, Right!Len, Len
LEMMA SharedNormalPremises == Right!NormalPremises = NormalPremises
  BY SharedFixtureShape, SharedInventoryDomain, SMT
     DEF Right!NormalPremises, NormalPremises, Right!SentinelSeparated, SentinelSeparated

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
  BY SharedScan, SharedRowsForIds, SharedIds, SMT
     DEF Right!CompleteLocalConsumption, CompleteLocalConsumption

THEOREM IndependentTwoPeerAgreement ==
  IndependentFullClaim
<1>1. SUFFICES ASSUME NEW p \in Peers, NEW q \in Peers,
                      NEW s \in Slots, NEW t \in Slots, NEW a, NEW b
               PROVE IndependentHypotheses(p,q,s,t,a,b) /\ EqualInputs(a,b)
                     /\ SeparateOccurrences(s,t,a,b) => Agree(a,b)
  BY DEF IndependentFullClaim
<1>2. IndependentHypotheses(p,q,s,t,a,b) /\ SeenDone(s,a) => CompleteLocalConsumption(a) /\ Output(a)
  BY ObservedDoneAt, SMT DEF IndependentHypotheses
<1>3. IndependentHypotheses(p,q,s,t,a,b) /\ Right!SeenDone(t,b) => Right!CompleteLocalConsumption(b) /\ Right!Output(b)
  BY SharedNormalPremises, Right!ObservedDoneAt, SMT DEF IndependentHypotheses
<1>4. /\ EqualInputs(a,b) /\ CompleteLocalConsumption(a) /\ Output(a)
      /\ Right!CompleteLocalConsumption(b) /\ Right!Output(b)
      => Agree(a,b)
  BY SnapshotComparison, SharedProjection, SharedCompleteness, SMT
<1>5. QED BY <1>2, <1>3, <1>4, PTL DEF SeparateOccurrences, SeenDone, Right!SeenDone

THEOREM IndependentEffectiveCutAgreement ==
  IndependentEffectiveClaim
<1>1. SUFFICES ASSUME NEW p \in Peers, NEW q \in Peers,
                      NEW s \in Slots, NEW t \in Slots, NEW a, NEW b
               PROVE IndependentHypotheses(p,q,s,t,a,b) /\ EqualEffectiveInputs(a,b)
                     /\ SeparateOccurrences(s,t,a,b) => Agree(a,b)
  BY DEF IndependentEffectiveClaim
<1>2. IndependentHypotheses(p,q,s,t,a,b) /\ SeenDone(s,a) => CompleteLocalConsumption(a) /\ Output(a)
  BY ObservedDoneAt, SMT DEF IndependentHypotheses
<1>3. IndependentHypotheses(p,q,s,t,a,b) /\ Right!SeenDone(t,b) => Right!CompleteLocalConsumption(b) /\ Right!Output(b)
  BY SharedNormalPremises, Right!ObservedDoneAt, SMT DEF IndependentHypotheses
<1>4. /\ EqualEffectiveInputs(a,b) /\ CompleteLocalConsumption(a) /\ Output(a)
      /\ Right!CompleteLocalConsumption(b) /\ Right!Output(b)
      => Agree(a,b)
  BY EffectiveComparison, SharedProjection, SharedCompleteness, SMT
<1>5. QED BY <1>2, <1>3, <1>4, PTL DEF SeparateOccurrences, SeenDone, Right!SeenDone

=============================================================================
