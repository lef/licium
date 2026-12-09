SELECT tenant_label, object_label
FROM e13_store
WHERE domain_kind = 'scoped'
ORDER BY tenant_label;
