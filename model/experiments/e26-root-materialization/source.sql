CREATE TABLE e26_parent(root TEXT,parent TEXT);
INSERT INTO e26_parent VALUES ('e26-ra','e26-r0'),('e26-rb','e26-r0'),('e26-rm','e26-ra'),('e26-rm','e26-rb');
CREATE TABLE e26_local(root TEXT,kind TEXT,occurrence_id TEXT,id TEXT,value TEXT);
INSERT INTO e26_local VALUES ('e26-r0','bare','-','alice','locale:ja'),('e26-ra','occurrence','occ-a','alice','role:operator'),('e26-rb','occurrence','occ-b','alice','role:operator'),('e26-rm','retract','occ-a','-','-');
CREATE TABLE e26_full(root TEXT,kind TEXT,occurrence_id TEXT,id TEXT,value TEXT);
INSERT INTO e26_full VALUES ('e26-rm','bare','-','alice','locale:ja'),('e26-rm','occurrence','occ-a','alice','role:operator'),('e26-rm','occurrence','occ-b','alice','role:operator'),('e26-rm','retract','occ-a','-','-');
