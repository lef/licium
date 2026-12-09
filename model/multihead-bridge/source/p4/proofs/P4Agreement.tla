----------------------------- MODULE P4Agreement -----------------------------
EXTENDS P4LocalSuccess

\* The extra invariant concerns recorded output, not truth of the evaluator.
\* This domain check prevents EXCEPT over a missing record field from silently
\* doing nothing. No TypeOK, NormalSafety or successful trace is a premise.
OutKeys == {"phase","consumedMemberRows","resultRelation","stdout","resultPresent","status","stderr"}
Well(a) == OutKeys \subseteq DOMAIN a
Output(a) ==
  /\ a.resultPresent = TRUE /\ a.status = 0 /\ a.stderr = ""
  /\ a.resultRelation = ProjectConflictRows(a.consumedMemberRows)
  /\ a.stdout = SerializeConflictRows(a.resultRelation)
OutputOK(a) == Well(a) /\ (a.phase = "done" => Output(a))
OutputSlots == \A s \in Slots : OutputOK(Attempt(s))

LEMMA ActualUseValue ==
  ASSUME NEW a, NEW s, Well(a)
  PROVE LET b == UsedAttempt(a,s)
        IN Well(b) /\ b.phase = "done" /\ Output(b)
           /\ b.consumedMemberRows = a.heldMemberRows
  BY SMTT(12) DEF Well, OutKeys, Output, UsedAttempt
THEOREM ActualUseWrite ==
  \A s \in Slots : Well(Attempt(s)) /\ Use(s) =>
    LET b == Attempt(s)' IN b.phase = "done" /\ Output(b)
         /\ b.consumedMemberRows = Attempt(s).heldMemberRows
  BY ActualUseValue, SelectWrite, SMT DEF Use

LEMMA OutInitial == OutputOK(UnusedAttempt)
<1>1. UnusedAttempt.phase = "unused" BY DEF UnusedAttempt
<1>2. Well(UnusedAttempt)
  \* Reduce the literal record to its field domain, then check each
  \* enumerated key by positive membership, without comparing field values.
  BY ONLY IsaMT(
    "(simp only: extendDomain oneArgDomain addEltSubset_iff union_iff singleton_iff emptySubset, blast)",
    20)
    DEF UnusedAttempt, Well, OutKeys
<1>3. QED BY <1>1, <1>2, SMT DEF OutputOK
LEMMA OutInit == Init => OutputSlots
  BY OutInitial, SMT DEF Init, OutputSlots, Attempt
LEMMA OutOpen == \A a,r,l,i : Well(a) =>
  OutputOK([a EXCEPT !.phase = "open", !.request = r,
           !.availabilityAtOpenRows = l, !.availabilityAtOpenIds = i])
  BY SMT DEF OutputOK, Well, OutKeys
LEMMA OutApply == \A a,c : Well(a) =>
  OutputOK([a EXCEPT !.phase = "applied", !.appliedClaim = c])
  BY SMT DEF OutputOK, Well, OutKeys

\* Resolve cannot produce a done record. FactorIsActual from P4LocalSuccess
\* connects these smaller record operators to the unchanged actual definition.
LEMMA CapDomain ==
  \A a,l,sc : DOMAIN Capture(a,l,sc) = DOMAIN a
  BY SMT DEF Capture
LEMMA MemberDomain ==
  \A c,lh,m,h,rr,ri,br,bi : DOMAIN MemberCut(c,lh,m,h,rr,ri,br,bi) = DOMAIN c
  BY SMT DEF MemberCut
LEMMA BuildDomain ==
  \A c,lh,m,r,b : DOMAIN BuildCut(c,lh,m,r,b) = DOMAIN c
  BY MemberDomain, SMT DEF BuildCut
LEMMA OutFail ==
  \A a,why,err : Well(a) => OutputOK(Fail(a,why,err))
  BY SMT DEF OutputOK, Well, OutKeys, Fail
LEMMA OutReady ==
  \A a : Well(a) => OutputOK(Ready(a))
  BY SMT DEF OutputOK, Well, OutKeys, Ready
LEMMA OutBranch ==
  \A c,v,id,m,ok : Well(c) /\ Well(v) => OutputOK(Branch(c,v,id,m,ok))
  BY OutFail, OutReady, SMT DEF Branch
LEMMA OutResolveValue ==
  ASSUME NEW a, NEW p, NEW l, NEW r, Well(a)
  PROVE OutputOK(ResolvedAttempt(a,p,l,r))
<1> DEFINE sc == ScanLocal(l,a.request.rootOrder)
           c == Capture(a,l,sc)
           lh == RowsForIds(l,sc.memberIds)
           m == sc.memberIds \ RowIds(l)
           br == Borrow(p,m,r)
           v == BuildCut(c,lh,m,r,br)
<1>1. Well(c) BY CapDomain, SMT DEF Well, c
<1>2. Well(v) BY <1>1, BuildDomain, SMT DEF Well, v
<1>3. OutputOK(Branch(c,v,sc.missingRoot,m,m = {} \/ br \/ Partial(p,m)))
  BY <1>1, <1>2, OutBranch, SMT
<1>4. Factor(a,p,l,r) = Branch(c,v,sc.missingRoot,m,m = {} \/ br \/ Partial(p,m))
  BY DEF Factor, c,v,sc,lh,m,br
<1>5. QED BY <1>3, <1>4, FactorIsActual, SMT

