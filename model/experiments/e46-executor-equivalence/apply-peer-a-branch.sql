INSERT INTO root VALUES ('e46-r1');
INSERT INTO root_parent VALUES ('e46-r1', 'e46-r0');
INSERT INTO state_object VALUES ('e46-o1', 'x', 'value-a');
INSERT INTO root_member VALUES ('e46-r1', 'e46-o1');
INSERT INTO publication VALUES ('e46-p1', 'authority-main', 'e46-r1');
INSERT INTO attestation VALUES ('e46-a1', 'e46-p1', 'binding-valid');

