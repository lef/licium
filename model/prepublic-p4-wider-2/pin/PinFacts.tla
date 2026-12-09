---------------- MODULE PinFacts ----------------
EXTENDS P4Judge
SentinelSeparated ==
  NoRecord \notin (InventoryDomain(PeerD) \cup InventoryDomain(PeerE))
EqualInputs(a,b) ==
  /\ a.localAtResolveRows = b.localAtResolveRows
  /\ a.request.rootOrder = b.request.rootOrder
  /\ a.request.rootIds = b.request.rootIds /\ a.request.pinText = b.request.pinText
  /\ a.request.command = b.request.command /\ a.request.claimId = b.request.claimId
  /\ a.request.semanticProfile = b.request.semanticProfile
  /\ a.request.checkedDefinitionRows = b.request.checkedDefinitionRows
  /\ a.request.implementationSourcePins = b.request.implementationSourcePins
  /\ a.request.checkerAssumption = b.request.checkerAssumption
  /\ a.appliedClaim = b.appliedClaim
Agree(a,b) ==
  /\ CompleteLocalConsumption(a) /\ CompleteLocalConsumption(b)
  /\ a.consumedRootRows = b.consumedRootRows
  /\ a.consumedMemberRows = b.consumedMemberRows
  /\ a.consumedMemberIds = b.consumedMemberIds
  /\ a.resultPresent = TRUE /\ b.resultPresent = TRUE
  /\ a.resultRelation = b.resultRelation /\ a.stdout = b.stdout
  /\ a.status = 0 /\ b.status = 0 /\ a.stderr = "" /\ b.stderr = ""
EqualExceptPin(a,b) ==
  /\ a.localAtResolveRows = b.localAtResolveRows
  /\ a.request.rootOrder = b.request.rootOrder
  /\ a.request.rootIds = b.request.rootIds
  /\ a.request.command = b.request.command /\ a.request.claimId = b.request.claimId
  /\ a.request.semanticProfile = b.request.semanticProfile
  /\ a.request.checkedDefinitionRows = b.request.checkedDefinitionRows
  /\ a.request.implementationSourcePins = b.request.implementationSourcePins
  /\ a.request.checkerAssumption = b.request.checkerAssumption
  /\ a.appliedClaim = b.appliedClaim
=================================================
