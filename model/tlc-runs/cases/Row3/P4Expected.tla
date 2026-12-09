---------------------- MODULE P4Expected ----------------------
EXTENDS Naturals, Sequences, FiniteSets

\* Independent E76 literals. Source pins: SOURCE-ORACLE-INVENTORY.md
\* 968e024d8e24e4a51d39fed1c091019e8b65fe4eed5c4141f14dab0bf6da8aa8
\* base.tsv 815cefa5aad35e8407ec768343174598583719a2a1ccec92dbdfcb34e2f213ba
\* peer-d.tsv 8ce2aa9c4e5fbbeeb0b1859ec5d560dd693cb385ad6f6bb15467d924477ea10a
\* peer-e.tsv 98ae4fbf785fe40d562f3e23235bc5c4b782bdc77fc08b30fe11f600861e41ac
\* Oracle asset complete.tsv SHA-256 ffb38865f415bbe361a69e8235b78829d04294651f2ac9acda91f71dbdaf4bad
\* expected rows below are transcribed independently from the pinned source rows.

ExpectedRootOrder == <<"r-d", "r-e">>
ExpectedRootIds == {"r-d", "r-e"}

ExpectedRootRowD ==
  <<"r-d", "root", "authority", "-", "-", "-", "-", "r0",
    "def-compatible,def-resolution,def-strict,def-unique,g0,u-d", "-">>

ExpectedRootRowE ==
  <<"r-e", "root", "authority", "-", "-", "-", "-", "r0",
    "def-compatible,def-resolution,def-strict,def-unique,g0,u-e", "-">>

ExpectedRootRows == {ExpectedRootRowD, ExpectedRootRowE}

ExpectedMembersRD ==
  {"def-compatible", "def-resolution", "def-strict", "def-unique", "g0", "u-d"}

ExpectedMembersRE ==
  {"def-compatible", "def-resolution", "def-strict", "def-unique", "g0", "u-e"}

ExpectedRowDefCompatible ==
  <<"def-compatible", "definition", "-", "-", "-", "-", "-", "-", "-", "compatible">>
ExpectedRowDefResolution ==
  <<"def-resolution", "definition", "-", "-", "-", "-", "-", "-", "-", "resolution-choice">>
ExpectedRowDefStrict ==
  <<"def-strict", "definition", "-", "-", "-", "-", "-", "-", "-", "grant-retract">>
ExpectedRowDefUnique ==
  <<"def-unique", "definition", "-", "-", "-", "-", "-", "-", "-", "unique-login">>
ExpectedRowG0 ==
  <<"g0", "fact", "alice", "role", "admin", "line-role", "-", "-", "-", "-">>
ExpectedRowR0 ==
  <<"r0", "root", "authority", "-", "-", "-", "-", "-",
    "def-compatible,def-resolution,def-strict,def-unique,g0", "-">>
ExpectedRowUD ==
  <<"u-d", "fact", "Alice", "login", "alice", "line-login-a", "-", "-", "-", "-">>
ExpectedRowUE ==
  <<"u-e", "fact", "Bob", "login", "alice", "line-login-b", "-", "-", "-", "-">>

ExpectedUniverseRows ==
  {ExpectedRowDefCompatible, ExpectedRowDefResolution,
   ExpectedRowDefStrict, ExpectedRowDefUnique, ExpectedRowG0, ExpectedRowR0,
   ExpectedRootRowD, ExpectedRowUD, ExpectedRootRowE, ExpectedRowUE,
   <<"u-x", "fact", "Cara", "login", "alice", "line-login-c", "-", "-", "-", "-">>}

ExpectedCompleteRelation ==
  {<<"compatible", "def-compatible", "0", "compatible">>,
   <<"conflict-unique-login", "def-unique", "u-d,u-e", "conflict">>}

ExpectedCompleteStdout ==
  "compatible\tdef-compatible\t0\tcompatible\n"
  \o "conflict-unique-login\tdef-unique\tu-d,u-e\tconflict\n"

ExpectedSuccessStatus == 0
ExpectedSuccessStderr == ""
ExpectedFailureStatus == 2
ExpectedFailureStdout == ""
ExpectedErrorPrefix == "E76_INCOMPLETE_ROOT: "

ExpectedSelectedMemberIds == ExpectedMembersRD \cup ExpectedMembersRE
ExpectedRequiredIds == ExpectedRootIds \cup ExpectedSelectedMemberIds

ExpectedLocalRowIds(rows) == {row[1] : row \in rows}
ExpectedLocalRowsHaveUniqueIds(rows) ==
  \A left, right \in rows : left[1] = right[1] => left = right

\* The caller first tests its shared NoRecord sentinel. This predicate accepts
\* only fixed literal-row subsets; base/r0 presence is not an E76 requirement.
ExpectedIsFixedLocalRowSet(rows) ==
  IF rows \in SUBSET ExpectedUniverseRows
  THEN ExpectedLocalRowsHaveUniqueIds(rows)
  ELSE FALSE

ExpectedInvalidTerminal ==
  [valid |-> FALSE, kind |-> "invalid", failureClass |-> "invalid",
   missingId |-> "", status |-> 0, stdout |-> "", stderr |-> "",
   resultPresent |-> FALSE]

ExpectedFailure(missingId, failureClass) ==
  [valid |-> TRUE, kind |-> "failed", failureClass |-> failureClass,
   missingId |-> missingId, status |-> ExpectedFailureStatus,
   stdout |-> ExpectedFailureStdout,
   stderr |-> ExpectedErrorPrefix \o missingId \o "\n",
   resultPresent |-> FALSE]

ExpectedSuccess ==
  [valid |-> TRUE, kind |-> "done", failureClass |-> "none",
   missingId |-> "", status |-> ExpectedSuccessStatus,
   stdout |-> ExpectedCompleteStdout, stderr |-> ExpectedSuccessStderr,
   resultPresent |-> TRUE, resultRelation |-> ExpectedCompleteRelation]

ExpectedRootPresent(rows, rootId) ==
  \E row \in rows : row[1] = rootId

ExpectedChooseOne(s) == CHOOSE value \in s : TRUE

ExpectedTerminalForFixedRows(rows) ==
  LET ids == ExpectedLocalRowIds(rows)
  IN IF ~ExpectedRootPresent(rows, ExpectedRootOrder[1])
     THEN ExpectedFailure(ExpectedRootOrder[1], "missing-root")
     ELSE IF ~ExpectedRootPresent(rows, ExpectedRootOrder[2])
          THEN ExpectedFailure(ExpectedRootOrder[2], "missing-root")
          ELSE LET missingMembers == ExpectedSelectedMemberIds \ ids
               IN IF missingMembers = {}
                  THEN ExpectedSuccess
                  ELSE IF Cardinality(missingMembers) = 1
                       THEN ExpectedFailure(ExpectedChooseOne(missingMembers),
                                            "missing-member")
                       ELSE ExpectedInvalidTerminal

ExpectedTerminalForLocalCut(localRows) ==
  IF ExpectedIsFixedLocalRowSet(localRows)
  THEN ExpectedTerminalForFixedRows(localRows)
  ELSE ExpectedInvalidTerminal

======================================================================
