------------------------------- MODULE P4N3 -------------------------------
EXTENDS P4JudgeN

\* Proposed N fixture only. The inherited Spec, Next, and judge are unchanged.
\* DeliveryN3 maps the receiver to the source; the two fixed initial row sets
\* alternate along each edge. The third peer is not a third Root writer.
PeersN3 == {"A", "B", "C"}
SlotsN3 == {"A1", "B1", "C1"}
StartsDN3 == {"A", "C"}
DeliveryN3 == [p \in PeersN3 |-> IF p = "B" THEN "A" ELSE "B"]
OwnerN3 == [s \in SlotsN3 |-> CASE s = "A1" -> "A" [] s = "B1" -> "B" [] OTHER -> "C"]
IndexN3 == [s \in SlotsN3 |-> 1]

=============================================================================
