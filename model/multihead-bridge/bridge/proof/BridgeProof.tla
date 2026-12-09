---- MODULE BridgeProof ----
EXTENDS VersionsProof, Sequences, AgreementInterface
CONSTANT CommaTokens(_,_), AsciiLess(_,_), SerializeConflictRows(_)
P == INSTANCE P4Inputs
G == Grant
R == Retract
\* Partial encoding of ROOT NAMES ONLY. Reject unsupported Head rather than
\* silently dropping it. Order is an EXTERNAL fixed P4 rendering convention.
Supported(v) == v.heads \subseteq {G,R}
Names(v) == IF G \in v.heads THEN IF R \in v.heads THEN {"r-d","r-e"} ELSE {"r-d"}
            ELSE IF R \in v.heads THEN {"r-e"} ELSE {}
OrderOf(v) == IF G \in v.heads THEN IF R \in v.heads THEN <<"r-d","r-e">> ELSE <<"r-d">>
              ELSE IF R \in v.heads THEN <<"r-e">> ELSE <<>>
Encoded(v) == IF ~Supported(v) THEN [kind |-> "unmapped", heads |-> v.heads]
              ELSE [kind |-> "roots", rootIds |-> Names(v), rootOrder |-> OrderOf(v)]
Admitted(v) == v.heads = {G,R}

Wrap(v,s,l,c) ==
  LET e == Encoded(v)
  IN [localAtResolveRows |-> l, appliedClaim |-> c,
      request |-> [P!RequestBody(s) EXCEPT !.rootIds = e.rootIds, !.rootOrder = e.rootOrder]]
LEMMA FixtureEncoding == ASSUME NEW v, NEW s, Admitted(v) PROVE
  /\ Encoded(v).kind = "roots"
  /\ Encoded(v).rootIds = P!RequestBody(s).rootIds
  /\ Encoded(v).rootOrder = P!RequestBody(s).rootOrder
<1>1. Supported(v) /\ G \in v.heads /\ R \in v.heads BY SMT DEF Admitted, Supported
<1>2. Names(v) = {"r-d","r-e"} /\ OrderOf(v) = <<"r-d","r-e">>
  BY <1>1, SMT DEF Names, OrderOf
<1>5. Encoded(v).kind = "roots" /\ Encoded(v).rootIds = Names(v) /\ Encoded(v).rootOrder = OrderOf(v)
  BY <1>1, SMT DEF Encoded
<1>3. P!RequestBody(s).rootIds = {"r-d","r-e"} /\ P!RequestBody(s).rootOrder = <<"r-d","r-e">>
  BY SMT DEF P!RequestBody, P!SuppliedRootOrder, P!SuppliedRootIds
<1>4. QED BY <1>2, <1>3, <1>5, SMT
LEMMA SameWrapped == \A v,w,s,t,l,k,c,z :
  v = w /\ Admitted(v) /\ l=k /\ c=z =>
    EqualInputs(Wrap(v,s,l,c), Wrap(w,t,k,z))
  BY SMT DEF Wrap, EqualInputs, P!RequestBody
Mapped == \A p,q \in Peers : inbox[p] = inbox[q] => Encoded(result[p]) = Encoded(result[q])
Joint == \A p,q \in Peers, s,t \in P!Slots :
    \A l,k,c,z : inbox[p]=inbox[q] /\ Admitted(result[p]) /\ l=k /\ c=z =>
      /\ Admitted(result[q])
      /\ Encoded(result[p]).rootIds = P!RequestBody(s).rootIds
      /\ Encoded(result[q]).rootOrder = P!RequestBody(t).rootOrder
      /\ EqualInputs(Wrap(result[p],s,l,c),Wrap(result[q],t,k,z))
LEMMA MappedState == SameCutAgreement => Mapped
  BY SMT DEF SameCutAgreement, Mapped
THEOREM RootEncodingAgreement == Spec => []Mapped
  BY MappedState, SameCuts, PTL
LEMMA JoinedState == SameCutAgreement => Joint
  BY SameWrapped, FixtureEncoding, SMT DEF SameCutAgreement, Joint
THEOREM FixedShellInputAgreement == Spec => []Joint
  BY JoinedState, SameCuts, PTL
====
