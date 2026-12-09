SELECT id,CASE WHEN id='concurrent-heads' THEN 1 ELSE 0 END FROM result_case ORDER BY id;
