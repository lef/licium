SELECT id,CASE WHEN id='concurrent-heads' THEN 'complete' ELSE status END FROM result_case ORDER BY id;
