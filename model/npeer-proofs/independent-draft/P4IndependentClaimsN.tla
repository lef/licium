------------------------- MODULE P4IndependentClaimsN -------------------------
EXTENDS P4StatementsN

\* Proposed statements only. The E1 and N2 gates are unchanged. No proof,
\* instance run, or independent-history witness is claimed by this module.
CONSTANTS RightCase, RightFault, RightTarget, RightDup
VARIABLES rInventory, rAttempts, rSeals, rSeen, rClaim, rTrace, rArrival
Right == INSTANCE P4StatementsN WITH
  Case <- RightCase, FaultPeer <- RightFault,
  TargetSlot <- RightTarget, DuplicatePeer <- RightDup,
  inventory <- rInventory, attempts <- rAttempts, seals <- rSeals,
  seen <- rSeen, claim <- rClaim, validationTrace <- rTrace,
  arrivalWindowSeen <- rArrival

\* The finite parameter family, Mode, NoRecord and the meanings of the rows
\* are shared. The joint behavior has one logical step index, but neither
\* projected instance must progress in lockstep with the other.
IndependentHypotheses(p,q,s,t,a,b) ==
  /\ NormalPremises /\ p # q
  /\ SlotPeer(s) = p /\ Right!SlotPeer(t) = q
  /\ a.phase = "done" /\ b.phase = "done"

SeparateOccurrences(s,t,a,b) ==
  /\ Spec /\ Right!Spec
  /\ <>(Attempt(s) = a) /\ <>(Right!Attempt(t) = b)

IndependentFullClaim ==
  \A p,q \in Peers : \A s,t \in Slots : \A a,b :
    (/\ IndependentHypotheses(p,q,s,t,a,b) /\ EqualInputs(a,b)
     /\ SeparateOccurrences(s,t,a,b)) => Agree(a,b)

IndependentEffectiveClaim ==
  \A p,q \in Peers : \A s,t \in Slots : \A a,b :
    (/\ IndependentHypotheses(p,q,s,t,a,b) /\ EqualEffectiveInputs(a,b)
     /\ SeparateOccurrences(s,t,a,b)) => Agree(a,b)
=============================================================================
