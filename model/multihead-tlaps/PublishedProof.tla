---------------- MODULE PublishedProof ----------------
EXTENDS Published, TLAPS

LEMMA Determinacy == \A i,f,k : Observe(i,f,k) = Canon(i)
  BY SMT DEF Observe, Canon, ChooseBasis, Fault
LEMMA Initial == Init => Coherent
  BY Determinacy, SMT DEF Init, Coherent
LEMMA AddStep == \A p \in Peers, e \in Events : Coherent /\ New(p,e) => Coherent'
  BY Determinacy, SMT DEF New, Coherent
LEMMA DuplicateStep == \A p \in Peers, e \in Events : Coherent /\ Repeat(p,e) => Coherent'
  BY Determinacy, SMT DEF Repeat, Coherent
LEMMA Preserve == Coherent /\ [Next]_vars => Coherent'
  BY AddStep, DuplicateStep, SMT DEF Next, Coherent, vars
THEOREM Induction == Spec => []Coherent
  BY Initial, Preserve, PTL DEF Spec
LEMMA CutState == Coherent => CutFunction
  BY SMT DEF Coherent, CutFunction
THEOREM EvalOnlyCut == Spec => []CutFunction
  BY CutState, Induction, PTL
LEMMA SameState == CutFunction => SameCutAgreement
  BY SMT DEF CutFunction, SameCutAgreement
THEOREM SameCuts == Spec => []SameCutAgreement
  BY EvalOnlyCut, SameState, PTL
LEMMA SameValue == Coherent /\ Coherent' =>
  [\A p \in Peers : inbox'[p] = inbox[p] => result'[p] = result[p]]_vars
  BY SMT DEF Coherent, vars
THEOREM Duplicate == Spec => DuplicateStable
  BY Induction, SameValue, PTL DEF DuplicateStable
LEMMA ReplayStep == Coherent /\ [Next]_vars => ReplaySemantic
<1>1. \A p \in Peers, e \in Events : Coherent /\ Repeat(p,e) => UNCHANGED result
  BY Determinacy, SMT DEF Repeat, Coherent
<1>2. QED BY <1>1, SMT DEF Next, New, Repeat, ReplaySemantic, vars
THEOREM ReplayPreservesSemanticState ==
  Spec => [][replay' => UNCHANGED <<inbox,firstBranch,result>>]_vars
  BY Induction, ReplayStep, PTL DEF Spec, ReplaySemantic

LEMMA Accepted == \A i : Params => Published(i) = {r \in MainRoots : AcceptedMain(i,r)}
  BY SMT DEF Params, Separated, Published, AcceptedMain, Stored, MainRoots, FixtureRoots, Root, Bundle, Publication, Attest
LEMMA SupportedHeads == \A i : Params => \A r \in PublishedHeads(i) :
  r \in FixtureRoots /\ ReceivedRoot(i,r) /\ AcceptedMain(i,r)
  BY Accepted, SMT DEF PublishedHeads, AcceptedMain, MainRoots, FixtureRoots, ReceivedRoot
LEMMA LocalSupport == \A i : Params /\ i \subseteq Events => Support(i,Canon(i))
  BY SupportedHeads, SMT DEF Support, Canon, AtBasis, Mode
LEMMA Character == \A i : Params /\ i \subseteq Events => PublishedHeads(i) = Front(i)
<1>1. Params => Parents(Base) = {} /\ Parents(Merge) = Branches
                 /\ (\A b \in Branches : Parents(b) = {Base})
  BY SMT DEF Params, Separated, Parents
<1>2. Params => Ancestors(Base) = {} /\ (\A b \in Branches : Ancestors(b) = {Base})
  BY <1>1, SMT DEF Ancestors
<1>3. Params => Ancestors(Merge) = Branches \cup {Base}
  BY <1>1, SMT DEF Ancestors, Params
<1>4. \A s : Params /\ s \subseteq MainRoots =>
  \A r : (r \in UNION {Ancestors(t) : t \in s}) <=>
    ((r = Base /\ (\E t \in Branches \cup {Merge} : t \in s)) \/ (r \in Branches /\ Merge \in s))
  BY <1>2, <1>3, SMT DEF Params, Separated, MainRoots
<1>5. QED BY Accepted, <1>4, SMT DEF Params, Separated, PublishedHeads, Front, ExpectedPublishedHead, MainRoots, AcceptedMain
LEMMA LocalFront == \A i : Params /\ i \subseteq Events =>
  Canon(i).heads = Front(i) /\ Canon(i).basis = Canon(i).heads
  BY Character, SMT DEF Canon, AtBasis


LEMMA Rigid == Params => Params' OBVIOUS
LEMMA Fixed == Spec => []Params BY Rigid, PTL DEF Spec
LEMMA SupportState == Params /\ Coherent => NoPhantom
  BY LocalSupport, SMT DEF Coherent, NoPhantom, Support, Fact
THEOREM NoPhantomThroughout == Spec => []NoPhantom
  BY Induction, Fixed, SupportState, PTL
LEMMA ExactState == Params /\ Coherent => ExactFrontier
  BY LocalFront, SMT DEF Coherent, Mode, ExactFrontier, Front
THEOREM ExactThroughout == Spec => []ExactFrontier
  BY Induction, Fixed, ExactState, PTL
=============================================================================
