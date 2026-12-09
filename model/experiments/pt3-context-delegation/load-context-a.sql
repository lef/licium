INSERT INTO context_definition (
    context_id,
    selector_id,
    selector_revision_id,
    anchor,
    required_relation,
    selector_source,
    requirement
)
SELECT
    context_id,
    selector_id,
    selector_revision_id,
    anchor,
    required_relation,
    selector_source,
    requirement
FROM context_import
ORDER BY context_id, selector_id;
