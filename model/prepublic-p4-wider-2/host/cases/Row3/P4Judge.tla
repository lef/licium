------------------------ MODULE P4Judge ------------------------
EXTENDS P4Candidate, P4Expected

\* Bindings reviewed against MODEL-INTERFACE.md SHA-256
\* 04ea3048239e47e4f54282db7f443311b844fcaee9b2aedeb6ca7b81fe9f6e2c and
\* ORACLE-HANDSHAKE.md SHA-256
\* 735fde79b298e283edca0e0527dba364da77736f5c6bb09f2a25367678dce9ad.
\* The candidate module is the unchanged transition system. Expected is an
\* independent pure oracle; neither Candidate nor its state imports it.

\* For nonterminal phases, the output/result leaves must remain absent. In
\* particular, a present empty string or empty relation is not NoRecord.
PreterminalOutputAbsent(a) ==
  /\ a.resultPresent = FALSE
  /\ a.resultInput = NoRecord
  /\ a.resultRelation = NoRecord
  /\ a.stdout = NoRecord
  /\ a.stderr = NoRecord
  /\ a.status = NoRecord

ExpectedFailureOutput(a, expected) ==
  IF expected.kind = "failed"
  THEN /\ a.phase = "failed"
       /\ a.resultPresent = FALSE
       /\ a.status = expected.status
       /\ a.stdout = expected.stdout
       /\ a.stderr = expected.stderr
       /\ a.resultRelation = NoRecord
       /\ a.resultInput = NoRecord
       /\ a.consumedRootRows = NoRecord
       /\ a.consumedMemberRows = NoRecord
       /\ a.consumedMemberIds = NoRecord
       /\ IF expected.failureClass = "missing-root"
             THEN /\ a.reason = "missing-root"
                  /\ a.missingRoot = expected.missingId
             ELSE IF expected.failureClass = "missing-member"
                  THEN /\ a.reason = "missing-member"
                       /\ a.missingRoot = NoRecord
                       /\ a.localMissingMembers = {expected.missingId}
                  ELSE FALSE
  ELSE FALSE

ExpectedSuccessOutput(a, expected) ==
  IF expected.kind = "done"
  THEN /\ a.phase = "done"
       /\ a.resultPresent = TRUE
       /\ a.resultInput # NoRecord
       /\ a.status = expected.status
       /\ a.stdout = expected.stdout
       /\ a.stderr = expected.stderr
       /\ a.resultRelation = expected.resultRelation
  ELSE FALSE

NormalAttemptTerminalOutput(a) ==
  IF a.phase \in {"unused", "open", "applied", "ready"}
  THEN PreterminalOutputAbsent(a)
  ELSE IF a.phase = "failed" \/ a.phase = "done"
       THEN IF a.localAtResolveRows = NoRecord
            THEN FALSE
            ELSE LET expected ==
                     ExpectedTerminalForLocalCut(a.localAtResolveRows)
                 IN IF ~expected.valid
                    THEN FALSE
                    ELSE IF a.phase = "failed"
                         THEN ExpectedFailureOutput(a, expected)
                         ELSE ExpectedSuccessOutput(a, expected)
       ELSE FALSE

\* This is a judge invariant only. It is not part of Candidate Init, Next,
\* Spec, a type domain, or any Candidate guard. N configures it alongside
\* Candidate's unchanged NormalSafety; M configs must not use it as an
\* invariant or early mutant filter.
NormalTerminalOutput ==
  /\ NormalAttemptTerminalOutput(dFirstAttempt)
  /\ NormalAttemptTerminalOutput(dSecondAttempt)
  /\ NormalAttemptTerminalOutput(eFirstAttempt)
  /\ NormalAttemptTerminalOutput(eSecondAttempt)

====================================================================
