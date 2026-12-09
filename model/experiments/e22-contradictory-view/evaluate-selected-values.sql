SELECT p.profile,a.id,a.value FROM e22_profile_authority p JOIN e22_association a ON a.authority=p.authority WHERE p.profile IN ('profile-one','profile-two') ORDER BY p.profile,a.id,a.value;
