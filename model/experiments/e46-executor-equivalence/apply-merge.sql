INSERT INTO root VALUES ('e46-r3');
INSERT INTO root_parent VALUES ('e46-r3', 'e46-r1'), ('e46-r3', 'e46-r2');
INSERT INTO state_object VALUES ('e46-o3', 'x', 'merged-value');
INSERT INTO root_member VALUES ('e46-r3', 'e46-o3');
INSERT INTO publication VALUES ('e46-p3', 'authority-main', 'e46-r3');
INSERT INTO attestation VALUES ('e46-a3', 'e46-p3', 'binding-valid');

