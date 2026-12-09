INSERT INTO root VALUES ('e46-r1');
INSERT INTO root_parent VALUES ('e46-r1', 'e46-r0');
INSERT INTO state_object VALUES ('e46-o1', 'x', 'value-a');
INSERT INTO root_member VALUES ('e46-r1', 'e46-o1');
INSERT INTO publication VALUES ('e46-p1', 'authority-main', 'e46-r1');
INSERT INTO attestation VALUES ('e46-a1', 'e46-p1', 'binding-valid');
INSERT INTO transition_log VALUES ('local', 1, 'apply-root-publication-attestation', 'e46-r1', 'accepted');

INSERT INTO root VALUES ('e46-r2');
INSERT INTO root_parent VALUES ('e46-r2', 'e46-r0');
INSERT INTO state_object VALUES ('e46-o2', 'x', 'value-b');
INSERT INTO root_member VALUES ('e46-r2', 'e46-o2');
INSERT INTO publication VALUES ('e46-p2', 'authority-main', 'e46-r2');
INSERT INTO attestation VALUES ('e46-a2', 'e46-p2', 'binding-valid');
INSERT INTO transition_log VALUES ('local', 2, 'apply-root-publication-attestation', 'e46-r2', 'accepted');

INSERT INTO root VALUES ('e46-rx');
INSERT INTO state_object VALUES ('e46-ox', 'x', 'untrusted-value');
INSERT INTO root_member VALUES ('e46-rx', 'e46-ox');
INSERT INTO publication VALUES ('e46-px', 'authority-main', 'e46-rx');
INSERT INTO transition_log VALUES ('local', 3, 'store-untrusted-root-publication', 'e46-rx', 'unaccepted');

