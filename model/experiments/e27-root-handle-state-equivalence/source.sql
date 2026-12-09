CREATE TABLE e27_fact(root TEXT,kind TEXT,occurrence_id TEXT,id TEXT,value TEXT);
INSERT INTO e27_fact VALUES ('e27-ra','bare','-','alice','locale:ja'),('e27-ra','occurrence','occ-a','alice','role:operator'),('e27-rb','bare','-','alice','locale:ja'),('e27-rb','occurrence','occ-a','alice','role:operator'),('e27-rc','bare','-','alice','locale:ja'),('e27-rc','occurrence','occ-a','alice','role:operator'),('e27-rc','occurrence','occ-b','alice','role:operator');
CREATE TABLE e27_parent(root TEXT,parent TEXT);
INSERT INTO e27_parent VALUES ('e27-ra','e27-pa'),('e27-rb','e27-pb'),('e27-rc','e27-pc');
