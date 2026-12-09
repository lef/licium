SELECT candidate,kind,CASE WHEN candidate='r1-root-only' THEN 0 ELSE difference_count END FROM substitution ORDER BY candidate;
