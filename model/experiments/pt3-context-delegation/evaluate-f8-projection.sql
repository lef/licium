SELECT
    model,
    context_id,
    anchor,
    relation_id,
    target_id,
    relation_source
FROM pt3_f8_projection
ORDER BY model, context_id, anchor, relation_id, target_id;
