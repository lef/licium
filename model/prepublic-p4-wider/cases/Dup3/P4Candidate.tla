--------------------------- MODULE P4Candidate ---------------------------
EXTENDS P4Inputs

\* Source-only finite candidate. P4Judge/P4Expected are not dependencies.
\* The accepted interface has fifteen variables and four serial-per-peer slots.
CONSTANTS Case, Mode, FaultPeer, TargetSlot, DuplicatePeer, NoRecord

VARIABLES availableRowsD, availableRowsE, claim, validationTrace,
          dFirstAttempt, dSecondAttempt, eFirstAttempt, eSecondAttempt,
          dFirstSeal, dSecondSeal, eFirstSeal, eSecondSeal,
          duplicateCountD, duplicateRootSeenE, arrivalWindowSeen

AttemptVars == <<dFirstAttempt, dSecondAttempt, eFirstAttempt, eSecondAttempt,
                dFirstSeal, dSecondSeal, eFirstSeal, eSecondSeal>>
vars == <<availableRowsD, availableRowsE, claim, validationTrace,
          dFirstAttempt, dSecondAttempt, eFirstAttempt, eSecondAttempt,
          dFirstSeal, dSecondSeal, eFirstSeal, eSecondSeal,
          duplicateCountD, duplicateRootSeenE, arrivalWindowSeen>>

UnusedAttempt ==
  [phase |-> "unused", reason |-> NoRecord,
   request |-> NoRecord, availabilityAtOpenRows |-> NoRecord,
   availabilityAtOpenIds |-> NoRecord, appliedClaim |-> NoRecord,
   localAtResolveRows |-> NoRecord, localAtResolveIds |-> NoRecord,
   checkedRootOrder |-> NoRecord, checkedRootRows |-> NoRecord,
   checkedRootMembers |-> NoRecord, missingRoot |-> NoRecord,
   resolvedRootRows |-> NoRecord, resolvedMembers |-> NoRecord,
   resolvedMemberIds |-> NoRecord,
   localHeldMemberRows |-> NoRecord, localHeldMemberIds |-> NoRecord,
   localMissingMembers |-> NoRecord,
   heldMemberRows |-> NoRecord, heldMemberIds |-> NoRecord,
   remoteAtResolveRows |-> NoRecord, remoteAtResolveIds |-> NoRecord,
   borrowedRows |-> NoRecord, borrowedIds |-> NoRecord,
   consumedRootRows |-> NoRecord, consumedMemberRows |-> NoRecord,
   consumedMemberIds |-> NoRecord, resultPresent |-> FALSE,
   resultInput |-> NoRecord, resultRelation |-> NoRecord,
   stdout |-> NoRecord, stderr |-> NoRecord, status |-> NoRecord,
   receiptBeforeUse |-> NoRecord]

Rows(p) == IF p = PeerD THEN availableRowsD ELSE availableRowsE
Attempt(s) ==
  CASE s = SlotD1 -> dFirstAttempt
    [] s = SlotD2 -> dSecondAttempt
    [] s = SlotE1 -> eFirstAttempt
    [] OTHER -> eSecondAttempt
Seal(s) ==
  CASE s = SlotD1 -> dFirstSeal
    [] s = SlotD2 -> dSecondSeal
    [] s = SlotE1 -> eFirstSeal
    [] OTHER -> eSecondSeal
DuplicateLimitD == 3
duplicateRootSeenD == duplicateCountD > 0
DuplicateSeen(p) == IF p = PeerD THEN duplicateCountD = DuplicateLimitD ELSE duplicateRootSeenE
Terminal(a) == a.phase \in {"failed", "done"}
SecondSlot(s) == s \in {SlotD2, SlotE2}
FirstSlot(p) == IF p = PeerD THEN SlotD1 ELSE SlotE1
ArrivalCase == Case = "M-partial-arrival-before-Use"

Init ==
  /\ availableRowsD = InitialRowsD
  /\ availableRowsE = InitialRowsE
  /\ claim = NoRecord
  /\ validationTrace = <<>>
  /\ dFirstAttempt = UnusedAttempt
  /\ dSecondAttempt = UnusedAttempt
  /\ eFirstAttempt = UnusedAttempt
  /\ eSecondAttempt = UnusedAttempt
  /\ dFirstSeal = NoRecord
  /\ dSecondSeal = NoRecord
  /\ eFirstSeal = NoRecord
  /\ eSecondSeal = NoRecord
  /\ duplicateCountD = 0
  /\ duplicateRootSeenE = FALSE
  /\ arrivalWindowSeen = IF ArrivalCase THEN FALSE ELSE NoRecord

