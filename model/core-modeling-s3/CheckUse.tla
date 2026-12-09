----------------------------- MODULE CheckUse -----------------------------
EXTENDS Naturals, FiniteSets

\* S2 T1/T4 projection. Tuple syntax below represents mathematical pairs,
\* not a Licium List proposal. Definition/validator correctness is assumed.
CONSTANT Bug
ASSUME Bug \in {"none", "latest", "checked-boolean"}

Peers == {"A", "B"}
Roots == {"R0", "R1"}
Alice == <<"subject-x", "Alice">>
Alicia == <<"subject-x", "Alicia">>
Secret == <<"subject-y", "SECRET-S3">>
Producer(e) == IF e = "e1" THEN "producer-1" ELSE "producer-2"
Evidence(e) == {<<e, "occurrence">>, <<e, Producer(e)>>, <<e, "subject-x">>}
Member(r) == IF r = "R0" THEN {Alice, Secret} \cup Evidence("e1")
             ELSE {Alicia, Secret} \cup Evidence("e1") \cup Evidence("e2")
Common == {<<"D0", "definition-bytes">>, <<"c0", "receipt-for-d0-s0-v0-sh0">>,
           <<"S0", "family/exact-version/object">>, <<"v0", "validator">>,
           <<"shape", "sh0">>, <<"profile", "P0">>,
           <<"context", "C0">>, <<"binding", "B0">>}
Structure(r) == IF r = "R0" THEN {<<"R0", "root-record">>}
                ELSE {<<"R0", "root-record">>, <<"R1", "root-record">>,
                      <<"R1-parent", "R0">>}
Need(r) == Common \cup Structure(r) \cup Member(r)
Pub0 == <<"publication-0", "R0">>
Pub1 == <<"publication-1", "R1">>
Universe == Need("R0") \cup Need("R1") \cup {Pub0, Pub1}
Pins(r) == [root |-> r, definition |-> "D0", receipt |-> "c0",
            semantics |-> <<"family", "exact-version", "S0">>,
            validator |-> "v0", shape |-> "sh0", profile |-> "P0",
            context |-> "C0", binding |-> "B0", required |-> {"select"}]

\* Executor expressions read actual resolved facts, not the expected table.
ViewOf(input) == {p \in input : p[1] = "subject-x"}
ProvenanceOf(input) == UNION {
    IF Evidence(e) \subseteq input
    THEN {<<p[1], p[2], e, Producer(e)>> : p \in ViewOf(input)} ELSE {}
    : e \in {"e1", "e2"}}
\* Independent finite expectations. These do not prove the full algebra.
ExpectedView(r) == IF r = "R0" THEN {<<"subject-x", "Alice">>}
                   ELSE {<<"subject-x", "Alicia">>}
ExpectedProvenance(r) ==
    IF r = "R0" THEN {<<"subject-x", "Alice", "e1", "producer-1">>}
    ELSE {<<"subject-x", "Alicia", "e1", "producer-1">>,
          <<"subject-x", "Alicia", "e2", "producer-2">>}

VARIABLES inventory, caps, phase, executor, reqRoot,
          checkedRoot, checkedInput, checkHead, checkPassed,
          usedRoot, usedInput, useCap, useHead, view, provenance, resultPins, reason
vars == <<inventory, caps, phase, executor, reqRoot,
          checkedRoot, checkedInput, checkHead, checkPassed,
          usedRoot, usedInput, useCap, useHead, view, provenance, resultPins, reason>>

Head(p) == IF Pub1 \in inventory[p] /\ Need("R1") \subseteq inventory[p]
           THEN "R1" ELSE "R0"
Init ==
    /\ inventory = [p \in Peers |-> IF p = "A" THEN Universe \ {Pub1}
                                   ELSE Universe \ {Pub1, Alicia}]
    /\ caps = [p \in Peers |-> TRUE]
    /\ phase = "idle" /\ executor = "A" /\ reqRoot = "none"
    /\ checkedRoot = "none" /\ checkedInput = {} /\ checkHead = "none"
    /\ checkPassed = FALSE /\ usedRoot = "none" /\ usedInput = {}
    /\ useCap = FALSE /\ useHead = "none" /\ view = {} /\ provenance = {}
    /\ resultPins = Pins("none") /\ reason = "none"

Receive(p, f) ==
    /\ f \in Universe \ inventory[p]
    /\ (f = Pub1 \/ \E sender \in Peers : f \in inventory[sender])
    /\ inventory' = [inventory EXCEPT ![p] = @ \cup {f}]
    /\ UNCHANGED <<caps, phase, executor, reqRoot, checkedRoot, checkedInput,
                   checkHead, checkPassed, usedRoot, usedInput, useCap, useHead,
                   view, provenance, resultPins, reason>>
