----------------------------- MODULE P4LocalSuccessN -----------------------------
EXTENDS P4StatementsN, TLAPS

\* Source-only draft. Imports the statement's exact NormalPremises.
Keys == {"phase","reason","request","localAtResolveRows","localMissingMembers",
         "resolvedRootRows","resolvedMemberIds","localHeldMemberRows","heldMemberRows",
         "heldMemberIds","borrowedRows","borrowedIds","remoteAtResolveRows",
         "remoteAtResolveIds","consumedRootRows","consumedMemberRows","consumedMemberIds"}
Shape(a) == Keys \subseteq DOMAIN a

\* 'l' in ResolveFacts below is the *pre*-Resolve source inventory, neither
\* the slot's report nor the live inventory at Use.  No remote argument here.
Cut(a,l) ==
  LET sc == ScanLocal(l,a.request.rootOrder)
  IN /\ a.localAtResolveRows = l
     /\ sc.missingRoot = NoRecord
     /\ sc.memberIds \subseteq RowIds(l)
     /\ a.localMissingMembers = {}
     /\ a.resolvedRootRows = sc.resolvedRootRows
     /\ a.resolvedMemberIds = sc.memberIds
     /\ a.localHeldMemberRows = RowsForIds(l,sc.memberIds)
     /\ a.heldMemberRows = RowsForIds(l,sc.memberIds)
     /\ a.heldMemberIds = RowIds(a.heldMemberRows)
     /\ a.borrowedRows = NoRecord /\ a.borrowedIds = NoRecord
     /\ a.remoteAtResolveRows = NoRecord /\ a.remoteAtResolveIds = NoRecord
Consumed(a) ==
  /\ a.consumedRootRows = a.resolvedRootRows
  /\ a.consumedMemberRows = a.heldMemberRows
  /\ a.consumedMemberIds = a.heldMemberIds