\* This lookup has no global fixture fallback. Only callers' local row sets
\* provide Root payloads to ScanLocal and ParseMembers.
LocalRow(rows, id) ==
  IF id \in RowIds(rows) THEN CHOOSE row \in rows : row[1] = id
  ELSE NoRecord
CheckedRoot(rows, id) ==
  LET row == LocalRow(rows, id)
  IN IF row = NoRecord THEN NoRecord
     ELSE IF row[2] = "root" THEN row ELSE NoRecord
ScanLocal(rows, order) ==
  LET rd == CheckedRoot(rows, order[1])
      re == IF rd = NoRecord THEN NoRecord ELSE CheckedRoot(rows, order[2])
      md == IF rd = NoRecord THEN NoRecord ELSE ParseMembers(rd)
      me == IF re = NoRecord THEN NoRecord ELSE ParseMembers(re)
      absentRoot == IF rd = NoRecord THEN order[1]
                    ELSE IF re = NoRecord THEN order[2] ELSE NoRecord
  IN [rootOrder |-> IF rd = NoRecord THEN <<>>
                   ELSE IF re = NoRecord THEN <<order[1]>> ELSE order,
      rootRows |-> [rootD |-> rd, rootE |-> re],
      rootMembers |-> [rootD |-> md, rootE |-> me],
      missingRoot |-> absentRoot,
      resolvedRootRows |-> IF absentRoot = NoRecord THEN {rd, re} ELSE NoRecord,
      resolvedMembers |-> IF absentRoot = NoRecord
                          THEN [rootD |-> md, rootE |-> me] ELSE NoRecord,
      memberIds |-> IF absentRoot = NoRecord THEN md \cup me ELSE NoRecord]

Applicable(c, req) ==
  /\ c.id = req.claimId
  /\ c.command = req.command
  /\ c.semanticProfile = req.semanticProfile
  /\ c.checkedDefinitionRows = req.checkedDefinitionRows
  /\ c.implementationSourcePins = req.implementationSourcePins
  /\ c.checkerAssumption = req.checkerAssumption

IssueEnabled == claim = NoRecord
OpenEnabled(s) ==
  /\ Attempt(s).phase = "unused"
  /\ Seal(s) = NoRecord
  /\ IF SecondSlot(s) THEN Terminal(Attempt(FirstSlot(SlotPeer(s))))
                           /\ Seal(FirstSlot(SlotPeer(s))) # NoRecord
     ELSE TRUE
ApplyEnabled(s) ==
  IF Attempt(s).phase # "open" THEN FALSE
  ELSE IF claim = NoRecord THEN FALSE
  ELSE Seal(s) = NoRecord /\ Applicable(claim, Attempt(s).request)
ResolveEnabled(s) == Attempt(s).phase = "applied" /\ Seal(s) = NoRecord
UseEnabled(s) ==
  IF Attempt(s).phase # "ready" THEN FALSE
  ELSE IF claim = NoRecord THEN FALSE
  ELSE /\ Seal(s) = NoRecord
       /\ Applicable(claim, Attempt(s).request)
       /\ Attempt(s).appliedClaim = claim
\* No second completeness, local-membership or receipt-window Use guard.
ReceiveEnabled(p, row) ==
  /\ row \in ReceiveRows(p)
  /\ row[1] \notin RowIds(Rows(p))
  /\ row \in Rows(OtherPeer(p))
DuplicateEnabled(p) ==
  /\ ~DuplicateSeen(p)
  /\ RemoteRootRow(p) \in Rows(p)
  /\ RemoteRootRow(p) \in Rows(OtherPeer(p))
  /\ IF p = DuplicatePeer /\ Case = "H-duplicate-partial"
     THEN Rows(p) = InitialRows(p) \cup {RemoteRootRow(p)}
     ELSE IF p = DuplicatePeer /\ Case = "H-duplicate-complete"
          THEN Rows(p) = UniverseRows ELSE TRUE

