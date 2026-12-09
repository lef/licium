CREATE TABLE e19_receipt (
    case_id TEXT NOT NULL,
    receipt_id TEXT NOT NULL,
    delivery_id TEXT NOT NULL,
    payload_label TEXT NOT NULL,
    occurrence_id TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL
);

INSERT INTO e19_receipt VALUES
    ('case-replay', 'receipt-a1', 'delivery-a', 'payload-a', 'occ-a', 'x', 'y'),
    ('case-replay', 'receipt-a2', 'delivery-a', 'payload-a', 'occ-a', 'x', 'y'),
    ('case-replay', 'receipt-b1', 'delivery-b', 'payload-b', 'occ-b', 'x', 'y'),
    ('case-collision', 'receipt-c1', 'delivery-c', 'payload-c1', 'occ-c1', 'x', 'y'),
    ('case-collision', 'receipt-c2', 'delivery-c', 'payload-c2', 'occ-c2', 'x', 'z');
