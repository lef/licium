------------------------- MODULE P4StatementsN -------------------------
EXTENDS P4CandidateN

\* Proposed claim statements and proof targets ONLY. No theorem, assumption,
\* or proof omission here asserts any of them. Do not configure this as a TLC
\* gate: the captured baseline has not admitted proof escalation.

OutKeys == {"phase","consumedMemberRows","resultRelation","stdout","resultPresent","status","stderr"}
Well(a) == OutKeys \subseteq DOMAIN a
Output(a) ==
  /\ a.resultPresent = TRUE /\ a.status = 0 /\ a.stderr = ""
  /\ a.resultRelation = ProjectConflictRows(a.consumedMemberRows)
  /\ a.stdout = SerializeConflictRows(a.resultRelation)
OutputOK(a) == Well(a) /\ (a.phase = "done" => Output(a))
OutputSlots == \A s \in Slots : OutputOK(Attempt(s))

RecordedOutputsClaim == Spec => []OutputSlots

\* EXCEPT does not create an absent key. Unlike the old named scalar write,
\* selecting the value after PutAttempt requires the domain; this is itself
\* an inductive conclusion, not an assumption about the behavior.
AttemptDomain == DOMAIN attempts = Slots
OutputInv == AttemptDomain /\ OutputSlots
OutputInitObligation == Init => OutputInv
OutputStepObligation == OutputInv /\ [Next]_vars => OutputInv'
SelectWriteObligation ==
  \A s \in Slots : \A v : AttemptDomain /\ PutAttempt(s,v) =>
    Attempt(s)' = v /\ AttemptDomain'
OtherWriteObligation ==
  \A s,t \in Slots : \A v : s # t /\ PutAttempt(t,v) => UNCHANGED Attempt(s)
PassiveObligation ==
  (Issue \/ (\E p \in Peers : DuplicateRoot(p) \/ (\E row \in ReceiveRows(p) : ReceiveNew(p,row)))
         \/ Quiesce \/ UNCHANGED vars)
    => UNCHANGED attempts

\* Same comparison predicate as P4Agreement; the owner and slot identify
\* the observations and are deliberately not equated as semantic inputs.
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

SemanticRequest(a) ==
  LET r == a.request
  IN <<r.rootOrder,r.rootIds,r.pinText,r.command,r.claimId,r.semanticProfile,
       r.checkedDefinitionRows,r.implementationSourcePins,r.checkerAssumption,a.appliedClaim>>
SourceScan(a) == ScanLocal(a.localAtResolveRows,a.request.rootOrder)
SelectedSource(a) == RowsForIds(a.localAtResolveRows,SourceScan(a).memberIds)
EqualEffectiveInputs(a,b) ==
  /\ SemanticRequest(a) = SemanticRequest(b)
  /\ SourceScan(a).rootRows = SourceScan(b).rootRows
  /\ SelectedSource(a) = SelectedSource(b)

SentinelSeparated == \A p \in Peers : NoRecord \notin InventoryDomain(p)
NormalPremises == FixtureShape /\ Mode = "N" /\ SentinelSeparated
SeenDone(s,a) == Spec /\ <>(Attempt(s) = a)
ObservedDoneObligation ==
  \A s \in Slots : \A a :
    NormalPremises /\ a.phase = "done" /\ SeenDone(s,a)
      => CompleteLocalConsumption(a) /\ Output(a)

\* The diamonds can hold at different times. Neither claim orders them,
\* assumes eventually done, nor replaces actual observation with readiness.
SameHistoryClaim ==
  \A p,q \in Peers : \A s,t \in Slots : \A a,b :
    (/\ NormalPremises /\ p # q /\ SlotPeer(s) = p /\ SlotPeer(t) = q
     /\ a.phase = "done" /\ b.phase = "done" /\ EqualInputs(a,b)
     /\ Spec /\ <>(Attempt(s) = a) /\ <>(Attempt(t) = b)) => Agree(a,b)

SameHistoryEffectiveCutClaim ==
  \A p,q \in Peers : \A s,t \in Slots : \A a,b :
    (/\ NormalPremises /\ p # q /\ SlotPeer(s) = p /\ SlotPeer(t) = q
     /\ a.phase = "done" /\ b.phase = "done" /\ EqualEffectiveInputs(a,b)
     /\ Spec /\ <>(Attempt(s) = a) /\ <>(Attempt(t) = b)) => Agree(a,b)

=============================================================================