Good(a) ==
  /\ Shape(a)
  /\ a.phase \in {"ready","done"} =>
       (a.localAtResolveRows # NoRecord /\ Cut(a,a.localAtResolveRows))
  /\ a.phase = "done" => Consumed(a)
AllGood == \A s \in Slots : Good(Attempt(s))

\* A failed local lookup cannot synthesize a Root. Conversely, a returned
\* non-sentinel Root is a full row from this same inventory, with the named ID.
LEMMA LookupOrigin ==
  ASSUME NEW l, NEW id
  PROVE LET row == CheckedRoot(l,id)
        IN row # NoRecord => (row \in l /\ row[1] = id /\ row[2] = "root")
<1>1. id \in RowIds(l) => \E r \in l : r[1] = id BY SMT DEF RowIds
<1>2. (\E r \in l : r[1] = id) =>
       LET row == CHOOSE r \in l : r[1] = id IN row \in l /\ row[1] = id
  BY SMT
<1>3. QED BY <1>1, <1>2, SMT DEF LocalRow, CheckedRoot
LEMMA PhysicalRootTest ==
  ASSUME NEW l, NEW o, o[1] # NoRecord, o[2] # NoRecord
  PROVE LET sc == ScanLocal(l,o)
        IN sc.missingRoot = NoRecord =>
           /\ sc.resolvedRootRows \subseteq l
           /\ \A id \in {o[1],o[2]} : \E r \in sc.resolvedRootRows : r[1] = id /\ r[2] = "root"
<1> DEFINE sc == ScanLocal(l,o)
           r1 == CheckedRoot(l,o[1])
           r2 == CheckedRoot(l,o[2])
<1>1. sc.missingRoot = NoRecord => (r1 # NoRecord /\ r2 # NoRecord)
  BY SMT DEF sc, ScanLocal, r1, r2
<1>2. sc.missingRoot = NoRecord /\ r1 # NoRecord /\ r2 # NoRecord =>
       sc.resolvedRootRows = {r1,r2}
  BY SMT DEF sc, ScanLocal, r1, r2
<1>3. r1 # NoRecord => (r1 \in l /\ r1[1] = o[1] /\ r1[2] = "root")
  BY LookupOrigin, SMT DEF r1
<1>4. r2 # NoRecord => (r2 \in l /\ r2[1] = o[2] /\ r2[2] = "root")
  BY LookupOrigin, SMT DEF r2
<1>5. QED BY <1>1, <1>2, <1>3, <1>4, SMT DEF sc
LEMMA FullLocalMembers ==
  ASSUME NEW l, NEW ids, ids \subseteq RowIds(l)
  PROVE RowsForIds(l,ids) \subseteq l /\ RowIds(RowsForIds(l,ids)) = ids
  BY SMT DEF RowsForIds, RowIds

LEMMA AttemptInit ==
  Init => AttemptDomain
  BY SMT DEF Init, AttemptDomain

LEMMA SelectWrite ==
  SelectWriteObligation
  BY SMT DEF SelectWriteObligation, PutAttempt, Attempt, AttemptDomain

LEMMA OtherWrite ==
  \A s,t \in Slots : \A v :
    AttemptDomain /\ s # t /\ PutAttempt(t,v) => UNCHANGED Attempt(s)
  BY SMT DEF PutAttempt, Attempt, AttemptDomain

LEMMA Writes ==
  \A s \in Slots : (Open(s) \/ Apply(s) \/ Resolve(s) \/ Use(s)) => \E v : PutAttempt(s,v)
  BY SMT DEF Open, Apply, Resolve, Use

LEMMA Passive ==
  PassiveObligation
  BY SMT DEF PassiveObligation, Issue, DuplicateRoot, ReceiveNew, Quiesce, vars, AttemptVars

LEMMA AttemptStep ==
  AttemptDomain /\ [Next]_vars => AttemptDomain'
  BY Writes, SelectWrite, Passive, SMT DEF Next, AttemptDomain, SelectWriteObligation, PassiveObligation

LEMMA InventoryIntro ==
  ASSUME NEW p, NEW x, x \subseteq ReceiveRows(p)
  PROVE InitialRows(p) \cup x \in InventoryDomain(p)
  BY SMT DEF InventoryDomain
LEMMA InitialInventory ==
  ASSUME NEW p
  PROVE InitialRows(p) \in InventoryDomain(p)
<1>1. {} \subseteq ReceiveRows(p) /\ InitialRows(p) \cup {} = InitialRows(p) BY SMT
<1>2. QED BY <1>1, InventoryIntro, SMT
LEMMA GrowInventory ==
  ASSUME NEW p, NEW l \in InventoryDomain(p), NEW r \in ReceiveRows(p)
  PROVE l \cup {r} \in InventoryDomain(p)
<1>1. PICK x \in SUBSET ReceiveRows(p) : l = InitialRows(p) \cup x
  BY SMT DEF InventoryDomain
<1>2. x \cup {r} \subseteq ReceiveRows(p) /\ l \cup {r} = InitialRows(p) \cup (x \cup {r})
  BY <1>1, SMT
<1>3. QED BY <1>2, InventoryIntro, SMT
\* Keep the map's domain alongside the permitted contents of each peer.
InventoryMap == DOMAIN inventory = Peers
LocalInventory == InventoryMap /\ \A p \in Peers : Rows(p) \in InventoryDomain(p)
LEMMA InventoryInitial ==
  Init => LocalInventory
  BY InitialInventory, SMT DEF Init, LocalInventory, InventoryMap, Rows
LEMMA InventoryReceipt ==
  ASSUME NEW p \in Peers, NEW row \in ReceiveRows(p), LocalInventory, ReceiveNew(p,row)
  PROVE LocalInventory'
<1>1. InventoryMap' BY SMT DEF LocalInventory, InventoryMap, ReceiveNew
<1>2. Rows(p)' = Rows(p) \cup {row} BY SMT DEF ReceiveNew, Rows, LocalInventory, InventoryMap
<1>3. Rows(p)' \in InventoryDomain(p) BY <1>2, GrowInventory, SMT DEF LocalInventory
<1>4. \A q \in Peers : q # p => Rows(q)' = Rows(q)
  BY SMT DEF ReceiveNew, Rows, LocalInventory, InventoryMap
<1>5. QED BY <1>1, <1>3, <1>4, SMT DEF LocalInventory
LEMMA InventoryPassive ==
  (Issue \/ (\E s \in Slots : Open(s) \/ Apply(s) \/ Resolve(s) \/ Use(s))
         \/ (\E p \in Peers : DuplicateRoot(p)) \/ Quiesce \/ UNCHANGED vars)
    => UNCHANGED inventory
  BY SMT DEF Issue, Open, Apply, Resolve, Use, DuplicateRoot, Quiesce, vars
LEMMA InventoryStep ==
  LocalInventory /\ [Next]_vars => LocalInventory'
  BY InventoryReceipt, InventoryPassive, SMT DEF Next, LocalInventory, InventoryMap, Rows
LEMMA InventoryIsNotSentinel ==
  \A s \in Slots : NormalPremises /\ LocalInventory => Rows(SlotPeer(s)) # NoRecord
  BY SMT DEF SlotPeer, NormalPremises, FixtureShape, LocalInventory, SentinelSeparated

\* These tests do not presuppose that Resolve succeeded. They classify all
\* three possible outcomes using the independent pre-state inventory.
ResolveFacts(a,b,l) ==
  LET sc == ScanLocal(l,a.request.rootOrder)
  IN /\ Shape(b) /\ b.request = a.request /\ b.localAtResolveRows = l
     /\ IF sc.missingRoot # NoRecord THEN b.phase = "failed" /\ b.reason = "missing-root"
        ELSE IF ~(sc.memberIds \subseteq RowIds(l))
             THEN b.phase = "failed" /\ b.reason = "missing-member"
             ELSE b.phase = "ready" /\ Cut(b,l)
\* Factor the candidate's *expression*, not its transition system. FactorIsActual
\* checks all branches and values definitionally before the shorter lemmas use it.
Capture(a,l,sc) ==
  [a EXCEPT !.localAtResolveRows = l, !.localAtResolveIds = RowIds(l),
   !.checkedRootOrder = sc.rootOrder, !.checkedRootRows = sc.rootRows,
   !.checkedRootMembers = sc.rootMembers, !.missingRoot = sc.missingRoot,
   !.resolvedRootRows = sc.resolvedRootRows, !.resolvedMembers = sc.resolvedMembers,
   !.resolvedMemberIds = sc.memberIds]
MemberCut(c,lh,m,h,rr,ri,br,bi) ==
  [c EXCEPT !.localHeldMemberRows = lh, !.localHeldMemberIds = RowIds(lh),
   !.localMissingMembers = m, !.heldMemberRows = h, !.heldMemberIds = RowIds(h),
   !.remoteAtResolveRows = rr, !.remoteAtResolveIds = ri, !.borrowedRows = br, !.borrowedIds = bi]
Fail(c,reason,err) == [c EXCEPT !.phase = "failed", !.reason = reason,
                                !.status = 2, !.stdout = "", !.stderr = err]
Ready(c) == [c EXCEPT !.phase = "ready"]
RootErr(id) == "E76_INCOMPLETE_ROOT: " \o id \o "\n"
MemberErr(m) == "E76_INCOMPLETE_ROOT: " \o (CHOOSE id \in m : TRUE) \o "\n"
Branch(c,v,id,m,ok) ==
  IF id # NoRecord THEN Fail(c,"missing-root",RootErr(id))
  ELSE IF ok THEN Ready(v) ELSE Fail(v,"missing-member",MemberErr(m))
BuildCut(c,lh,m,r,borrow) ==
  LET borrowed == IF borrow THEN RowsForIds(r,m) ELSE {}
  IN MemberCut(c,lh,m,lh \cup borrowed,
               IF borrow THEN r ELSE NoRecord,IF borrow THEN RowIds(r) ELSE NoRecord,
               IF borrow THEN borrowed ELSE NoRecord,IF borrow THEN RowIds(borrowed) ELSE NoRecord)
Fault(p,m) == p = FaultPeer /\ m = {RemoteFactId(p)}
Borrow(p,m,r) == Mode = "M-global" /\ Fault(p,m) /\ RemoteFactRow(p) \in r
Partial(p,m) == Mode = "M-partial" /\ Fault(p,m)
Factor(a,p,l,r) ==
  LET sc == ScanLocal(l,a.request.rootOrder) c == Capture(a,l,sc)
      lh == RowsForIds(l,sc.memberIds) m == sc.memberIds \ RowIds(l)
      borrow == Borrow(p,m,r)
  IN Branch(c,BuildCut(c,lh,m,r,borrow),sc.missingRoot,m,m = {} \/ borrow \/ Partial(p,m))
LEMMA FactorIsActual ==
  ASSUME NEW a, NEW p, NEW l, NEW r
  PROVE Factor(a,p,l,r) = ResolvedAttempt(a,p,l,r)
  BY DEF Factor, Branch, BuildCut, Fault, Borrow, Partial, RootErr, MemberErr,
         Capture, MemberCut, Fail, Ready, ResolvedAttempt

LEMMA NormalFlags ==
  \A p,m,r : Mode = "N" => (~Borrow(p,m,r) /\ ~Partial(p,m))
  BY SMT DEF Borrow,Partial
LEMMA BuildLocal ==
  \A c,lh,m,r,b : ~b => BuildCut(c,lh,m,r,b) = MemberCut(c,lh,m,lh,NoRecord,NoRecord,NoRecord,NoRecord)
  BY SMT DEF BuildCut
LEMMA NoFaultBranch ==
  ASSUME NEW c, NEW v, NEW id, NEW m, NEW br, NEW part, ~br, ~part
  PROVE Branch(c,v,id,m,m = {} \/ br \/ part) = Branch(c,v,id,m,m = {})
  BY SMT DEF Branch

Header(c,req,l) ==
  LET sc == ScanLocal(l,req.rootOrder)
  IN /\ Shape(c) /\ c.request = req /\ c.localAtResolveRows = l
     /\ c.resolvedRootRows = sc.resolvedRootRows /\ c.resolvedMemberIds = sc.memberIds
LEMMA CaptureHeader ==
  ASSUME NEW a, NEW l, Shape(a)
  PROVE Header(Capture(a,l,ScanLocal(l,a.request.rootOrder)),a.request,l)
  BY SMT DEF Capture, Header, Shape, Keys
LEMMA PreserveHeader ==
  ASSUME NEW c, NEW req, NEW l, NEW lh, NEW m, Header(c,req,l)
  PROVE Header(MemberCut(c,lh,m,lh,NoRecord,NoRecord,NoRecord,NoRecord),req,l)
  BY SMT DEF MemberCut, Header, Shape, Keys
LEMMA MemberCutReady ==
  ASSUME NEW c, NEW req, NEW l, Header(c,req,l),
         ScanLocal(l,req.rootOrder).missingRoot = NoRecord,
         ScanLocal(l,req.rootOrder).memberIds \subseteq RowIds(l)
  PROVE LET lh == RowsForIds(l,ScanLocal(l,req.rootOrder).memberIds)
        IN Cut(MemberCut(c,lh,{},lh,NoRecord,NoRecord,NoRecord,NoRecord),l)
  BY SMT DEF MemberCut, Header, Cut, Shape, Keys
LEMMA FinishReady ==
  ASSUME NEW c, NEW req, NEW l, Header(c,req,l), Cut(c,l)
  PROVE Header(Ready(c),req,l) /\ Cut(Ready(c),l) /\ Ready(c).phase = "ready"
  BY SMT DEF Ready, Header, Cut, Shape, Keys
LEMMA FinishFail ==
  ASSUME NEW c, NEW req, NEW l, NEW why, NEW err, Header(c,req,l)
  PROVE LET b == Fail(c,why,err)
        IN Header(b,req,l) /\ b.phase = "failed" /\ b.reason = why
  BY SMT DEF Fail, Header, Shape, Keys
LEMMA ComputeResolve ==
  ASSUME NEW a, NEW p, NEW l, NEW r, Shape(a), Mode = "N"
  PROVE ResolveFacts(a,ResolvedAttempt(a,p,l,r),l)
<1> DEFINE b == Factor(a,p,l,r)
           sc == ScanLocal(l,a.request.rootOrder)
           c == Capture(a,l,sc)
           lh == RowsForIds(l,sc.memberIds)
           m == sc.memberIds \ RowIds(l)
           v == MemberCut(c,lh,m,lh,NoRecord,NoRecord,NoRecord,NoRecord)
<1>1. Header(c,a.request,l) BY CaptureHeader, SMT DEF c, sc
<1>2. Header(v,a.request,l) BY <1>1, PreserveHeader, SMT DEF v
<1>3. lh \cup {} = lh /\ (m = {} <=> sc.memberIds \subseteq RowIds(l)) BY SMT DEF m
<1>0. ResolvedAttempt(a,p,l,r) = Branch(c,v,sc.missingRoot,m,m = {})
  <2>1. ResolvedAttempt(a,p,l,r) = b BY FactorIsActual DEF b
  <2>2. b = Branch(c,BuildCut(c,lh,m,r,Borrow(p,m,r)),sc.missingRoot,m,
                   m = {} \/ Borrow(p,m,r) \/ Partial(p,m))
    BY DEF b, Factor,c,m,lh,sc
  <2>3. ~Borrow(p,m,r) /\ ~Partial(p,m) BY NormalFlags
  <2>4. BuildCut(c,lh,m,r,Borrow(p,m,r)) = v BY <2>3, BuildLocal, SMT DEF v
  <2>5. Branch(c,v,sc.missingRoot,m,m = {} \/ Borrow(p,m,r) \/ Partial(p,m)) =
        Branch(c,v,sc.missingRoot,m,m = {})
    BY <2>3, NoFaultBranch, SMT
  <2>6. QED BY <2>1, <2>2, <2>4, <2>5
<1>4. CASE sc.missingRoot # NoRecord
  <2>1. ResolvedAttempt(a,p,l,r) = Fail(c,"missing-root",RootErr(sc.missingRoot))
    BY <1>0, <1>4, SMT DEF Branch
  <2>2. QED BY <1>1, <1>4, <2>1, FinishFail, SMT DEF Header, ResolveFacts, sc
<1>5. CASE sc.missingRoot = NoRecord /\ m # {}
  <2>1. ResolvedAttempt(a,p,l,r) = Fail(v,"missing-member",MemberErr(m))
    BY <1>0, <1>5, SMT DEF Branch
  <2>2. QED BY <1>2, <1>3, <1>5, <2>1, FinishFail, SMT DEF Header, ResolveFacts, sc
<1>6. CASE sc.missingRoot = NoRecord /\ m = {}
  <2>1. ResolvedAttempt(a,p,l,r) = Ready(v) BY <1>0, <1>6, SMT DEF Branch
  <2>2. Cut(v,l) BY <1>1, <1>3, <1>6, MemberCutReady, SMT DEF v, lh, sc
  <2>3. QED BY <1>2, <1>3, <1>6, <2>1, <2>2, FinishReady, SMT DEF Header, ResolveFacts, sc
<1>7. QED BY <1>4, <1>5, <1>6, SMT
THEOREM ResolveFromLocalInventory ==
  \A s \in Slots : Mode = "N" /\ AttemptDomain /\ Shape(Attempt(s)) /\ Resolve(s)
     => ResolveFacts(Attempt(s),Attempt(s)',Rows(SlotPeer(s)))
  BY ComputeResolve, SelectWrite, SMT DEF Resolve, SelectWriteObligation

LEMMA ComputeUse ==
  ASSUME NEW a, NEW s, Shape(a), Cut(a,a.localAtResolveRows)
  PROVE LET b == UsedAttempt(a,s)
        IN /\ Shape(b) /\ b.phase = "done" /\ b.localAtResolveRows = a.localAtResolveRows
           /\ Cut(b,a.localAtResolveRows) /\ Consumed(b)
<1> DEFINE b == UsedAttempt(a,s)
<1>1. Shape(b) /\ b.phase = "done" /\ b.localAtResolveRows = a.localAtResolveRows
  BY SMT DEF b, UsedAttempt, Shape, Keys
<1>2. Consumed(b) BY SMT DEF b, UsedAttempt, Consumed, Shape, Keys
<1>3. Cut(b,a.localAtResolveRows) BY SMTT(20) DEF b, UsedAttempt, Cut, Shape, Keys
<1>4. QED BY <1>1, <1>2, <1>3 DEF b
THEOREM UseFromFrozenCut ==
  \A s \in Slots :
    LET a == Attempt(s) b == Attempt(s)'
    IN AttemptDomain /\ Shape(a) /\ Cut(a,a.localAtResolveRows) /\ Use(s)
        => (b.phase = "done" /\ Cut(b,a.localAtResolveRows) /\ Consumed(b))
  BY ComputeUse, SelectWrite, SMT DEF Use, SelectWriteObligation

LEMMA UnusedGood == Good(UnusedAttempt)
<1>1. UnusedAttempt.phase = "unused" BY DEF UnusedAttempt
<1>2. Shape(UnusedAttempt) BY SMTT(12) DEF Shape, Keys, UnusedAttempt
<1>3. QED BY <1>1, <1>2, SMT DEF Good
LEMMA InitialGood ==
  Init => AllGood
  BY UnusedGood, SMT DEF Init, AllGood, Attempt
LEMMA OpenFields ==
  ASSUME NEW a, NEW r, NEW l, NEW ids, Shape(a)
  PROVE Good([a EXCEPT !.phase = "open", !.request = r, !.availabilityAtOpenRows = l, !.availabilityAtOpenIds = ids])
  BY SMT DEF Good, Shape, Keys
LEMMA ApplyFields ==
  ASSUME NEW a, NEW c, Shape(a)
  PROVE Good([a EXCEPT !.phase = "applied", !.appliedClaim = c])
  BY SMT DEF Good, Shape, Keys
LEMMA OpenApplyGood ==
  \A s \in Slots : AttemptDomain /\ Shape(Attempt(s)) /\ (Open(s) \/ Apply(s)) => Good(Attempt(s)')
  BY SelectWrite, OpenFields, ApplyFields, SMT DEF Open, Apply, SelectWriteObligation
LEMMA ResolveGood ==
  \A s \in Slots :
    NormalPremises /\ LocalInventory /\ AttemptDomain /\ Shape(Attempt(s)) /\ Resolve(s)
      => Good(Attempt(s)')
  BY InventoryIsNotSentinel, ResolveFromLocalInventory, SMT DEF ResolveFacts, Good, NormalPremises
LEMMA UseGood ==
  \A s \in Slots : AttemptDomain /\ Good(Attempt(s)) /\ Use(s) => Good(Attempt(s)')
  BY ComputeUse, SelectWrite, SMT DEF Good, Use, UseEnabled, SelectWriteObligation

\* Keep the hypotheses in the implication submitted to each leaf.  The
\* failed nested leaves in local-opaque-02 did not display the enclosing
\* action disjunction or induction hypotheses in their reported sequents.
ActiveAt(s) == Open(s) \/ Apply(s) \/ Resolve(s) \/ Use(s)
LEMMA SlotGoodAndShaped ==
  \A s \in Slots : AllGood => Good(Attempt(s)) /\ Shape(Attempt(s))
  BY SMT DEF AllGood, Good
LEMMA UpdatedSlotGood ==
  \A s \in Slots :
    NormalPremises /\ LocalInventory /\ AttemptDomain /\ AllGood /\ ActiveAt(s)
      => Good(Attempt(s)')
  BY SlotGoodAndShaped, OpenApplyGood, ResolveGood, UseGood, SMT DEF ActiveAt
LEMMA OtherSlotsFramed ==
  \A s,t \in Slots :
    AttemptDomain /\ ActiveAt(s) /\ s # t => UNCHANGED Attempt(t)
  BY Writes, OtherWrite, SMT DEF ActiveAt
LEMMA ReassembleAllGood ==
  \A s \in Slots :
    AllGood /\ Good(Attempt(s)') /\ (\A t \in Slots : s # t => UNCHANGED Attempt(t))
      => AllGood'
  BY SMT DEF AllGood
LEMMA GoodStep ==
  NormalPremises /\ LocalInventory /\ AttemptDomain /\ AllGood /\ [Next]_vars => AllGood'
<1>1. \A s \in Slots :
        NormalPremises /\ LocalInventory /\ AttemptDomain /\ AllGood /\ ActiveAt(s) => AllGood'
  BY UpdatedSlotGood, OtherSlotsFramed, ReassembleAllGood, SMT
<1>2. AllGood /\ UNCHANGED attempts => AllGood'
  BY SMT DEF AllGood, Attempt
<1>3. QED BY <1>1, <1>2, Passive, SMT DEF Next, ActiveAt, PassiveObligation
LEMMA Consequence ==
  AllGood => SuccessLocalCompleteness
  BY SMT DEF AllGood, Good, Cut, Consumed, SuccessLocalCompleteness, CompleteLocalConsumption
THEOREM LocalSuccessThroughout ==
  ASSUME NormalPremises
  PROVE Spec => [](SuccessLocalCompleteness /\ AllGood)
<1>1. Init => LocalInventory /\ AttemptDomain /\ AllGood
  BY InventoryInitial, AttemptInit, InitialGood
<1>2. LocalInventory /\ AttemptDomain /\ AllGood /\ [Next]_vars =>
      (LocalInventory /\ AttemptDomain /\ AllGood)'
  BY InventoryStep, AttemptStep, GoodStep, SMT
<1>3. QED BY <1>1, <1>2, Consequence, PTL DEF Spec
================================================================================
