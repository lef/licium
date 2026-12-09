------------------------------- MODULE Delivery -------------------------------
EXTENDS MultiHead
CONSTANTS Workload, BlockLast
ASSUME /\ Workload \in {"all", "fork"}
       /\ BlockLast \in BOOLEAN
\* A finite fixed set already sent to every peer, not an implemented send/ack channel.
Sent == IF Workload = "all" THEN Events ELSE
        IF Mode = "versions" THEN {Root(r):r \in Branches} \cup {Fact(1),Fact(2)}
                             ELSE {Bundle(r):r \in Branches}
Deliver(p,e) == /\ ~BlockLast \/ p # PeerCount
                /\ New(p,e)
DeliveryNext == \E p \in Peers,e \in Sent : Deliver(p,e) \/ Repeat(p,e)
UnfairSpec == Init /\ [][DeliveryNext]_vars
FairSpec == UnfairSpec /\ \A p \in Peers,e \in Sent : WF_vars(Deliver(p,e))
AllReceived == \A p \in Peers : inbox[p] = Sent
SameResult == \A p,q \in Peers : result[p] = result[q]
Stable == <>[](AllReceived /\ SameResult)
NoPluralFinish == ~(AllReceived /\ SameResult /\ \A p \in Peers : result[p].heads = Branches)
=============================================================================
