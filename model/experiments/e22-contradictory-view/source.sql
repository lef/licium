CREATE TABLE e22_association (occurrence_id TEXT,id TEXT,authority TEXT,value TEXT);
INSERT INTO e22_association VALUES ('occ-sales','alice','authority-a','department:sales'),('occ-engineering','alice','authority-b','department:engineering');
CREATE TABLE e22_profile_authority (profile TEXT,authority TEXT);
INSERT INTO e22_profile_authority VALUES ('profile-one','authority-b'),('profile-two','authority-a'),('profile-require-single','authority-a'),('profile-require-single','authority-b');
