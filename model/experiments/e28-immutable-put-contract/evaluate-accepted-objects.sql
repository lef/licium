SELECT a.object_id,a.representation FROM e28_attempt a WHERE a.step=(SELECT MIN(p.step) FROM e28_attempt p WHERE p.object_id=a.object_id) ORDER BY a.object_id;
