CREATE TABLE e24_association (id TEXT,value TEXT);
INSERT INTO e24_association VALUES ('id-a','login:shared@example.test'),('id-b','login:shared@example.test');
CREATE TABLE e24_unique_scope (scope TEXT,value TEXT);
INSERT INTO e24_unique_scope VALUES ('scope-login','login:shared@example.test');