\* Existing seals and the other three named slots are never rewritten.
PutAttempt(s, next) ==
  LET nextSeal == IF Seal(s) = NoRecord /\ Terminal(next) THEN next ELSE Seal(s)
  IN CASE s = SlotD1 ->
       /\ dFirstAttempt' = next /\ dFirstSeal' = nextSeal
       /\ UNCHANGED <<dSecondAttempt, eFirstAttempt, eSecondAttempt,
                       dSecondSeal, eFirstSeal, eSecondSeal>>
     [] s = SlotD2 ->
       /\ dSecondAttempt' = next /\ dSecondSeal' = nextSeal
       /\ UNCHANGED <<dFirstAttempt, eFirstAttempt, eSecondAttempt,
                       dFirstSeal, eFirstSeal, eSecondSeal>>
     [] s = SlotE1 ->
       /\ eFirstAttempt' = next /\ eFirstSeal' = nextSeal
       /\ UNCHANGED <<dFirstAttempt, dSecondAttempt, eSecondAttempt,
                       dFirstSeal, dSecondSeal, eSecondSeal>>
     [] OTHER ->
       /\ eSecondAttempt' = next /\ eSecondSeal' = nextSeal
       /\ UNCHANGED <<dFirstAttempt, dSecondAttempt, eFirstAttempt,
                       dFirstSeal, dSecondSeal, eFirstSeal>>

Issue ==
  /\ IssueEnabled
  /\ claim' = ClaimBody
  /\ validationTrace' = <<ValidationEvent>>
  /\ UNCHANGED <<availableRowsD, availableRowsE, AttemptVars,
                  duplicateCountD, duplicateRootSeenE, arrivalWindowSeen>>
Open(s) ==
  IF ~OpenEnabled(s) THEN FALSE
  ELSE /\ PutAttempt(s,
             [Attempt(s) EXCEPT !.phase = "open", !.request = RequestBody(s),
               !.availabilityAtOpenRows = Rows(SlotPeer(s)),
               !.availabilityAtOpenIds = RowIds(Rows(SlotPeer(s)))])
       /\ UNCHANGED <<availableRowsD, availableRowsE, claim, validationTrace,
                       duplicateCountD, duplicateRootSeenE, arrivalWindowSeen>>
Apply(s) ==
  IF ~ApplyEnabled(s) THEN FALSE
  ELSE /\ PutAttempt(s, [Attempt(s) EXCEPT !.phase = "applied",
                                          !.appliedClaim = claim])
       /\ UNCHANGED <<availableRowsD, availableRowsE, claim, validationTrace,
                       duplicateCountD, duplicateRootSeenE, arrivalWindowSeen>>

ResolvedAttempt(a, p, localRows, remoteRows) ==
  LET scan == ScanLocal(localRows, a.request.rootOrder)
      captured == [a EXCEPT
        !.localAtResolveRows = localRows, !.localAtResolveIds = RowIds(localRows),
        !.checkedRootOrder = scan.rootOrder, !.checkedRootRows = scan.rootRows,
        !.checkedRootMembers = scan.rootMembers, !.missingRoot = scan.missingRoot,
        !.resolvedRootRows = scan.resolvedRootRows,
        !.resolvedMembers = scan.resolvedMembers,
        !.resolvedMemberIds = scan.memberIds]
  IN IF scan.missingRoot # NoRecord
     THEN [captured EXCEPT !.phase = "failed", !.reason = "missing-root",
             !.status = 2, !.stdout = "",
             !.stderr = "E76_INCOMPLETE_ROOT: " \o scan.missingRoot \o "\n"]
     ELSE LET localHeld == RowsForIds(localRows, scan.memberIds)
              missing == scan.memberIds \ RowIds(localRows)
              faultHere == p = FaultPeer /\ missing = {RemoteFactId(p)}
              borrow == Mode = "M-global" /\ faultHere
                        /\ RemoteFactRow(p) \in remoteRows
              partial == Mode = "M-partial" /\ faultHere
              borrowed == IF borrow THEN RowsForIds(remoteRows, missing) ELSE {}
              held == localHeld \cup borrowed
              ready == missing = {} \/ borrow \/ partial
              cut == [captured EXCEPT
                !.localHeldMemberRows = localHeld,
                !.localHeldMemberIds = RowIds(localHeld),
                !.localMissingMembers = missing,
                !.heldMemberRows = held, !.heldMemberIds = RowIds(held),
                !.remoteAtResolveRows = IF borrow THEN remoteRows ELSE NoRecord,
                !.remoteAtResolveIds = IF borrow THEN RowIds(remoteRows) ELSE NoRecord,
                !.borrowedRows = IF borrow THEN borrowed ELSE NoRecord,
                !.borrowedIds = IF borrow THEN RowIds(borrowed) ELSE NoRecord]
          IN IF ready THEN [cut EXCEPT !.phase = "ready"]
             ELSE [cut EXCEPT !.phase = "failed", !.reason = "missing-member",
               !.status = 2, !.stdout = "",
               !.stderr = "E76_INCOMPLETE_ROOT: "
                          \o (CHOOSE id \in missing : TRUE) \o "\n"]
