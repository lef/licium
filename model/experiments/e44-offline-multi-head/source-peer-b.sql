INSERT INTO peer_meta VALUES ('peer-b');
INSERT INTO root VALUES ('e44-r2');
INSERT INTO root_parent VALUES ('e44-r2', 'e44-r0');
INSERT INTO state_object VALUES ('e44-o2', 'x', 'value-b');
INSERT INTO root_member VALUES ('e44-r2', 'e44-o2');
INSERT INTO publication VALUES ('e44-p2', 'authority-main', 'e44-r2');
INSERT INTO attestation VALUES ('e44-a2', 'e44-p2', 'binding-valid');
INSERT INTO exchange_object VALUES
    ('peer-b', 'peer-a', 'root', 'e44-r2'),
    ('peer-b', 'peer-a', 'state-object', 'e44-o2'),
    ('peer-b', 'peer-a', 'publication', 'e44-p2'),
    ('peer-b', 'peer-a', 'attestation', 'e44-a2');

