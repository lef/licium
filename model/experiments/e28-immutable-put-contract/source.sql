CREATE TABLE e28_attempt(step INTEGER,object_id TEXT,representation TEXT);
INSERT INTO e28_attempt VALUES (1,'object-a','encoding-v1'),(2,'object-a','encoding-v1'),(3,'object-a','encoding-v2'),(4,'object-a2','encoding-v2'),(5,'object-c','encoding-c');
CREATE TABLE e28_semantic(object_id TEXT,kind TEXT,id TEXT,value TEXT);
INSERT INTO e28_semantic VALUES ('object-a','bare','alice','role:operator'),('object-a2','bare','alice','role:operator'),('object-c','bare','alice','role:operator'),('object-c','bare','alice','locale:ja');
