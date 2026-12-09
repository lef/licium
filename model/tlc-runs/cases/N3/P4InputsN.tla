----------------------------- MODULE P4InputsN -----------------------------
EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS Peers, Slots, StartsD, DeliveryPeer, SlotOwner, SlotIndex

\* Source preparation only. No Expected/Judge dependency.
\* MODEL-INTERFACE.md: 04ea3048239e47e4f54282db7f443311b844fcaee9b2aedeb6ca7b81fe9f6e2c
\* Exact ten-column ASCII fixture tuples; no parser execution is claimed.
RowDefCompatible ==
  <<"def-compatible","definition","-","-","-","-","-","-","-","compatible">>
RowDefResolution ==
  <<"def-resolution","definition","-","-","-","-","-","-","-","resolution-choice">>
RowDefStrict ==
  <<"def-strict","definition","-","-","-","-","-","-","-","grant-retract">>
RowDefUnique ==
  <<"def-unique","definition","-","-","-","-","-","-","-","unique-login">>
RowG0 == <<"g0","fact","alice","role","admin","line-role","-","-","-","-">>
RowR0 ==
  <<"r0","root","authority","-","-","-","-","-",
    "def-compatible,def-resolution,def-strict,def-unique,g0","-">>
RowRD ==
  <<"r-d","root","authority","-","-","-","-","r0",
    "def-compatible,def-resolution,def-strict,def-unique,g0,u-d","-">>
RowUD == <<"u-d","fact","Alice","login","alice","line-login-a","-","-","-","-">>
RowRE ==
  <<"r-e","root","authority","-","-","-","-","r0",
    "def-compatible,def-resolution,def-strict,def-unique,g0,u-e","-">>
RowUE == <<"u-e","fact","Bob","login","alice","line-login-b","-","-","-","-">>

CheckedDefinitionRows ==
  {RowDefCompatible, RowDefResolution, RowDefStrict, RowDefUnique}
BaseRows == CheckedDefinitionRows \cup {RowG0, RowR0}
UniverseRows == BaseRows \cup {RowRD, RowUD, RowRE, RowUE}
InitialRowsD == BaseRows \cup {RowRD, RowUD}
InitialRowsE == BaseRows \cup {RowRE, RowUE}
SuppliedRootOrder == <<"r-d", "r-e">>
SuppliedRootIds == {"r-d", "r-e"}
SuppliedPinText == "r-d,r-e"
DeclaredMembersRD ==
  {"def-compatible","def-resolution","def-strict","def-unique","g0","u-d"}
DeclaredMembersRE ==
  {"def-compatible","def-resolution","def-strict","def-unique","g0","u-e"}
FixtureMemberIds == DeclaredMembersRD \cup DeclaredMembersRE
FixtureRequiredIds == FixtureMemberIds \cup SuppliedRootIds
PeerD == "D"
PeerE == "E"
SlotD1 == "D1"
SlotD2 == "D2"
SlotE1 == "E1"
SlotE2 == "E2"

FixtureShape ==
  /\ IsFiniteSet(Peers) /\ IsFiniteSet(Slots)
  /\ StartsD \subseteq Peers
  /\ DeliveryPeer \in [Peers -> Peers]
  /\ \A p \in Peers : (p \in StartsD) # (DeliveryPeer[p] \in StartsD)
  /\ SlotOwner \in [Slots -> Peers]
  /\ SlotIndex \in [Slots -> 1..Cardinality(Slots)]
  /\ \A s, t \in Slots : (SlotOwner[s] = SlotOwner[t] /\ SlotIndex[s] = SlotIndex[t]) => s = t
  /\ \A s \in Slots : SlotIndex[s] > 1 => \E t \in Slots :
       SlotOwner[s] = SlotOwner[t] /\ SlotIndex[s] = SlotIndex[t] + 1

SlotPeer(s) == SlotOwner[s]
Previous(s) == IF SlotIndex[s] = 1 THEN s ELSE
  CHOOSE t \in Slots : SlotOwner[t] = SlotOwner[s] /\ SlotIndex[t] + 1 = SlotIndex[s]
OtherPeer(p) == DeliveryPeer[p]
InitialRows(p) == IF p \in StartsD THEN InitialRowsD ELSE InitialRowsE
RemoteRootRow(p) == IF p \in StartsD THEN RowRE ELSE RowRD
RemoteFactRow(p) == IF p \in StartsD THEN RowUE ELSE RowUD
RemoteRootId(p) == RemoteRootRow(p)[1]
RemoteFactId(p) == RemoteFactRow(p)[1]
ReceiveRows(p) == {RemoteRootRow(p), RemoteFactRow(p)}
InventoryDomain(p) ==
  {InitialRows(p) \cup extra : extra \in SUBSET ReceiveRows(p)}