LEMMA OutWrite ==
  \A s \in Slots : OutputOK(Attempt(s)) /\
     (Open(s) \/ Apply(s) \/ Resolve(s) \/ Use(s)) => OutputOK(Attempt(s)')
  BY OutOpen, OutApply, OutResolveValue, ActualUseValue, SelectWrite, SMT
     DEF Open, Apply, Resolve, Use, OutputOK
LEMMA OutStep == OutputSlots /\ [Next]_vars => OutputSlots'
  BY OutWrite, Writes, OtherWrite, Passive, SMT DEF Next, OutputSlots
THEOREM RecordedOutputsThroughout == Spec => []OutputSlots
  BY OutInit, OutStep, PTL DEF Spec

\* Pin semantic request inputs only (request.peer/slot name the distinct
\* observation and must not be equal). Every comparison below is on input.
EqualInputs(a,b) ==
  /\ a.localAtResolveRows = b.localAtResolveRows
  /\ a.request.rootOrder = b.request.rootOrder
  /\ a.request.rootIds = b.request.rootIds /\ a.request.pinText = b.request.pinText
  /\ a.request.command = b.request.command /\ a.request.claimId = b.request.claimId
  /\ a.request.semanticProfile = b.request.semanticProfile
  /\ a.request.checkedDefinitionRows = b.request.checkedDefinitionRows
  /\ a.request.implementationSourcePins = b.request.implementationSourcePins
  /\ a.request.checkerAssumption = b.request.checkerAssumption
  /\ a.appliedClaim = b.appliedClaim
Agree(a,b) ==
  /\ CompleteLocalConsumption(a) /\ CompleteLocalConsumption(b)
  /\ a.consumedRootRows = b.consumedRootRows
  /\ a.consumedMemberRows = b.consumedMemberRows
  /\ a.consumedMemberIds = b.consumedMemberIds
  /\ a.resultPresent = TRUE /\ b.resultPresent = TRUE
  /\ a.resultRelation = b.resultRelation /\ a.stdout = b.stdout
  /\ a.status = 0 /\ b.status = 0 /\ a.stderr = "" /\ b.stderr = ""
LEMMA CutEquality ==
  ASSUME NEW a, NEW b, CompleteLocalConsumption(a), CompleteLocalConsumption(b),
         a.localAtResolveRows = b.localAtResolveRows, a.request.rootOrder = b.request.rootOrder
  PROVE a.consumedRootRows = b.consumedRootRows /\
        a.consumedMemberRows = b.consumedMemberRows /\ a.consumedMemberIds = b.consumedMemberIds
  BY SMT DEF CompleteLocalConsumption
LEMMA SnapshotComparison ==
  ASSUME NEW a, NEW b, CompleteLocalConsumption(a), CompleteLocalConsumption(b),
         Output(a), Output(b), EqualInputs(a,b)
  PROVE Agree(a,b)
  BY CutEquality, SMT DEF EqualInputs, Agree, Output

\* The record x is a rigid arbitrary snapshot (not a live variable). The
\* diamond only observes occurrence, and does not assert it will ever happen.
SeenRule(s,x) ==
  Spec /\ <>(Attempt(s) = x) => CompleteLocalConsumption(x) /\ Output(x)
\* Only rigid facts enter this proof: keep membership separate from NEW.
LOCAL LEMMA SnapshotExclusion ==
  ASSUME NEW s, NEW x, s \in Slots, x.phase = "done",
         ~(CompleteLocalConsumption(x) /\ Output(x))
  PROVE [](OutputSlots /\ SuccessLocalCompleteness => ~(Attempt(s) = x))
<1>1. OutputSlots /\ SuccessLocalCompleteness => ~(Attempt(s) = x)
  BY SMT DEF OutputSlots, OutputOK, SuccessLocalCompleteness
<1>2. QED BY <1>1, PTL
THEOREM ObservedDone ==
  ASSUME NEW s \in Slots, NEW x, Mode = "N", SentinelSeparated, x.phase = "done"
  PROVE SeenRule(s,x)
<1>1. Spec => [](SuccessLocalCompleteness /\ AllGood) BY LocalSuccessThroughout
<1>2. CASE ~(CompleteLocalConsumption(x) /\ Output(x))
  <2>1. [](OutputSlots /\ SuccessLocalCompleteness => ~(Attempt(s) = x))
    BY <1>2, SnapshotExclusion, SMT
  <2>2. QED BY <1>1, <2>1, RecordedOutputsThroughout, PTL DEF SeenRule
<1>3. CASE CompleteLocalConsumption(x) /\ Output(x)
  BY <1>3, PTL DEF SeenRule
<1>4. QED BY <1>2, <1>3, SMT

THEOREM CrossTimeTwoPeerAgreement ==
  ASSUME NEW ds \in {SlotD1,SlotD2}, NEW es \in {SlotE1,SlotE2}, NEW a, NEW b,
         Mode = "N", SentinelSeparated, a.phase = "done", b.phase = "done", EqualInputs(a,b)
  PROVE Spec /\ <>(Attempt(ds) = a) /\ <>(Attempt(es) = b) => Agree(a,b)
<1>1. ds \in Slots /\ es \in Slots BY SMT DEF Slots
<1>2. SeenRule(ds,a) /\ SeenRule(es,b) BY <1>1, ObservedDone, SMT
<1>3. CompleteLocalConsumption(a) /\ Output(a) /\ CompleteLocalConsumption(b) /\ Output(b)
        => Agree(a,b) BY SnapshotComparison, SMT
<1>4. QED BY <1>2, <1>3, PTL DEF SeenRule
=============================================================================
