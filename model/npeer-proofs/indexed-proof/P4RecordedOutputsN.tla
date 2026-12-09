----------------------------- MODULE P4RecordedOutputsN -----------------------------
EXTENDS P4LocalSuccessN

\* The extra invariant concerns recorded output, not truth of the evaluator.
\* This domain check prevents EXCEPT over a missing record field from silently
\* doing nothing. No TypeOK, NormalSafety or successful trace is a premise.
LEMMA ActualUseValue ==
  ASSUME NEW a, NEW s, Well(a)
  PROVE LET b == UsedAttempt(a,s)
        IN Well(b) /\ b.phase = "done" /\ Output(b)
           /\ b.consumedMemberRows = a.heldMemberRows
  BY SMTT(12) DEF Well, OutKeys, Output, UsedAttempt
THEOREM ActualUseWrite ==
  \A s \in Slots : AttemptDomain /\ Well(Attempt(s)) /\ Use(s) =>
    LET b == Attempt(s)' IN b.phase = "done" /\ Output(b)
         /\ b.consumedMemberRows = Attempt(s).heldMemberRows
  BY ActualUseValue, SelectWrite, SMT DEF Use, SelectWriteObligation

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
  \A s \in Slots : AttemptDomain /\ OutputOK(Attempt(s)) /\
     (Open(s) \/ Apply(s) \/ Resolve(s) \/ Use(s)) => OutputOK(Attempt(s)')
  BY OutOpen, OutApply, OutResolveValue, ActualUseValue, SelectWrite, SMT
     DEF Open, Apply, Resolve, Use, OutputOK, SelectWriteObligation
LEMMA OutStep ==
  OutputStepObligation
<1>1. \A s \in Slots :
        AttemptDomain /\ OutputSlots /\ ActiveAt(s) => OutputOK(Attempt(s)')
  BY OutWrite, SMT DEF OutputSlots, ActiveAt
<1>6. \A s \in Slots :
        OutputSlots /\ OutputOK(Attempt(s)') /\ (\A t \in Slots : s # t => UNCHANGED Attempt(t))
        => OutputSlots'
  BY SMT DEF OutputSlots
<1>7. \A s \in Slots :
        AttemptDomain /\ OutputSlots /\ ActiveAt(s) => OutputSlots'
  BY <1>1, <1>6, OtherSlotsFramed, SMT
<1>2. OutputSlots /\ UNCHANGED attempts => OutputSlots'
  BY SMT DEF OutputSlots, Attempt
<1>3. OutputInv /\ [Next]_vars => AttemptDomain'
  BY AttemptStep, SMT DEF OutputInv
<1>4. OutputInv /\ [Next]_vars => OutputSlots'
  BY <1>7, <1>2, Passive, SMT DEF Next, ActiveAt, OutputInv, PassiveObligation
<1>5. QED BY <1>3, <1>4, SMT DEF OutputStepObligation, OutputInv

LEMMA OutInitObligation ==
  OutputInitObligation
  BY AttemptInit, OutInit, SMT DEF OutputInitObligation, OutputInv

THEOREM RecordedOutputsThroughout ==
  Spec => []OutputSlots
<1>1. Init => OutputInv BY OutInitObligation DEF OutputInitObligation
<1>2. OutputInv /\ [Next]_vars => OutputInv' BY OutStep DEF OutputStepObligation
<1>3. QED BY <1>1, <1>2, PTL DEF Spec, OutputInv

\* Rigid snapshot facts stay outside the temporal inference. A diamond
\* witnesses an observation, not a claim that any slot eventually succeeds.
LOCAL LEMMA SnapshotExclusion ==
  ASSUME NEW s, NEW a, s \in Slots, a.phase = "done",
         ~(CompleteLocalConsumption(a) /\ Output(a))
  PROVE [](OutputSlots /\ SuccessLocalCompleteness => ~(Attempt(s) = a))
<1>1. OutputSlots /\ SuccessLocalCompleteness => ~(Attempt(s) = a)
  BY SMT DEF OutputSlots, OutputOK, SuccessLocalCompleteness
<1>2. QED BY <1>1, PTL

THEOREM ObservedDoneAt ==
  ASSUME NEW s \in Slots, NEW a, NormalPremises, a.phase = "done"
  PROVE SeenDone(s,a) => CompleteLocalConsumption(a) /\ Output(a)
<1>1. Spec => [](SuccessLocalCompleteness /\ AllGood) BY LocalSuccessThroughout
<1>2. CASE ~(CompleteLocalConsumption(a) /\ Output(a))
  <2>1. [](OutputSlots /\ SuccessLocalCompleteness => ~(Attempt(s) = a))
    BY <1>2, SnapshotExclusion, SMT
  <2>2. QED BY <1>1, <2>1, RecordedOutputsThroughout, PTL DEF SeenDone
<1>3. CASE CompleteLocalConsumption(a) /\ Output(a)
  BY <1>3, PTL
<1>4. QED BY <1>2, <1>3, SMT

THEOREM ObservedDone ==
  ObservedDoneObligation
  BY ObservedDoneAt, SMT DEF ObservedDoneObligation

=============================================================================
