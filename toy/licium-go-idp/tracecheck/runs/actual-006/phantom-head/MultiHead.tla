------------------------------ MODULE MultiHead ------------------------------
EXTENDS Naturals, FiniteSets

CONSTANTS BranchCount, PeerCount, Mode, SplitEvidence, Fault

ASSUME /\ BranchCount \in Nat /\ BranchCount >= 2
       /\ PeerCount \in Nat /\ PeerCount >= 2
       /\ Mode \in {"versions", "published"}
       /\ SplitEvidence \in BOOLEAN
       /\ Fault \in {"none", "arrival", "duplicate", "phantom"}

Peers == 1..PeerCount
Branches == 1..BranchCount
Base == 0
Merge == BranchCount + 1
Foreign == BranchCount + 2
Ghost == BranchCount + 3
MainRoots == {Base, Merge} \cup Branches
FixtureRoots == MainRoots \cup {Foreign}

Root(r) == <<"root", r>>
Publication(r) == <<"publication", r>>
Attest(r) == <<"attestation", r>>
Bundle(r) == <<"bundle", r>>
Fact(f) == <<"fact", f>>

\* 1 is a grant; 2 retracts that grant on the same pinned lineage.
\* 0 is neutral and present from the start. Merge does not resolve the conflict.
Members(r) == CASE r = Merge -> {1, 2}
                 [] r \in {1, 2} -> {r}
                 [] OTHER -> {0}
Parents(r) == CASE r \in Branches -> {Base}
                 [] r = Merge -> Branches
                 [] r = Foreign -> {Merge}
                 [] OTHER -> {}

VersionEvents == {Root(r) : r \in Branches \cup {Merge}} \cup {Fact(1), Fact(2)}
EvidenceEvents(rs) == {Root(r) : r \in rs} \cup {Publication(r) : r \in rs}
                      \cup {Attest(r) : r \in rs}
PublicationEvents == (IF SplitEvidence THEN EvidenceEvents(Branches)
                      ELSE {Bundle(r) : r \in Branches})
                     \cup EvidenceEvents({Merge}) \cup {Bundle(Foreign)}
Events == IF Mode = "versions" THEN VersionEvents ELSE PublicationEvents

Stored(i) == {Base} \cup {r \in FixtureRoots : Root(r) \in i \/ Bundle(r) \in i}
Published(i) == {Base} \cup
  {r \in MainRoots : Bundle(r) \in i \/
    /\ r \in Stored(i) /\ Publication(r) \in i /\ Attest(r) \in i}

\* E74: only direct parents recorded by locally stored Roots hide an ID.
VersionHeads(i) == Stored(i) \ (UNION {Parents(r) : r \in Stored(i)})

\* E45: parent-edge metadata is a fixed fixture catalog, independent of cuts.
\* The longest possible path in this fixture has three edges.
Ancestors(r) == LET a == Parents(r)
                    b == a \cup (UNION {Parents(t) : t \in a})
                IN b \cup (UNION {Parents(t) : t \in b})
PublishedHeads(i) == LET accepted == Published(i)
                     IN accepted \ (UNION {Ancestors(r) : r \in accepted})

\* Faults alter the evaluation's recorded basis without changing the inventory.
ChooseBasis(hs, f, repeated, i) ==
  CASE Fault = "arrival" /\ f \in hs /\ Cardinality(hs \cap Branches) >= 2 -> {f}
    [] Fault = "duplicate" /\ repeated -> {}
    [] Fault = "phantom" /\ i # {} -> hs \cup {Ghost}
    [] OTHER -> hs

ObserveVersions(i, f, repeated) ==
  LET hs == VersionHeads(i)
      basis == ChooseBasis(hs, f, repeated, i)
      selected == UNION {Members(r) : r \in basis}
      available == {0} \cup {x \in {1, 2} : Fact(x) \in i}
      complete == selected \subseteq available
  IN [heads |-> hs, basis |-> basis,
      rows |-> IF complete THEN UNION {{<<r, x>> : x \in Members(r)} : r \in basis} ELSE {},
      strict |-> IF ~complete THEN "incomplete" ELSE
                 IF {1, 2} \subseteq selected THEN "conflict" ELSE "complete",
      compatible |-> IF complete THEN "complete" ELSE "incomplete",
      conflictWitness |-> IF complete /\ {1, 2} \subseteq selected THEN {<<1, 2>>} ELSE {}]

ObservePublished(i, f, repeated) ==
  LET hs == PublishedHeads(i)
      basis == ChooseBasis(hs, f, repeated, i)
  IN [heads |-> hs, basis |-> basis,
      rows |-> UNION {{<<r, x>> : x \in Members(r)} : r \in basis},
      diagnostic |-> IF Cardinality(basis) > 1 THEN "concurrent-heads" ELSE "none"]

Observe(i, f, repeated) == IF Mode = "versions" THEN ObserveVersions(i, f, repeated)
                          ELSE ObservePublished(i, f, repeated)

VARIABLES inbox, firstBranch, result, replay
vars == <<inbox, firstBranch, result, replay>>

Init == /\ inbox = [p \in Peers |-> {}]
        /\ firstBranch = [p \in Peers |-> 0]
        /\ result = [p \in Peers |-> Observe({}, 0, FALSE)]
        /\ replay = FALSE

