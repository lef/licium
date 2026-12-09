CREATE TABLE e29_proposal(trace TEXT,step INTEGER,writer TEXT,expected_root TEXT,new_root TEXT);
INSERT INTO e29_proposal VALUES ('a-first',1,'a','e29-r0','e29-ra'),('a-first',2,'b','e29-r0','e29-rb'),('a-first',3,'a','e29-r0','e29-ra'),('a-first',4,'b','e29-r0','e29-rb'),('b-first',1,'b','e29-r0','e29-rb'),('b-first',2,'a','e29-r0','e29-ra'),('b-first',3,'b','e29-r0','e29-rb'),('b-first',4,'a','e29-r0','e29-ra');
CREATE TABLE e29_current(scope TEXT,root TEXT);
INSERT INTO e29_current VALUES ('scope-main','e29-r0');
CREATE TABLE e29_fact(root TEXT,kind TEXT,occurrence_id TEXT,id TEXT,value TEXT);
INSERT INTO e29_fact VALUES ('e29-r0','bare','-','alice','locale:ja'),('e29-ra','bare','-','alice','locale:ja'),('e29-ra','occurrence','occ-a','alice','role:operator'),('e29-rb','bare','-','alice','locale:ja'),('e29-rb','occurrence','occ-b','alice','role:operator');