Configure(p) ==
    /\ caps' = [caps EXCEPT ![p] = ~@]
    /\ UNCHANGED <<inventory, phase, executor, reqRoot, checkedRoot, checkedInput,
                   checkHead, checkPassed, usedRoot, usedInput, useCap, useHead,
                   view, provenance, resultPins, reason>>
Open(p, r) ==
    /\ phase = "idle"
    /\ phase' = "requested" /\ executor' = p /\ reqRoot' = r
    /\ UNCHANGED <<inventory, caps, checkedRoot, checkedInput, checkHead,
                   checkPassed, usedRoot, usedInput, useCap, useHead,
                   view, provenance, resultPins, reason>>
Check ==
    /\ phase = "requested"
    /\ IF Need(reqRoot) \subseteq inventory[executor] /\ caps[executor]
       THEN /\ phase' = "checked" /\ checkedRoot' = reqRoot
            /\ checkedInput' = inventory[executor] \cap Need(reqRoot)
            /\ checkHead' = Head(executor) /\ checkPassed' = TRUE
            /\ reason' = "none"
       ELSE /\ phase' = "failed"
            /\ reason' = IF ~(Need(reqRoot) \subseteq inventory[executor])
                          THEN "INPUT_MISSING" ELSE "CAPABILITY_MISSING"
            /\ UNCHANGED <<checkedRoot, checkedInput, checkHead, checkPassed>>
    /\ UNCHANGED <<inventory, caps, executor, reqRoot, usedRoot, usedInput,
                   useCap, useHead, view, provenance, resultPins>>
Use ==
    LET r == IF Bug = "latest" /\ checkedRoot = "R0"
             THEN Head(executor) ELSE checkedRoot
        actual == inventory[executor] \cap Need(r)
        complete == Need(r) \subseteq inventory[executor]
        usable == IF Bug = "checked-boolean" THEN checkPassed ELSE caps[executor]
    IN /\ phase = "checked"
       /\ usedRoot' = r /\ usedInput' = actual
       /\ useCap' = caps[executor] /\ useHead' = Head(executor)
       /\ IF complete /\ usable
          THEN /\ phase' = "done" /\ view' = ViewOf(actual)
               /\ provenance' = ProvenanceOf(actual)
               /\ resultPins' = Pins(r) /\ reason' = "none"
          ELSE /\ phase' = "failed" /\ view' = {} /\ provenance' = {}
               /\ resultPins' = Pins("none")
               /\ reason' = IF ~complete THEN "INPUT_MISSING" ELSE "CAPABILITY_MISSING"
       /\ UNCHANGED <<inventory, caps, executor, reqRoot, checkedRoot,
                      checkedInput, checkHead, checkPassed>>

Next == (\E p \in Peers, f \in Universe : Receive(p, f))
        \/ (\E p \in Peers : Configure(p))
        \/ (\E p \in Peers, r \in Roots : Open(p, r)) \/ Check \/ Use

TypeOK ==
    /\ inventory \in [Peers -> SUBSET Universe] /\ caps \in [Peers -> BOOLEAN]
    /\ phase \in {"idle", "requested", "checked", "done", "failed"}
    /\ executor \in Peers /\ reqRoot \in Roots \cup {"none"}
    /\ checkedRoot \in Roots \cup {"none"} /\ usedRoot \in Roots \cup {"none"}
    /\ checkHead \in Roots \cup {"none"} /\ useHead \in Roots \cup {"none"}
    /\ checkedInput \subseteq Universe /\ usedInput \subseteq Universe
    /\ checkPassed \in BOOLEAN /\ useCap \in BOOLEAN /\ view \subseteq Universe
    /\ provenance \subseteq (ExpectedProvenance("R0") \cup ExpectedProvenance("R1"))
    /\ resultPins \in {Pins(r) : r \in Roots \cup {"none"}}
    /\ reason \in {"none", "INPUT_MISSING", "CAPABILITY_MISSING"}
PinnedInput == phase = "done" =>
    /\ checkedRoot = reqRoot /\ usedRoot = reqRoot /\ usedInput = checkedInput
    /\ resultPins = Pins(reqRoot)
UseCondition == phase = "done" => checkPassed /\ useCap
CompleteResult == phase = "done" =>
    /\ Need(reqRoot) \subseteq usedInput
    /\ view = ExpectedView(reqRoot) /\ provenance = ExpectedProvenance(reqRoot)
    /\ Secret \notin view /\ reason = "none"
NoPartialResult == phase # "done" =>
    view = {} /\ provenance = {} /\ resultPins = Pins("none")

\* Probe invariants are intentionally false when a required healthy path exists.
NoOldHeadSuccess == ~(
    phase = "done" /\ reqRoot = "R0" /\ usedRoot = "R0"
    /\ checkHead = "R0" /\ useHead = "R1" /\ view = ExpectedView("R0"))
NoCapabilityFailure == ~(
    phase = "failed" /\ checkPassed /\ ~useCap /\ reason = "CAPABILITY_MISSING")
=============================================================================
