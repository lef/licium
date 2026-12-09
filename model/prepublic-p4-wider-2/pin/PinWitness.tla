---------------------------- MODULE PinWitness ----------------------------
EXTENDS PinFacts, TLC
VARIABLE pc
state == <<pc, vars>>
Start == Init /\ pc = 0
Move ==
  CASE pc = 0 -> Issue
    [] pc = 1 -> ReceiveNew(PeerD,RowRE) [] pc = 2 -> ReceiveNew(PeerD,RowUE)
    [] pc = 3 -> ReceiveNew(PeerE,RowRD) [] pc = 4 -> ReceiveNew(PeerE,RowUD)
    [] pc = 5 -> Open(SlotD1)  [] pc = 6 -> Apply(SlotD1)
    [] pc = 7 -> Resolve(SlotD1) [] pc = 8 -> Use(SlotD1)
    [] pc = 9 -> Open(SlotE1)  [] pc = 10 -> Apply(SlotE1)
    [] pc = 11 -> Resolve(SlotE1) [] pc = 12 -> Use(SlotE1)
    [] pc = 13 -> Open(SlotE2) [] pc = 14 -> Apply(SlotE2)
    [] pc = 15 -> Resolve(SlotE2) [] pc = 16 -> Use(SlotE2)
Step == IF pc = 17 THEN UNCHANGED state ELSE Move /\ pc' = pc+1
Schedule == Start /\ [][Step]_state
ProjectedSteps == [][Next]_vars

\* A deliberately separate operator probe, outside the reachable requests.
\* Replace one selected root with existing r0 on the identical full inventory.
SelectionProbe ==
  LET cut == ScanLocal(UniverseRows, <<"r-d","r0">>)
      rows == RowsForIds(UniverseRows,cut.memberIds)
  IN /\ cut.missingRoot = NoRecord /\ cut.resolvedRootRows = {RowRD,RowR0}
     /\ cut.memberIds = DeclaredMembersRD
     /\ ProjectConflictRows(rows) = {<<"compatible","def-compatible","0","compatible">>}
     /\ ExpectedCompleteRelation # ProjectConflictRows(rows)

Witness ==
  LET d == Attempt(SlotD1) e == Attempt(SlotE1) same == Attempt(SlotE2)
  IN /\ pc = 17 /\ Mode = "N" /\ SentinelSeparated
     /\ d.phase = "done" /\ e.phase = "done" /\ same.phase = "done"
     /\ d.request.pinText = "r-d,r-e" /\ e.request.pinText = "label-e1"
     /\ same.request.pinText = "r-d,r-e"
     /\ d.localAtResolveRows = UniverseRows
     /\ d.request.rootOrder = <<"r-d","r-e">> /\ d.request.rootIds = {"r-d","r-e"}
     /\ EqualExceptPin(d,e) /\ ~EqualInputs(d,e) /\ Agree(d,e)
     /\ EqualInputs(d,same) /\ Agree(d,same)
     /\ d.resultInput.request = d.request /\ e.resultInput.request = e.request
     /\ d.resultInput # e.resultInput
     /\ d.resultRelation = ExpectedCompleteRelation
     /\ SelectionProbe
Observation ==
  LET d == Attempt(SlotD1) e == Attempt(SlotE1) same == Attempt(SlotE2)
  IN <<"C5", pc, d.request.pinText, e.request.pinText, same.request.pinText,
       EqualInputs(d,e), EqualExceptPin(d,e), Agree(d,e),
       EqualInputs(d,same), Agree(d,same), Cardinality(d.resultRelation),
       Len(d.stdout), SelectionProbe>>
WitnessAtEnd == IF pc = 17 THEN Witness /\ PrintT(Observation) ELSE TRUE
NoWitness == ~Witness
OnPath ==
  /\ (pc = 9 => Attempt(SlotD1).phase = "done" /\ Attempt(SlotE1).phase = "unused")
  /\ (pc = 13 => Attempt(SlotE1).phase = "done" /\ Attempt(SlotE2).phase = "unused")
=============================================================================
