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