Resolve(s) ==
  IF ~ResolveEnabled(s) THEN FALSE
  ELSE /\ PutAttempt(s, ResolvedAttempt(Attempt(s), SlotPeer(s),
                                        Rows(SlotPeer(s)), Rows(OtherPeer(SlotPeer(s)))))
       /\ UNCHANGED <<availableRowsD, availableRowsE, claim, validationTrace,
                       duplicateCountD, duplicateRootSeenE, arrivalWindowSeen>>

ResultInputBody(a) ==
  [request |-> a.request, appliedClaim |-> a.appliedClaim,
   localAtResolveRows |-> a.localAtResolveRows,
   localAtResolveIds |-> a.localAtResolveIds,
   resolvedRootRows |-> a.resolvedRootRows, resolvedMembers |-> a.resolvedMembers,
   resolvedMemberIds |-> a.resolvedMemberIds,
   localHeldMemberRows |-> a.localHeldMemberRows,
   localHeldMemberIds |-> a.localHeldMemberIds,
   localMissingMembers |-> a.localMissingMembers,
   heldMemberRows |-> a.heldMemberRows, heldMemberIds |-> a.heldMemberIds,
   borrowedRows |-> a.borrowedRows, borrowedIds |-> a.borrowedIds,
   consumedRootRows |-> a.consumedRootRows,
   consumedMemberRows |-> a.consumedMemberRows,
   consumedMemberIds |-> a.consumedMemberIds]
UsedAttempt(a, s) ==
  LET result == ProjectConflictRows(a.heldMemberRows)
      used == [a EXCEPT !.phase = "done",
        !.consumedRootRows = a.resolvedRootRows,
        !.consumedMemberRows = a.heldMemberRows,
        !.consumedMemberIds = a.heldMemberIds,
        !.resultPresent = TRUE, !.resultRelation = result,
        !.status = 0, !.stdout = SerializeConflictRows(result), !.stderr = "",
        !.receiptBeforeUse = IF ArrivalCase /\ s = TargetSlot
                             THEN arrivalWindowSeen ELSE NoRecord]
  IN [used EXCEPT !.resultInput = ResultInputBody(used)]
Use(s) ==
  IF ~UseEnabled(s) THEN FALSE
  ELSE /\ PutAttempt(s, UsedAttempt(Attempt(s), s))
       /\ UNCHANGED <<availableRowsD, availableRowsE, claim, validationTrace,
                       duplicateCountD, duplicateRootSeenE, arrivalWindowSeen>>

ArrivalWindowOpen ==
  IF ~ArrivalCase THEN FALSE
  ELSE IF dFirstAttempt.phase # "ready" THEN FALSE
  ELSE /\ dFirstAttempt.localAtResolveRows = InitialRowsD \cup {RowRE}
       /\ dFirstAttempt.localMissingMembers = {"u-e"}
       /\ dFirstAttempt.heldMemberRows = dFirstAttempt.localHeldMemberRows
       /\ "u-e" \notin RowIds(availableRowsD)
ReceiveNew(p, row) ==
  IF ~ReceiveEnabled(p, row) THEN FALSE
  ELSE /\ IF p = PeerD
          THEN /\ availableRowsD' = availableRowsD \cup {row}
               /\ UNCHANGED availableRowsE
          ELSE /\ availableRowsE' = availableRowsE \cup {row}
               /\ UNCHANGED availableRowsD
       /\ arrivalWindowSeen' =
            IF p = PeerD /\ row = RowUE /\ ArrivalWindowOpen
            THEN TRUE ELSE arrivalWindowSeen
       /\ UNCHANGED <<claim, validationTrace, AttemptVars,
                       duplicateCountD, duplicateRootSeenE>>
DuplicateRoot(p) ==
  IF ~DuplicateEnabled(p) THEN FALSE
  ELSE /\ IF p = PeerD
          THEN /\ duplicateCountD' = duplicateCountD + 1 /\ UNCHANGED duplicateRootSeenE
          ELSE /\ duplicateRootSeenE' = TRUE /\ UNCHANGED duplicateCountD
       /\ UNCHANGED <<availableRowsD, availableRowsE, claim, validationTrace,
                       AttemptVars, arrivalWindowSeen>>

