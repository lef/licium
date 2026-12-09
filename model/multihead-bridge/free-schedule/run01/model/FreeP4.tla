------------------------------- MODULE FreeP4 --------------------------------
EXTENDS Connected

\* Fixed producer witness. Crucially, not Remote(p) from Connected: preparing
\* the request must not secretly populate the consumers' P4 inventories.
Feed == CASE stage=0 -> MH!New(PeerD,MH!Root(G))
          [] stage=1 -> MH!New(PeerE,MH!Root(R))
          [] stage=2 -> MH!New(PeerE,MH!Root(G))
          [] OTHER   -> MH!New(PeerD,MH!Root(R))
FreeNext == IF stage<4
            THEN /\ Feed /\ stage'=stage+1 /\ UNCHANGED vars
            ELSE /\ Next /\ UNCHANGED <<stage,mhvars>>
FreeSpec == Begin /\ [][FreeNext]_jointvars

\* Assertions, NOT guards on Open, Next, or reachability.
Wiring == IF stage<4 THEN Init
          ELSE /\ MH!SameCutAgreement
               /\ \A p \in Peers :
                    /\ Admitted(result[p])
                    /\ Both(p).rootIds = SuppliedRootIds
                    /\ Both(p).rootOrder = SuppliedRootOrder
               /\ \A s \in Slots :
                    IF Attempt(s).phase = "unused" THEN TRUE
                    ELSE /\ Attempt(s).request.rootIds = Both(SlotPeer(s)).rootIds
                         /\ Attempt(s).request.rootOrder = Both(SlotPeer(s)).rootOrder
=============================================================================
