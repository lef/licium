SELECT id,CASE WHEN id='unavailable-source' THEN 'complete-empty' ELSE status END FROM result_case ORDER BY id;
