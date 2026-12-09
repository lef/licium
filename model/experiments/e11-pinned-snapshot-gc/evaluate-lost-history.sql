SELECT item_kind, item_label,
       CASE
         WHEN item_kind = 'transition' AND EXISTS (SELECT 1 FROM e11_ops) THEN 'available'
         ELSE 'unavailable'
       END
FROM e11_requested_history
ORDER BY item_kind, item_label;