AllSlotsTerminal == \A s \in Slots : Terminal(Attempt(s)) /\ Seal(s) # NoRecord
AllArrivalsConsumed ==
  availableRowsD = UniverseRows /\ availableRowsE = UniverseRows
MissedPartialWindow ==
  Case = "H-duplicate-partial" /\ availableRowsD = UniverseRows
  /\ ~duplicateRootSeenD
DuplicateExhaustedD == (duplicateCountD = DuplicateLimitD) \/ MissedPartialWindow
DuplicateExhaustedE == duplicateRootSeenE
NoStateChangingActionEnabled ==
  /\ ~IssueEnabled
  /\ \A s \in Slots :
       ~(OpenEnabled(s) \/ ApplyEnabled(s) \/ ResolveEnabled(s) \/ UseEnabled(s))
  /\ \A p \in Peers :
       ~DuplicateEnabled(p) /\ (\A row \in ReceiveRows(p) : ~ReceiveEnabled(p, row))
QuiesceEnabled ==
  /\ claim # NoRecord
  /\ AllSlotsTerminal /\ AllArrivalsConsumed
  /\ DuplicateExhaustedD /\ DuplicateExhaustedE
  /\ NoStateChangingActionEnabled
QuiescentDisposition ==
  IF ~QuiesceEnabled THEN NoRecord
  ELSE IF MissedPartialWindow
       THEN "QUIESCENT_NON_WITNESS_MISSED_PARTIAL_DUPLICATE_WINDOW"
       ELSE IF Case = "H-duplicate-partial"
            THEN "QUIESCENT_AFTER_PARTIAL_DUPLICATE_WITNESS" ELSE "QUIESCENT"
Quiesce == QuiesceEnabled /\ UNCHANGED vars
Next ==
  Issue
  \/ (\E s \in Slots : Open(s) \/ Apply(s) \/ Resolve(s) \/ Use(s))
  \/ (\E p \in Peers :
         DuplicateRoot(p) \/ (\E row \in ReceiveRows(p) : ReceiveNew(p, row)))
  \/ Quiesce
\* Standard temporal stuttering convention, no fairness. Next has no
\* unconditional stutter action; only exhausted-workload Quiesce adds one.
Spec == Init /\ [][Next]_vars

\* Structural shape checks permit incomplete ready/done and borrowed cuts.
\* They never refer to output-oracle constants or successful-only row sets.
OptionalRows(v) == IF v = NoRecord THEN TRUE ELSE v \subseteq UniverseRows
OptionalIds(v) == IF v = NoRecord THEN TRUE ELSE v \subseteq RowIds(UniverseRows)
OptionalString(v) == IF v = NoRecord THEN TRUE ELSE v \in STRING
OptionalRootRows(v) ==
  IF v = NoRecord THEN TRUE
  ELSE /\ DOMAIN v = {"rootD", "rootE"}
       /\ v.rootD \in UniverseRows \cup {NoRecord}
       /\ v.rootE \in UniverseRows \cup {NoRecord}
OptionalRootMembers(v) ==
  IF v = NoRecord THEN TRUE
  ELSE /\ DOMAIN v = {"rootD", "rootE"}
       /\ OptionalIds(v.rootD) /\ OptionalIds(v.rootE)
RowSetFields ==
  {"availabilityAtOpenRows","localAtResolveRows","resolvedRootRows",
   "localHeldMemberRows","heldMemberRows","remoteAtResolveRows","borrowedRows",
   "consumedRootRows","consumedMemberRows"}
IdSetFields ==
  {"availabilityAtOpenIds","localAtResolveIds","resolvedMemberIds",
   "localHeldMemberIds","localMissingMembers","heldMemberIds",
   "remoteAtResolveIds","borrowedIds","consumedMemberIds"}
