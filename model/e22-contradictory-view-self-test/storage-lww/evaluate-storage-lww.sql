SELECT id,occurrence_id,authority,value FROM e22_association WHERE occurrence_id=(SELECT MAX(occurrence_id) FROM e22_association) ORDER BY id,occurrence_id;
