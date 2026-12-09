INSERT INTO peer_meta VALUES ('peer-a');
INSERT INTO root VALUES ('e44-r1');
INSERT INTO root_parent VALUES ('e44-r1', 'e44-r0');
INSERT INTO state_object VALUES ('e44-o1', 'x', 'value-a');
INSERT INTO root_member VALUES ('e44-r1', 'e44-o1');
INSERT INTO publication VALUES ('e44-p1', 'authority-main', 'e44-r1');
INSERT INTO attestation VALUES ('e44-a1', 'e44-p1', 'binding-valid');
INSERT INTO exchange_object VALUES
    ('peer-a', 'peer-b', 'root', 'e44-r1'),
    ('peer-a', 'peer-b', 'state-object', 'e44-o1'),
    ('peer-a', 'peer-b', 'publication', 'e44-p1'),
    ('peer-a', 'peer-b', 'attestation', 'e44-a1');

