CREATE TABLE grant_evaluation_import (
    case_id                TEXT NOT NULL,
    case_order             INTEGER NOT NULL,
    evaluation_point       TEXT NOT NULL,
    requested_scope        TEXT NOT NULL,
    redelegation_requested TEXT NOT NULL
);

CREATE TABLE grant_evaluation (
    case_id                TEXT NOT NULL,
    case_order             INTEGER NOT NULL,
    evaluation_point       TEXT NOT NULL,
    requested_scope        TEXT NOT NULL,
    redelegation_requested TEXT NOT NULL
);
