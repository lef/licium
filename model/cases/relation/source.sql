INSERT INTO pairs (id, value) VALUES
    ('workload/run-42', 'image:sha256:1111'),
    ('workload/run-42', 'deployment/deploy-7'),
    ('deployment/deploy-7', 'region:asia-northeast1'),
    ('deployment/deploy-7', 'service/billing'),
    ('service/billing', 'service-name:billing'),
    ('service/billing', 'organization/acme'),
    ('organization/acme', 'organization-name:Acme'),
    ('organization/acme', 'workload/run-42');

