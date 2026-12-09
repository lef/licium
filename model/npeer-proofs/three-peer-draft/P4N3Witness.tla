--------------------------- MODULE P4N3Witness ----------------------------
EXTENDS P4N3

\* Independent expected values come from the inherited P4Expected literals.
\* No ProjectConflictRows, SerializeConflictRows, or candidate success oracle
\* calculates these expected outputs. The candidate contributes observations.
ExpectedSelectedRows ==
  {row \in ExpectedUniverseRows : row[1] \in ExpectedSelectedMemberIds}

OracleCompletion(s) ==
  LET a == Attempt(s) IN
  IF a.phase # "done" THEN FALSE ELSE
    /\ a.request.slot = s /\ a.request.peer = SlotPeer(s)
    /\ a.request.rootOrder = ExpectedRootOrder /\ a.request.rootIds = ExpectedRootIds
    /\ a.request.pinText = "r-d,r-e"
    /\ a.localAtResolveRows = ExpectedUniverseRows
    /\ a.consumedRootRows = ExpectedRootRows
    /\ a.consumedMemberRows = ExpectedSelectedRows
    /\ a.consumedMemberIds = ExpectedSelectedMemberIds
    /\ a.resultPresent = TRUE /\ a.resultRelation = ExpectedCompleteRelation
    /\ a.stdout = ExpectedCompleteStdout /\ a.stderr = ExpectedSuccessStderr
    /\ a.status = ExpectedSuccessStatus
    /\ Seal(s) = a

CompletedHolders == {SlotPeer(s) : s \in {t \in Slots : OracleCompletion(t)}}
ThreeMatchingCompletions == /\ CompletedHolders = Peers
                            /\ Cardinality(CompletedHolders) = 3

\* Intentionally false if the desired state is reachable. No scheduling
\* restriction or witness predicate is added to Init, Next, or Spec.
NoThreeMatchingCompletions == ~ThreeMatchingCompletions

=============================================================================
