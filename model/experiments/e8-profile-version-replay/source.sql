INSERT INTO pairs (id, value) VALUES
    ('start', 'middle'),
    ('middle', 'target'),
    ('target', 'sensitive-value');

CREATE TABLE profiles (
    profile_id TEXT NOT NULL,
    version TEXT NOT NULL,
    from_id TEXT NOT NULL,
    to_id TEXT NOT NULL,
    kind TEXT NOT NULL,
    content_id TEXT NOT NULL
);

INSERT INTO profiles VALUES
    ('profile/example', 'v1', 'start', 'middle', 'Ref', 'content-v1'),
    ('profile/example', 'v1', 'middle', 'target', 'Ref', 'content-v1'),
    ('profile/example', 'v2', 'start', 'middle', 'Ref', 'content-v2'),
    ('profile/example', 'v2', 'middle', 'target', 'Literal', 'content-v2');

CREATE TABLE substitutions (
    variant TEXT NOT NULL,
    profile_id TEXT NOT NULL,
    version TEXT NOT NULL,
    content_id TEXT NOT NULL,
    middle_kind TEXT NOT NULL
);

INSERT INTO substitutions VALUES
    ('baseline', 'profile/example', 'v1', 'content-v1', 'Ref'),
    ('substituted', 'profile/example', 'v1', 'content-v2', 'Literal');

CREATE TABLE profile_requests (
    request_id TEXT NOT NULL,
    profile_id TEXT NOT NULL,
    version TEXT NOT NULL,
    expected_content TEXT
);

INSERT INTO profile_requests VALUES
    ('request-conflict', 'profile/example', 'v1', 'content-v2'),
    ('request-missing', 'profile/missing', 'v1', NULL),
    ('request-unknown-version', 'profile/example', 'v9', NULL);

CREATE TABLE parameters (parameter_id TEXT NOT NULL, start_id TEXT NOT NULL);
INSERT INTO parameters VALUES ('p-middle', 'middle'), ('p-start', 'start');
