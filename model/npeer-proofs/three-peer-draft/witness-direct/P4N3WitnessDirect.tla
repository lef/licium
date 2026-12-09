------------------------ MODULE P4N3WitnessDirect --------------------------
EXTENDS P4N3Witness

VARIABLE scheduleStep

DirectInit == Init /\ scheduleStep = 0

\* Each branch invokes one original Next disjunct. No action body or
\* candidate variable is assigned here. Removing scheduleStep from a
\* DirectSpec behavior gives a Spec behavior; not the converse.
ReceiveAndComplete(p, s, n) ==
  CASE n = 0 -> ReceiveNew(p, RemoteRootRow(p))
    [] n = 1 -> ReceiveNew(p, RemoteFactRow(p))
    [] n = 2 -> DuplicateRoot(p)
    [] n = 3 -> Open(s)
    [] n = 4 -> Apply(s)
    [] n = 5 -> Resolve(s)
    [] n = 6 -> Use(s)

\* Receiver C is first, B second, A third. The original delivery topology
\* makes each newly requested row available at the designated source.
DirectNext ==
  CASE scheduleStep = 0 -> Issue /\ scheduleStep' = 1
    [] scheduleStep \in 1..7 ->
       ReceiveAndComplete("C", "C1", scheduleStep - 1)
       /\ scheduleStep' = scheduleStep + 1
    [] scheduleStep \in 8..14 ->
       ReceiveAndComplete("B", "B1", scheduleStep - 8)
       /\ scheduleStep' = scheduleStep + 1
    [] scheduleStep \in 15..21 ->
       ReceiveAndComplete("A", "A1", scheduleStep - 15)
       /\ scheduleStep' = scheduleStep + 1
    [] scheduleStep = 22 -> Quiesce /\ UNCHANGED scheduleStep

directVars == <<inventory, claim, validationTrace, attempts, seals, seen,
                arrivalWindowSeen, scheduleStep>>
DirectSpec == DirectInit /\ [][DirectNext]_directVars

=============================================================================
