WITH differences(name, count) AS (
    SELECT 'accepted-publications',
      (SELECT COUNT(*) FROM (SELECT publication,authority_domain,root,trust_revision FROM l.accepted_publication EXCEPT SELECT publication,authority_domain,root,trust_revision FROM p.accepted_publication))
      + (SELECT COUNT(*) FROM (SELECT publication,authority_domain,root,trust_revision FROM p.accepted_publication EXCEPT SELECT publication,authority_domain,root,trust_revision FROM l.accepted_publication))
    UNION ALL SELECT 'headset',
      (SELECT COUNT(*) FROM (SELECT authority_domain,trust_revision,root FROM l.snapshot_head WHERE phase='final' EXCEPT SELECT authority_domain,trust_revision,root FROM p.snapshot_head WHERE phase='final'))
      + (SELECT COUNT(*) FROM (SELECT authority_domain,trust_revision,root FROM p.snapshot_head WHERE phase='final' EXCEPT SELECT authority_domain,trust_revision,root FROM l.snapshot_head WHERE phase='final'))
    UNION ALL SELECT 'intermediate-published-diagnostic',
      (SELECT COUNT(*) FROM (SELECT authority_domain,trust_revision,root FROM l.snapshot_head WHERE phase='concurrent' EXCEPT SELECT authority_domain,trust_revision,root FROM p.snapshot_head WHERE phase='concurrent'))
      + (SELECT COUNT(*) FROM (SELECT authority_domain,trust_revision,root FROM p.snapshot_head WHERE phase='concurrent' EXCEPT SELECT authority_domain,trust_revision,root FROM l.snapshot_head WHERE phase='concurrent'))
    UNION ALL SELECT 'published-result',
      (SELECT COUNT(*) FROM (
          SELECT h.root,s.id,s.value FROM l.snapshot_head h JOIN l.state_view s ON s.root=h.root WHERE h.phase='final'
          EXCEPT
          SELECT h.root,s.id,s.value FROM p.snapshot_head h JOIN p.state_view s ON s.root=h.root WHERE h.phase='final'
      ))
      + (SELECT COUNT(*) FROM (
          SELECT h.root,s.id,s.value FROM p.snapshot_head h JOIN p.state_view s ON s.root=h.root WHERE h.phase='final'
          EXCEPT
          SELECT h.root,s.id,s.value FROM l.snapshot_head h JOIN l.state_view s ON s.root=h.root WHERE h.phase='final'
      ))
    UNION ALL SELECT 'stored-objects',
      (SELECT COUNT(*) FROM (SELECT root FROM l.root EXCEPT SELECT root FROM p.root))
      + (SELECT COUNT(*) FROM (SELECT root FROM p.root EXCEPT SELECT root FROM l.root))
      + (SELECT COUNT(*) FROM (SELECT object_id,id,value FROM l.state_object EXCEPT SELECT object_id,id,value FROM p.state_object))
      + (SELECT COUNT(*) FROM (SELECT object_id,id,value FROM p.state_object EXCEPT SELECT object_id,id,value FROM l.state_object))
      + (SELECT COUNT(*) FROM (SELECT publication,authority_domain,root FROM l.publication EXCEPT SELECT publication,authority_domain,root FROM p.publication))
      + (SELECT COUNT(*) FROM (SELECT publication,authority_domain,root FROM p.publication EXCEPT SELECT publication,authority_domain,root FROM l.publication))
      + (SELECT COUNT(*) FROM (SELECT child,parent FROM l.root_parent EXCEPT SELECT child,parent FROM p.root_parent))
      + (SELECT COUNT(*) FROM (SELECT child,parent FROM p.root_parent EXCEPT SELECT child,parent FROM l.root_parent))
      + (SELECT COUNT(*) FROM (SELECT root,object_id FROM l.root_member EXCEPT SELECT root,object_id FROM p.root_member))
      + (SELECT COUNT(*) FROM (SELECT root,object_id FROM p.root_member EXCEPT SELECT root,object_id FROM l.root_member))
      + (SELECT COUNT(*) FROM (SELECT attestation,publication,binding FROM l.attestation EXCEPT SELECT attestation,publication,binding FROM p.attestation))
      + (SELECT COUNT(*) FROM (SELECT attestation,publication,binding FROM p.attestation EXCEPT SELECT attestation,publication,binding FROM l.attestation))
    UNION ALL SELECT 'trust-diagnostics',
      (SELECT COUNT(*) FROM (SELECT publication,code FROM l.trust_diagnostic EXCEPT SELECT publication,code FROM p.trust_diagnostic))
      + (SELECT COUNT(*) FROM (SELECT publication,code FROM p.trust_diagnostic EXCEPT SELECT publication,code FROM l.trust_diagnostic))
    UNION ALL SELECT 'view-at-root',
      (SELECT COUNT(*) FROM (SELECT root,id,value FROM l.state_view EXCEPT SELECT root,id,value FROM p.state_view))
      + (SELECT COUNT(*) FROM (SELECT root,id,value FROM p.state_view EXCEPT SELECT root,id,value FROM l.state_view))
)
SELECT name, count FROM differences ORDER BY name;
