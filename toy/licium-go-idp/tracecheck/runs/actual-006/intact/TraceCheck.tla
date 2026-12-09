------------------------------ MODULE TraceCheck ------------------------------
EXTENDS TraceData, Sequences

VARIABLE cursor
traceVars == <<inbox, firstBranch, result, replay, cursor>>

TraceInit == /\ Init
             /\ cursor = 1

TraceComplete == cursor = Len(Trace) + 1

PeerFor(s) == IF s = "D" THEN 1 ELSE 2

TraceNext ==
  /\ cursor <= Len(Trace)
  /\ LET row == Trace[cursor]
         p == PeerFor(row.store)
     IN
       /\ row.store \in {"D", "E"}
       /\ IF row.op = "receive"
          THEN
            /\ row.event \in Events
            /\ (IF row.event \in inbox[p]
                  THEN Repeat(p, row.event)
                  ELSE New(p, row.event))
            /\ result'[p] = row.result
          ELSE
            /\ row.op = "evaluate"
            /\ row.result = Observe(inbox[p], firstBranch[p], FALSE)
            /\ UNCHANGED <<inbox, firstBranch, result, replay>>
       /\ cursor' = cursor + 1

TraceQuiesce == /\ TraceComplete
                /\ UNCHANGED traceVars

TraceSpec == TraceInit /\ [][TraceNext \/ TraceQuiesce]_traceVars
             /\ WF_traceVars(TraceNext)
TraceCursorRange == cursor \in 1..(Len(Trace) + 1)
TraceCompletes == <>TraceComplete

=============================================================================