RowIds(rows) == {row[1] : row \in rows}
RowsForIds(rows, ids) == {row \in rows : row[1] \in ids}

\* Parse only column 9 of a locally checked Root supplied by the caller.
\* All admitted strings have nonempty, unique comma-separated tokens.
RECURSIVE CommaTokens(_, _)
CommaTokens(text, token) ==
  IF Len(text) = 0 THEN {token}
  ELSE LET tail == SubSeq(text, 2, Len(text))
       IN IF SubSeq(text, 1, 1) = ","
          THEN {token} \cup CommaTokens(tail, "")
          ELSE CommaTokens(tail, token \o SubSeq(text, 1, 1))
ParseMembers(rootRow) == CommaTokens(rootRow[9], "")

\* ASCII order for the characters occurring in admitted row/output strings.
\* String ordering is explicit; no numeric "<" is applied to strings.
AsciiAlphabet == "\t\n ,-./0123456789:ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz"
CharRank(c) ==
  CHOOSE i \in 1..Len(AsciiAlphabet) : SubSeq(AsciiAlphabet, i, i) = c
RECURSIVE AsciiLess(_, _)
AsciiLess(left, right) ==
  IF Len(left) = 0 THEN Len(right) > 0
  ELSE IF Len(right) = 0 THEN FALSE
  ELSE IF SubSeq(left, 1, 1) # SubSeq(right, 1, 1)
       THEN CharRank(SubSeq(left, 1, 1)) < CharRank(SubSeq(right, 1, 1))
  ELSE AsciiLess(SubSeq(left, 2, Len(left)),
                 SubSeq(right, 2, Len(right)))

FormatConflictRow(row) ==
  row[1] \o "\t" \o row[2] \o "\t" \o row[3] \o "\t" \o row[4]
RECURSIVE SerializeConflictRows(_)
SerializeConflictRows(rows) ==
  IF rows = {} THEN ""
  ELSE LET first ==
             CHOOSE row \in rows :
               \A other \in rows :
                 ~AsciiLess(FormatConflictRow(other), FormatConflictRow(row))
       IN FormatConflictRow(first) \o "\n"
          \o SerializeConflictRows(rows \ {first})

\* The fixed E76 named-rule branch emits compatible unconditionally after
\* admission. Projection itself is deliberately defined on partial cuts.
\* No admitted tuple is a retract; the strict branch contributes no row here.
ProjectConflictRows(memberRows) ==
  LET pairs ==
        {pair \in memberRows \X memberRows :
          /\ pair[1][2] = "fact"
          /\ pair[2][2] = "fact"
          /\ pair[1][4] = "login"
          /\ pair[2][4] = "login"
          /\ pair[1][5] = pair[2][5]
          /\ pair[1][3] # pair[2][3]
          /\ AsciiLess(pair[1][1], pair[2][1])}
      uniqueRows ==
        {<<"conflict-unique-login", "def-unique",
           pair[1][1] \o "," \o pair[2][1], "conflict">> : pair \in pairs}
  IN {<<"compatible","def-compatible","0","compatible">>} \cup uniqueRows

ClaimBody ==
  [id |-> "c-e76",
   command |-> "conflicts",
   semanticProfile |-> "E76-two-root-fixed-rules-v1",
   checkedDefinitionRows |-> CheckedDefinitionRows,
   implementationSourcePins |->
     {<<"model/six-peer-conflict/bin/evaluate.sh",
        "c8d687c78fb55b4d6b83d089b649f82e7a288f0ac4684141c14fcf8242ec85dc">>,
      <<"model/six-peer-conflict/bin/backend.sh",
        "2702e68fef9fde850dee883fdba1cd3acf0009b8ee683aec5fa4024893b045a0">>},
   checkerAssumption |-> "assumed-fixed-e76-checker"]
ValidationEvent ==
  [claimId |-> "c-e76",
   checkerAssumption |-> "assumed-fixed-e76-checker",
   outcome |-> "assumed-admitted"]
RequestBody(s) ==
  [peer |-> SlotPeer(s), slot |-> s, claimId |-> ClaimBody.id,
   command |-> ClaimBody.command,
   semanticProfile |-> ClaimBody.semanticProfile,
   checkedDefinitionRows |-> ClaimBody.checkedDefinitionRows,
   implementationSourcePins |-> ClaimBody.implementationSourcePins,
   checkerAssumption |-> ClaimBody.checkerAssumption,
   rootOrder |-> SuppliedRootOrder, rootIds |-> SuppliedRootIds,
   pinText |-> SuppliedPinText]

=============================================================================
