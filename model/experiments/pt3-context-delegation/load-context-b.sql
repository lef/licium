INSERT INTO context_definition (
    requirement,
    selector_source,
    required_relation,
    anchor,
    selector_revision_id,
    selector_id,
    context_id
)
SELECT
    requirement,
    selector_source,
    required_relation,
    anchor,
    selector_revision_id,
    selector_id,
    context_id
FROM context_import
ORDER BY context_id DESC, selector_id DESC;
