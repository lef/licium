WITH pairs(left_root,right_root) AS (VALUES('e27-ra','e27-rb'),('e27-ra','e27-rc')) SELECT left_root,right_root,left_root=right_root,left_root<>right_root FROM pairs ORDER BY left_root,right_root;