AttemptType(a) ==
  /\ DOMAIN a = DOMAIN UnusedAttempt
  /\ a.phase \in {"unused","open","applied","ready","failed","done"}
  /\ a.reason \in {NoRecord,"missing-root","missing-member"}
  /\ a.resultPresent \in BOOLEAN
  /\ a.status \in {NoRecord,0,2}
  /\ a.receiptBeforeUse \in {NoRecord,TRUE,FALSE}
  /\ \A field \in RowSetFields : OptionalRows(a[field])
  /\ \A field \in IdSetFields : OptionalIds(a[field])
  /\ OptionalRootRows(a.checkedRootRows)
  /\ OptionalRootMembers(a.checkedRootMembers)
  /\ OptionalRootMembers(a.resolvedMembers)
  /\ OptionalString(a.missingRoot)
  /\ OptionalString(a.stdout) /\ OptionalString(a.stderr)
  /\ IF a.checkedRootOrder = NoRecord THEN TRUE
     ELSE a.checkedRootOrder \in Seq(SuppliedRootIds)
  /\ a.request \in {NoRecord} \cup {RequestBody(s) : s \in Slots}
  /\ a.appliedClaim \in {NoRecord, ClaimBody}
  /\ IF a.resultRelation = NoRecord THEN TRUE
     ELSE \A row \in a.resultRelation : row \in Seq(STRING) /\ Len(row) = 4
  /\ IF a.resultInput = NoRecord THEN TRUE
     ELSE DOMAIN a.resultInput = DOMAIN ResultInputBody(a)
TypeOK ==
  /\ availableRowsD \in InventoryDomain(PeerD)
  /\ availableRowsE \in InventoryDomain(PeerE)
  /\ claim \in {NoRecord, ClaimBody}
  /\ validationTrace \in {<<>>, <<ValidationEvent>>}
  /\ duplicateCountD \in 0..DuplicateLimitD /\ duplicateRootSeenE \in BOOLEAN
  /\ IF ArrivalCase THEN arrivalWindowSeen \in BOOLEAN ELSE arrivalWindowSeen = NoRecord
  /\ \A s \in Slots : AttemptType(Attempt(s))
  /\ \A s \in Slots : IF Seal(s) = NoRecord THEN TRUE ELSE AttemptType(Seal(s))

HealthyCases ==
  {"N","H-root-D","H-root-E","H-member-D","H-member-E",
   "H-complete-pair","H-retry-pair","H-duplicate-partial","H-duplicate-complete"}
GlobalCases == {"M-global-D","M-global-E"}
PartialCases == {"M-partial-D","M-partial-E","M-partial-arrival-before-Use"}
ConfigValid ==
  /\ Case \in HealthyCases \cup GlobalCases \cup PartialCases
  /\ Mode = IF Case \in GlobalCases THEN "M-global"
            ELSE IF Case \in PartialCases THEN "M-partial" ELSE "N"
  /\ FaultPeer = IF Case \in {"M-global-D","M-partial-D",
                              "M-partial-arrival-before-Use"} THEN PeerD
                 ELSE IF Case \in {"M-global-E","M-partial-E"} THEN PeerE ELSE NoRecord
  /\ TargetSlot = IF Case \in {"H-root-D","H-member-D","M-global-D","M-partial-D",
                               "M-partial-arrival-before-Use"} THEN SlotD1
                  ELSE IF Case \in {"H-root-E","H-member-E","M-global-E","M-partial-E"}
                       THEN SlotE1 ELSE NoRecord
  /\ DuplicatePeer = IF Case \in {"H-duplicate-partial","H-duplicate-complete"}
                     THEN PeerD ELSE NoRecord
InventoryIntegrity ==
  /\ availableRowsD \in InventoryDomain(PeerD)
  /\ availableRowsE \in InventoryDomain(PeerE)
ClaimContinuity ==
  IF claim = NoRecord THEN validationTrace = <<>>
  ELSE claim = ClaimBody /\ validationTrace = <<ValidationEvent>>
TerminalWriteOnce ==
  \A s \in Slots :
    IF Seal(s) = NoRecord THEN ~Terminal(Attempt(s))
    ELSE Terminal(Attempt(s)) /\ Attempt(s) = Seal(s)
RequestContinuity ==
  \A s \in Slots :
    IF Attempt(s).phase = "unused" THEN Attempt(s) = UnusedAttempt
    ELSE /\ Attempt(s).request = RequestBody(s)
         /\ IF Attempt(s).phase = "open" THEN Attempt(s).appliedClaim = NoRecord
            ELSE Attempt(s).appliedClaim = ClaimBody
