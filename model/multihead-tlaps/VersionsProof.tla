---------------- MODULE VersionsProof ----------------
EXTENDS Versions, TLAPS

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

LEMMA SupportedHeads == \A i : Params =>
  \A r \in VersionHeads(i) : r \in FixtureRoots /\ ReceivedRoot(i,r)
  BY SMT DEF Params, VersionHeads, Stored, FixtureRoots, MainRoots, ReceivedRoot, Root, Bundle
LEMMA LocalSupport == \A i : Params /\ i \subseteq Events => Support(i,Canon(i))
  BY SupportedHeads, SMT DEF Support, Canon, AtBasis, Mode
LEMMA NoForeign == \A i : Params /\ i \subseteq Events => ~ReceivedRoot(i,Foreign)
  BY SMT DEF Params, Separated, ReceivedRoot, Events, VersionEvents, Root, Fact
LEMMA Character == \A i : Params /\ i \subseteq Events => VersionHeads(i) = Front(i)
<1>1. \A i : Params /\ i \subseteq Events =>
       Stored(i) = {r \in MainRoots : ReceivedRoot(i,r)}
  BY NoForeign, SMT DEF Params, Separated, Stored, ReceivedRoot, FixtureRoots, MainRoots, Root, Bundle
<1>2. \A s : Params /\ s \subseteq MainRoots =>
  \A r : (r \in UNION {Parents(t) : t \in s}) <=>
    ((r = Base /\ (\E t \in Branches : t \in s)) \/ (r \in Branches /\ Merge \in s))
  BY SMT DEF Params, Separated, MainRoots, Parents
<1>3. QED BY <1>1, <1>2, SMT DEF Params, Separated, VersionHeads, Front, ExpectedVersionHead, MainRoots, ReceivedRoot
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
