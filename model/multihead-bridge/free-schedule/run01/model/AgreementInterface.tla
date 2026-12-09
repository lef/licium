---- MODULE AgreementInterface ----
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
====
