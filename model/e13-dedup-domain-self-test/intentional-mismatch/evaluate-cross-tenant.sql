-- Intentionally wrong for a tenant-scoped domain: reuse one object globally.
SELECT tenant_label, object_label
FROM e13_negative
ORDER BY tenant_label, object_label;
