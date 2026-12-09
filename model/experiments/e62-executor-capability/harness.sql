CREATE TABLE implemented_handler(handler_ref TEXT NOT NULL PRIMARY KEY,primitive_ref TEXT NOT NULL,semantics_ref TEXT NOT NULL);
INSERT INTO implemented_handler VALUES('handler-select-edge','select-edge','semantics-core-v1'),('handler-set-union','set-union','semantics-core-v1');