LocalResolveAttempt(a, p) ==
  IF a.localAtResolveRows = NoRecord THEN TRUE
  ELSE LET scan == ScanLocal(a.localAtResolveRows, a.request.rootOrder)
       IN /\ a.localAtResolveRows \in InventoryDomain(p)
          /\ a.availabilityAtOpenRows \subseteq a.localAtResolveRows
          /\ a.localAtResolveRows \subseteq Rows(p)
          /\ a.localAtResolveIds = RowIds(a.localAtResolveRows)
          /\ a.checkedRootOrder = scan.rootOrder
          /\ a.checkedRootRows = scan.rootRows
          /\ a.checkedRootMembers = scan.rootMembers
          /\ a.missingRoot = scan.missingRoot
          /\ a.resolvedRootRows = scan.resolvedRootRows
          /\ a.resolvedMembers = scan.resolvedMembers
          /\ a.resolvedMemberIds = scan.memberIds
          /\ a.remoteAtResolveRows = NoRecord /\ a.remoteAtResolveIds = NoRecord
          /\ a.borrowedRows = NoRecord /\ a.borrowedIds = NoRecord
          /\ IF scan.missingRoot # NoRecord
             THEN /\ a.localHeldMemberRows = NoRecord
                  /\ a.localHeldMemberIds = NoRecord
                  /\ a.localMissingMembers = NoRecord
                  /\ a.heldMemberRows = NoRecord /\ a.heldMemberIds = NoRecord
             ELSE LET held == RowsForIds(a.localAtResolveRows, scan.memberIds)
                  IN /\ a.localHeldMemberRows = held
                     /\ a.localHeldMemberIds = RowIds(held)
                     /\ a.localMissingMembers = scan.memberIds \ a.localAtResolveIds
                     /\ a.heldMemberRows = held /\ a.heldMemberIds = RowIds(held)
LocalResolveOnly == \A s \in Slots : LocalResolveAttempt(Attempt(s), SlotPeer(s))
NoConsumption(a) ==
  a.consumedRootRows = NoRecord /\ a.consumedMemberRows = NoRecord
  /\ a.consumedMemberIds = NoRecord
FrozenAttemptConsumption(a) ==
  IF a.phase # "done" THEN NoConsumption(a)
  ELSE /\ a.consumedRootRows = a.resolvedRootRows
       /\ a.consumedMemberRows = a.heldMemberRows
       /\ a.consumedMemberIds = a.heldMemberIds
       /\ a.resultInput = ResultInputBody(a)
FrozenConsumption == \A s \in Slots : FrozenAttemptConsumption(Attempt(s))
AbsentResult(a) ==
  ~a.resultPresent /\ a.resultRelation = NoRecord /\ a.resultInput = NoRecord
FailureHasNoResult ==
  \A s \in Slots :
    IF Attempt(s).phase = "failed"
    THEN NoConsumption(Attempt(s)) /\ AbsentResult(Attempt(s)) ELSE TRUE
CompleteLocalConsumption(a) ==
  IF a.localAtResolveRows = NoRecord THEN FALSE
  ELSE LET scan == ScanLocal(a.localAtResolveRows, a.request.rootOrder)
       IN IF scan.missingRoot # NoRecord THEN FALSE
          ELSE /\ scan.memberIds \subseteq RowIds(a.localAtResolveRows)
               /\ a.localMissingMembers = {}
               /\ a.consumedRootRows = scan.resolvedRootRows
               /\ a.consumedMemberRows = RowsForIds(a.localAtResolveRows, scan.memberIds)
               /\ a.consumedMemberIds = RowIds(a.consumedMemberRows)
SuccessLocalCompleteness ==
  \A s \in Slots :
    IF Attempt(s).phase = "done" THEN CompleteLocalConsumption(Attempt(s)) ELSE TRUE
NormalSafety ==
  /\ ConfigValid /\ TypeOK /\ InventoryIntegrity /\ ClaimContinuity
  /\ RequestContinuity /\ TerminalWriteOnce /\ LocalResolveOnly
  /\ FrozenConsumption /\ FailureHasNoResult /\ SuccessLocalCompleteness

\* Healthy targets are observations, not restrictions on normal schedules.
MissingRootWitness(s) ==
  LET a == Attempt(s) p == SlotPeer(s)
  IN /\ a.phase = "failed" /\ a.reason = "missing-root"
     /\ a.localAtResolveRows = InitialRows(p)
     /\ a.missingRoot = RemoteRootId(p)
     /\ a.resolvedMemberIds = NoRecord /\ a.heldMemberRows = NoRecord
     /\ NoConsumption(a) /\ AbsentResult(a) /\ Seal(s) = a
