---- MODULE Connected ----
EXTENDS P4Judge, AgreementInterface
VARIABLES inbox, firstBranch, result, replay, stage
G == "r-d"
R == "r-e"
MH == INSTANCE Versions WITH Branches <- {G,R}, Peers <- Peers, Grant <- G, Retract <- R,
    Base <- "r0", Merge <- "merge", Foreign <- "foreign", Ghost <- "ghost", SplitEvidence <- FALSE
\* Partial encoding of ROOT NAMES ONLY. Reject unsupported Head rather than
\* silently dropping it. Order is an EXTERNAL fixed P4 rendering convention.
Supported(v) == v.heads \subseteq {G,R}
Names(v) == IF G \in v.heads THEN IF R \in v.heads THEN {"r-d","r-e"} ELSE {"r-d"}
            ELSE IF R \in v.heads THEN {"r-e"} ELSE {}
OrderOf(v) == IF G \in v.heads THEN IF R \in v.heads THEN <<"r-d","r-e">> ELSE <<"r-d">>
              ELSE IF R \in v.heads THEN <<"r-e">> ELSE <<>>
Encoded(v) == IF ~Supported(v) THEN [kind |-> "unmapped", heads |-> v.heads]
              ELSE [kind |-> "roots", rootIds |-> Names(v), rootOrder |-> OrderOf(v)]
Admitted(v) == v.heads = {G,R}

mhvars == <<inbox,firstBranch,result,replay>>
jointvars == <<vars, mhvars, stage>>
Begin == Init /\ MH!Params /\ MH!Init /\ stage=0
Own(p) == IF p=PeerD THEN G ELSE R
Both(p) == Encoded(result[p])
Local(p) == MH!New(p,MH!Root(Own(p))) /\ UNCHANGED vars
Remote(p) == MH!New(p,MH!Root(Own(OtherPeer(p))))
            /\ ReceiveNew(p,RemoteRootRow(p))
            /\ (Both(p)').kind = "roots"
            /\ RemoteRootId(p) \in (Both(p)').rootIds
Userows(p) == ReceiveNew(p,RemoteFactRow(p)) /\ UNCHANGED mhvars
RepeatBoth(p) == MH!Repeat(p,MH!Root(Own(OtherPeer(p)))) /\ DuplicateRoot(p)
\* Foreign, Base-only and Merge results cannot be requests to fixed P4 N.
OpenVia(v,s) == IF ~Admitted(v) THEN FALSE
                ELSE /\ Open(s)
                     /\ (Attempt(s)').request.rootIds = Encoded(v).rootIds
                     /\ (Attempt(s)').request.rootOrder = Encoded(v).rootOrder
SlotSeq == <<SlotD1,SlotE1,SlotD2,SlotE2>>
Work(i) == LET j == i-9
               s == SlotSeq[(j \div 4)+1]
           IN /\ CASE j % 4 = 0 -> OpenVia(result[SlotPeer(s)],s)
                  [] j % 4 = 1 -> Apply(s)
                  [] j % 4 = 2 -> Resolve(s)
                  [] OTHER -> Use(s)
              /\ UNCHANGED mhvars
Do(i) == CASE i=0 -> Local(PeerD) [] i=1 -> Local(PeerE)
           [] i=2 -> Remote(PeerE) [] i=3 -> Remote(PeerD)
           [] i=4 -> Userows(PeerD) [] i=5 -> Userows(PeerE)
           [] i=6 -> RepeatBoth(PeerD) [] i=7 -> RepeatBoth(PeerE)
           [] i=8 -> Issue /\ UNCHANGED mhvars
           [] OTHER -> Work(i)
Step == IF stage=25 THEN Quiesce /\ UNCHANGED <<stage,mhvars>>
        ELSE stage'=stage+1 /\ Do(stage)
ConnectedSpec == Begin /\ [][Step]_jointvars
InputReadback ==
  /\ MH!SameCutAgreement /\ MH!NoPhantom /\ MH!ExactFrontier
  /\ (\A p \in Peers : stage>=2 =>
     /\ Both(p).kind = "roots"
     /\ Both(p).rootIds = (RowIds(Rows(p)) \cap SuppliedRootIds))
  /\ (\A s \in Slots : Attempt(s).phase # "unused" =>
     /\ Attempt(s).request.rootIds = Both(SlotPeer(s)).rootIds
     /\ Attempt(s).request.rootOrder = Both(SlotPeer(s)).rootOrder)
  /\ (stage=25 => /\ QuiesceEnabled /\ (\A s \in Slots : Attempt(s).phase = "done")
                  /\ EqualInputs(dFirstAttempt,eFirstAttempt)
                  /\ ~EqualInputs(dFirstAttempt,[eFirstAttempt EXCEPT !.request.pinText = "other"])
                  /\ ~EqualInputs(dFirstAttempt,[eFirstAttempt EXCEPT !.request.rootOrder = <<R,G>>])
                  /\ ~EqualInputs(dFirstAttempt,[eFirstAttempt EXCEPT !.localAtResolveRows = @ \ {RowR0}]))
NoEarly == ~(stage=2 /\ Both(PeerD).rootIds={G} /\ Both(PeerE).rootIds={R})
NoDone == ~(stage=25 /\ AllSlotsTerminal /\ Both(PeerD).rootIds=SuppliedRootIds)
NoDifferentInventory == ~(stage=4 /\ inbox[PeerD]=inbox[PeerE] /\ result[PeerD]=result[PeerE]
                                  /\ availableRowsD # availableRowsE)
====
