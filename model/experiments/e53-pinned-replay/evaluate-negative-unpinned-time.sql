SELECT candidate,kind,CASE WHEN candidate='r5-trust-pinned' THEN 0 ELSE difference_count END FROM substitution ORDER BY candidate;
