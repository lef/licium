SELECT id, value
FROM e11_assoc_state
WHERE object_label IN (SELECT object_label FROM e11_object)
ORDER BY id, value;
