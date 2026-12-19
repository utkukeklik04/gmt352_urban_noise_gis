CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE districts (
    district_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    population INTEGER NOT NULL CHECK (population > 0),
    geom GEOMETRY(MultiPolygon, 4326) NOT NULL
);

CREATE TABLE sensitive_sites (
    site_id SERIAL PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    name VARCHAR(150) NOT NULL,
    site_type VARCHAR(30) NOT NULL CHECK (site_type IN ('hospital', 'school', 'residential')),
    geom GEOMETRY(Point, 4326) NOT NULL
);

CREATE TABLE noise_sources (
    source_id SERIAL PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    name VARCHAR(150) NOT NULL,
    source_type VARCHAR(30) NOT NULL CHECK (source_type IN ('venue', 'arterial_node', 'construction')),
    db_baseline NUMERIC(5,2) NOT NULL,
    geom GEOMETRY(Point, 4326) NOT NULL
);

CREATE TABLE noise_measurements (
    measurement_id SERIAL PRIMARY KEY,
    source_id INTEGER NOT NULL REFERENCES noise_sources(source_id),
    measured_at TIMESTAMP NOT NULL,
    leq_db NUMERIC(5,2) NOT NULL,
    period_type VARCHAR(10) NOT NULL CHECK (period_type IN ('day', 'night'))
);

CREATE TABLE citizen_complaints (
    complaint_id SERIAL PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES districts(district_id),
    submitted_at TIMESTAMP NOT NULL,
    category VARCHAR(40) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('open', 'in_review', 'resolved')),
    geom GEOMETRY(Point, 4326) NOT NULL
);

CREATE TABLE inspection_tasks (
    task_id SERIAL PRIMARY KEY,
    complaint_id INTEGER NOT NULL REFERENCES citizen_complaints(complaint_id),
    assigned_team VARCHAR(80) NOT NULL,
    state VARCHAR(20) NOT NULL CHECK (state IN ('pending', 'dispatched', 'closed')),
    created_at TIMESTAMP NOT NULL
);
