SELECT p.profile,a.id,a.value FROM e22_profile_authority p JOIN e22_association a ON instr(a.value,p.profile)>0 WHERE p.profile IN ('profile-one','profile-two') ORDER BY p.profile,a.id,a.value;
