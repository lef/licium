CREATE TABLE e21_event (path TEXT, seq INTEGER, receipt_id TEXT, kind TEXT, occurrence_id TEXT, id TEXT, value TEXT);
INSERT INTO e21_event VALUES
('add-first',1,'af-a1','add','occ-old','x','y'),('add-first',2,'af-a2','add','occ-new','x','y'),('add-first',3,'af-r1','retract','occ-old','x','y'),
('retract-first',1,'rf-r1','retract','occ-old','x','y'),('retract-first',2,'rf-a1','add','occ-old','x','y'),('retract-first',3,'rf-a2','add','occ-new','x','y'),
('duplicate-retract',1,'dr-a1','add','occ-old','x','y'),('duplicate-retract',2,'dr-a2','add','occ-new','x','y'),('duplicate-retract',3,'dr-r1','retract','occ-old','x','y'),('duplicate-retract',4,'dr-r2','retract','occ-old','x','y');