New(p, e) ==
  /\ e \notin inbox[p]
  /\ LET newCut == inbox[p] \cup {e}
         f == IF firstBranch[p] = 0 /\ e[1] \in {"root", "bundle"} /\ e[2] \in Branches
              THEN e[2] ELSE firstBranch[p]
     IN /\ inbox' = [inbox EXCEPT ![p] = newCut]
        /\ firstBranch' = [firstBranch EXCEPT ![p] = f]
        /\ result' = [result EXCEPT ![p] = Observe(newCut, f, FALSE)]
        /\ replay' = FALSE

Repeat(p, e) ==
  /\ e \in inbox[p]
  /\ UNCHANGED <<inbox, firstBranch>>
  /\ result' = [result EXCEPT ![p] = Observe(inbox[p], firstBranch[p], TRUE)]
  /\ replay' = TRUE

Next == \E p \in Peers, e \in Events : New(p, e) \/ Repeat(p, e)
Spec == Init /\ [][Next]_vars

\* Same actual cut, two independently scheduled receivers, not f(x)=f(x).
SameCutAgreement == \A p, q \in Peers : inbox[p] = inbox[q] => result[p] = result[q]

\* This is an implied action, not a comparison of two identical expressions.
\* A duplicate is an observable transition even when result is preserved.
DuplicateStable == [] [\A p \in Peers : inbox'[p] = inbox[p] => result'[p] = result[p]]_vars

\* Source-level support obligations; do not call the candidate frontier or View.
ReceivedRoot(i, r) == r = Base \/ <<"root", r>> \in i \/ <<"bundle", r>> \in i
AcceptedMain(i, r) == r = Base \/ (r \in Branches \cup {Merge} /\
  (<<"bundle", r>> \in i \/ (<<"root", r>> \in i /\ <<"publication", r>> \in i
                                           /\ <<"attestation", r>> \in i)))
NoPhantom == \A p \in Peers :
  LET i == inbox[p] v == result[p] IN
  /\ \A r \in v.heads \cup v.basis :
       /\ r \in FixtureRoots
       /\ ReceivedRoot(i, r)
       /\ IF Mode = "published" THEN AcceptedMain(i, r) ELSE TRUE
  /\ \A pair \in v.rows :
       /\ pair[1] \in v.basis
       /\ pair[2] \in Members(pair[1])
       /\ IF Mode = "versions" THEN pair[2] = 0 \/ <<"fact", pair[2]>> \in i ELSE TRUE

\* A second, fixture-specific frontier oracle: tests membership characterizations
\* directly instead of calling the candidate's hiding/reachability functions.
ExpectedVersionHead(i, r) ==
  IF r = Base THEN ~\E b \in Branches : ReceivedRoot(i, b)
  ELSE IF r = Merge THEN ReceivedRoot(i, r)
  ELSE r \in Branches /\ ReceivedRoot(i, r) /\ ~ReceivedRoot(i, Merge)
ExpectedPublishedHead(i, r) ==
  IF r = Base THEN ~\E b \in Branches \cup {Merge} : AcceptedMain(i, b)
  ELSE IF r = Merge THEN AcceptedMain(i, r)
  ELSE r \in Branches /\ AcceptedMain(i, r) /\ ~AcceptedMain(i, Merge)
ExactFrontier == \A p \in Peers :
  /\ result[p].heads = {r \in MainRoots : IF Mode = "versions"
                        THEN ExpectedVersionHead(inbox[p], r)
                        ELSE ExpectedPublishedHead(inbox[p], r)}
  /\ result[p].basis = result[p].heads

ResultBoundary == \A p \in Peers :
  LET v == result[p] i == inbox[p] IN
  IF Mode = "versions" THEN
    LET h == v.heads
        g == 1 \in h \/ Merge \in h
        r == 2 \in h \/ Merge \in h
        ready == (g => <<"fact", 1>> \in i) /\ (r => <<"fact", 2>> \in i)
    IN /\ v.compatible = IF ready THEN "complete" ELSE "incomplete"
       /\ v.strict = IF ~ready THEN "incomplete" ELSE
                     IF g /\ r THEN "conflict" ELSE "complete"
       /\ v.conflictWitness = IF ready /\ g /\ r THEN {<<1, 2>>} ELSE {}
       /\ v.rows = IF ready THEN {row \in h \X (0..2) : row[2] \in Members(row[1])} ELSE {}
  ELSE /\ v.diagnostic = IF \E a, b \in v.heads : a # b THEN "concurrent-heads" ELSE "none"
       /\ v.rows = {row \in v.heads \X (0..2) : row[2] \in Members(row[1])}

\* Intentionally false controls: look for actual healthy coverage states.
NoOppositeOrderWitness == ~\E p, q \in Peers :
  /\ firstBranch[p] = 1 /\ firstBranch[q] = 2
  /\ inbox[p] = inbox[q] /\ result[p] = result[q]
  /\ result[p].heads = Branches
  /\ IF Mode = "versions" THEN result[p].strict = "conflict" /\ result[p].compatible = "complete"
     ELSE result[p].diagnostic = "concurrent-heads"
NoMergeStageWitness == ~\E p \in Peers :
  /\ Mode = "published" /\ Root(Merge) \in inbox[p] /\ Publication(Merge) \in inbox[p]
  /\ Attest(Merge) \notin inbox[p] /\ result[p].heads = Branches
NoForeignAfterMergeWitness == ~\E p \in Peers :
  /\ Mode = "published" /\ Bundle(Foreign) \in inbox[p] /\ result[p].heads = {Merge}

=============================================================================
