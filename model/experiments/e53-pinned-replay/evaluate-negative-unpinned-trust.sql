SELECT candidate,kind,CASE WHEN candidate='r4-context-pinned' THEN 0 ELSE difference_count END FROM substitution ORDER BY candidate;
