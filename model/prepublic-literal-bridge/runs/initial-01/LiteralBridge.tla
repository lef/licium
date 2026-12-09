--------------------------- MODULE LiteralBridge ---------------------------
EXTENDS P4Inputs, P4Expected
CONSTANT Mode
VARIABLE checked
Init == checked = FALSE
Next == checked' = TRUE
Spec == Init /\ [][Next]_checked

\* Expected is never used to compute input, parsed sets, projection or bytes.
ReadMembers(row) == IF Mode = "empty-parser" THEN {} ELSE ParseMembers(row)
Ids == ReadMembers(RowRD) \cup ReadMembers(RowRE)
Cut == RowsForIds(UniverseRows, Ids)
ActualRelation == ProjectConflictRows(Cut)
Text == SerializeConflictRows(ActualRelation)
ActualOutput == IF Mode = "drop-lf" THEN SubSeq(Text, 1, Len(Text)-1) ELSE Text

ExactRoots == ~checked \/ (RowRD = ExpectedRootRowD /\ RowRE = ExpectedRootRowE)
ExactMembers == ~checked \/ (ReadMembers(RowRD) = ExpectedMembersRD /\
                             ReadMembers(RowRE) = ExpectedMembersRE)
ExactCut == ~checked \/ (Cut = {r \in ExpectedUniverseRows :
                       r[1] \in ExpectedMembersRD \cup ExpectedMembersRE})
ExactRelation == ~checked \/ ActualRelation = ExpectedCompleteRelation
ExactBytes == ~checked \/ ActualOutput = ExpectedCompleteStdout
\* Witness target must be reached; cannot pass by never checking.
NoCheckedWitness == ~checked
=============================================================================