MissingMemberWitness(s) ==
  LET a == Attempt(s) p == SlotPeer(s)
  IN /\ a.phase = "failed" /\ a.reason = "missing-member"
     /\ a.localAtResolveRows = InitialRows(p) \cup {RemoteRootRow(p)}
     /\ a.localMissingMembers = {RemoteFactId(p)}
     /\ a.localHeldMemberIds = FixtureMemberIds \ {RemoteFactId(p)}
     /\ a.heldMemberRows = a.localHeldMemberRows
     /\ RemoteFactRow(p) \in Rows(OtherPeer(p))
     /\ NoConsumption(a) /\ AbsentResult(a) /\ Seal(s) = a
NoMissingRootWitness == ~MissingRootWitness(TargetSlot)
NoMissingMemberWitness == ~MissingMemberWitness(TargetSlot)
CompleteAttempt(a) ==
  IF a.phase # "done" THEN FALSE
  ELSE /\ a.resultPresent
       /\ a.localAtResolveRows = UniverseRows
       /\ CompleteLocalConsumption(a)
       /\ a.consumedMemberIds = FixtureMemberIds
       /\ a.status = 0 /\ a.stderr = ""
CompletePairWitness ==
  \E ds \in {SlotD1, SlotD2}, es \in {SlotE1, SlotE2} :
    /\ CompleteAttempt(Attempt(ds)) /\ CompleteAttempt(Attempt(es))
    /\ Attempt(ds).request.rootOrder = Attempt(es).request.rootOrder
    /\ Attempt(ds).request.semanticProfile = Attempt(es).request.semanticProfile
    /\ Attempt(ds).resultRelation = Attempt(es).resultRelation
    /\ Attempt(ds).stdout = Attempt(es).stdout
NoCompletePairWitness == ~CompletePairWitness
RetryPairWitness ==
  /\ MissingMemberWitness(SlotD1) /\ MissingMemberWitness(SlotE1)
  /\ dSecondAttempt.availabilityAtOpenRows = UniverseRows
  /\ eSecondAttempt.availabilityAtOpenRows = UniverseRows
  /\ CompleteAttempt(dSecondAttempt) /\ CompleteAttempt(eSecondAttempt)
  /\ dSecondAttempt.resultRelation = eSecondAttempt.resultRelation
  /\ dFirstSeal = dFirstAttempt /\ eFirstSeal = eFirstAttempt
  /\ dSecondSeal = dSecondAttempt /\ eSecondSeal = eSecondAttempt
  /\ claim = ClaimBody /\ validationTrace = <<ValidationEvent>>
NoRetryPairWitness == ~RetryPairWitness
PartialDuplicateWitness ==
  duplicateRootSeenD /\ availableRowsD = InitialRowsD \cup {RowRE}
CompleteDuplicateWitness == duplicateRootSeenD /\ availableRowsD = UniverseRows
NoPartialDuplicateWitness == ~PartialDuplicateWitness
NoCompleteDuplicateWitness == ~CompleteDuplicateWitness

\* These target checks deliberately wait for a completed Use.
\* No NormalSafety/early-ready/output judge invariant is configured in M.
DoneRequiresCompleteLocalResolve ==
  LET a == Attempt(TargetSlot)
  IN IF a.phase # "done" THEN TRUE ELSE CompleteLocalConsumption(a)
PartialArrivalBeforeUseWitness ==
  IF dFirstAttempt.phase # "done" THEN FALSE
  ELSE /\ ArrivalCase
       /\ arrivalWindowSeen = TRUE /\ dFirstAttempt.receiptBeforeUse = TRUE
       /\ dFirstAttempt.localAtResolveRows = InitialRowsD \cup {RowRE}
       /\ dFirstAttempt.localMissingMembers = {"u-e"}
       /\ dFirstAttempt.heldMemberRows = dFirstAttempt.localHeldMemberRows
       /\ dFirstAttempt.consumedMemberRows = dFirstAttempt.localHeldMemberRows
       /\ dFirstAttempt.consumedMemberIds = FixtureMemberIds \ {"u-e"}
       /\ dFirstAttempt.consumedRootRows = {RowRD, RowRE}
       /\ dFirstAttempt.resultPresent /\ dFirstAttempt.status = 0
       /\ dFirstAttempt.stderr = ""
       /\ dFirstAttempt.resultRelation =
            ProjectConflictRows(dFirstAttempt.localHeldMemberRows)
       /\ dFirstAttempt.stdout =
            SerializeConflictRows(dFirstAttempt.resultRelation)
       /\ dFirstSeal = dFirstAttempt
NoPartialArrivalBeforeUseWitness == ~PartialArrivalBeforeUseWitness

=============================================================================
