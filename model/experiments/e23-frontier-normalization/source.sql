CREATE TABLE e23_parent (child_root TEXT,parent_root TEXT);
INSERT INTO e23_parent VALUES ('ra','r0'),('rb','r0'),('rm','ra'),('rm','rb');
CREATE TABLE e23_receipt (observation TEXT,receipt_id TEXT,root TEXT);
INSERT INTO e23_receipt VALUES
('a-local','a-r0','r0'),('a-local','a-ra','ra'),
('a-after-merge','a-r0','r0'),('a-after-merge','a-ra','ra'),('a-after-merge','a-rb','rb'),('a-after-merge','a-rm','rm'),
('a-replay','a-r0','r0'),('a-replay','a-ra','ra'),('a-replay','a-rb','rb'),('a-replay','a-rm-1','rm'),('a-replay','a-rm-2','rm'),
('b-local','b-r0','r0'),('b-local','b-rb','rb'),
('b-after-merge','b-r0','r0'),('b-after-merge','b-rb','rb'),('b-after-merge','b-ra','ra'),('b-after-merge','b-rm','rm'),
('b-replay','b-r0','r0'),('b-replay','b-rb','rb'),('b-replay','b-ra','ra'),('b-replay','b-rm-1','rm'),('b-replay','b-rm-2','rm');
