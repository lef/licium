SELECT candidate,kind,CASE WHEN candidate='r6-data-inputs-pinned' THEN 0 ELSE difference_count END FROM substitution ORDER BY candidate;
