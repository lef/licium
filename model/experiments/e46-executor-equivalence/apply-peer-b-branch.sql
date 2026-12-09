INSERT INTO root VALUES ('e46-r2');
INSERT INTO root_parent VALUES ('e46-r2', 'e46-r0');
INSERT INTO state_object VALUES ('e46-o2', 'x', 'value-b');
INSERT INTO root_member VALUES ('e46-r2', 'e46-o2');
INSERT INTO publication VALUES ('e46-p2', 'authority-main', 'e46-r2');
INSERT INTO attestation VALUES ('e46-a2', 'e46-p2', 'binding-valid');

