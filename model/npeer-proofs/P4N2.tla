---------------------------- MODULE P4N2 ----------------------------
EXTENDS P4JudgeN

PeersN2 == {PeerD, PeerE}
SlotsN2 == {SlotD1, SlotD2, SlotE1, SlotE2}
StartsDN2 == {PeerD}
DeliveryN2 == [p \in PeersN2 |-> IF p = PeerD THEN PeerE ELSE PeerD]
OwnerN2 == [s \in SlotsN2 |-> IF s \in {SlotD1,SlotD2} THEN PeerD ELSE PeerE]
IndexN2 == [s \in SlotsN2 |-> IF s \in {SlotD1,SlotE1} THEN 1 ELSE 2]

=============================================================================
