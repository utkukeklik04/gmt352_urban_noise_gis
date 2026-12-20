BEGIN;

-- 1. districts (200+ satır)
INSERT INTO districts (name, population, geom)
SELECT
    'Ankara_Sector_' || gs,
    15000 + (gs * 120),
    ST_Multi(
        ST_Buffer(
            ST_SetSRID(
                ST_MakePoint(
                    32.65 + ((gs % 25) * 0.015),
                    39.82 + ((gs / 25)::int * 0.012)
                ),
                4326
            )::geography,
            800
        )::geometry
    )
FROM generate_series(1, 210) AS gs
ON CONFLICT DO NOTHING;

-- 2. sensitive_sites (200+ satır)
INSERT INTO sensitive_sites (district_id, name, site_type, geom)
SELECT
    d.district_id,
    'Sensitive_Site_' || gs,
    (ARRAY['hospital', 'school', 'residential'])[((gs - 1) % 3) + 1],
    ST_SetSRID(
        ST_MakePoint(
            32.66 + ((gs % 20) * 0.012),
            39.84 + ((gs / 20)::int * 0.010)
        ),
        4326
    )
FROM generate_series(1, 220) AS gs
CROSS JOIN LATERAL (
    SELECT district_id FROM districts ORDER BY random() LIMIT 1
) d
ON CONFLICT DO NOTHING;

-- 3. noise_sources (200+ satır)
INSERT INTO noise_sources (district_id, name, source_type, db_baseline, geom)
SELECT
    d.district_id,
    'Noise_Source_' || gs,
    (ARRAY['venue', 'arterial_node', 'construction'])[((gs - 1) % 3) + 1],
    ROUND((55 + (random() * 25))::numeric, 1),
    ST_SetSRID(
        ST_MakePoint(
            32.66 + ((gs % 20) * 0.012) + 0.001,
            39.84 + ((gs / 20)::int * 0.010) + 0.001
        ),
        4326
    )
FROM generate_series(1, 240) AS gs
CROSS JOIN LATERAL (
    SELECT district_id FROM districts ORDER BY random() LIMIT 1
) d
ON CONFLICT DO NOTHING;

-- 4. noise_measurements (200+ satır; check kuralına uygun 'day'/'night')
INSERT INTO noise_measurements (source_id, measured_at, leq_db, period_type)
SELECT
    ns.source_id,
    NOW() - ((gs % 30) || ' days')::interval,
    ROUND((58 + (random() * 28))::numeric, 2),
    (ARRAY['day', 'night'])[((gs - 1) % 2) + 1]
FROM generate_series(1, 300) AS gs
CROSS JOIN LATERAL (
    SELECT source_id FROM noise_sources ORDER BY random() LIMIT 1
) ns
ON CONFLICT DO NOTHING;

-- 5. citizen_complaints (200+ satır)
INSERT INTO citizen_complaints (district_id, submitted_at, category, status, geom)
SELECT
    d.district_id,
    NOW() - ((gs % 45) || ' days')::interval,
    (ARRAY['traffic', 'venue', 'construction'])[((gs - 1) % 3) + 1],
    (ARRAY['open', 'in_review', 'resolved'])[((gs - 1) % 3) + 1],
    ST_SetSRID(
        ST_MakePoint(
            32.67 + ((gs % 18) * 0.011),
            39.85 + ((gs / 18)::int * 0.009)
        ),
        4326
    )
FROM generate_series(1, 250) AS gs
CROSS JOIN LATERAL (
    SELECT district_id FROM districts ORDER BY random() LIMIT 1
) d
ON CONFLICT DO NOTHING;

-- 6. inspection_tasks (200+ satır; check kuralına uygun 'pending'/'dispatched'/'closed')
INSERT INTO inspection_tasks (complaint_id, assigned_team, state, created_at)
SELECT
    cc.complaint_id,
    (ARRAY['Team-Alpha', 'Team-Bravo', 'Team-Charlie'])[((gs - 1) % 3) + 1],
    (ARRAY['pending', 'dispatched', 'closed'])[((gs - 1) % 3) + 1],
    NOW() - ((gs % 20) || ' days')::interval
FROM generate_series(1, 220) AS gs
CROSS JOIN LATERAL (
    SELECT complaint_id FROM citizen_complaints ORDER BY random() LIMIT 1
) cc
ON CONFLICT DO NOTHING;

COMMIT;

SELECT 'districts' AS tbl, COUNT(*) FROM districts
UNION ALL SELECT 'sensitive_sites', COUNT(*) FROM sensitive_sites
UNION ALL SELECT 'noise_sources', COUNT(*) FROM noise_sources
UNION ALL SELECT 'noise_measurements', COUNT(*) FROM noise_measurements
UNION ALL SELECT 'citizen_complaints', COUNT(*) FROM citizen_complaints
UNION ALL SELECT 'inspection_tasks', COUNT(*) FROM inspection_tasks;