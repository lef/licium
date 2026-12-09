SELECT
    model,
    context_id,
    selector_id,
    selector_revision_id,
    anchor,
    required_relation,
    selector_source,
    requirement
FROM pt3_f8_selectors
ORDER BY model, context_id, selector_id;
