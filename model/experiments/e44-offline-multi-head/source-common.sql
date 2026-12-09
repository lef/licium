INSERT INTO root VALUES ('e44-r0');
INSERT INTO state_object VALUES ('e44-o0', 'x', 'base-value');
INSERT INTO root_member VALUES ('e44-r0', 'e44-o0');
INSERT INTO publication VALUES ('e44-p0', 'authority-main', 'e44-r0');
INSERT INTO attestation VALUES ('e44-a0', 'e44-p0', 'binding-valid');
INSERT INTO trust_rule VALUES ('trust-v1', 'authority-main', 'binding-valid');
INSERT INTO observation_meta VALUES ('offline');

