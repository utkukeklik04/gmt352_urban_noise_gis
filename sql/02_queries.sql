-- =====================================================================
-- GMT352 Urban Noise GIS - Core Spatial & Analytical Queries
-- Schema: sql/01_schema.sql (SRID: 4326)
-- =====================================================================

-- 1. ComplaintService: Yeni vatandaş şikayeti kaydı (Point, SRID 4326)
INSERT INTO citizen_complaints (
    district_id,
    submitted_at,
    category,
    status,
    geom
)
VALUES (
    1,
    CURRENT_TIMESTAMP,
    'night_noise',
    'open',
    ST_SetSRID(ST_MakePoint(32.8597, 39.9334), 4326)
)
RETURNING complaint_id, status;


-- 2. Spatial Proximity: Hassas noktalara (hastane/okul/konut) 250 m içindeki gürültü kaynakları
-- geography dönüşümü sayesinde mesafe doğrudan metre cinsinden hesaplanır.
SELECT
    ss.site_id,
    ss.name AS sensitive_site,
    ss.site_type,
    ns.source_id,
    ns.name AS noise_source,
    ns.source_type,
    ROUND(ST_Distance(ss.geom::geography, ns.geom::geography)::numeric, 2) AS distance_m
FROM sensitive_sites ss
JOIN noise_sources ns
  ON ST_DWithin(ss.geom::geography, ns.geom::geography, 250)
ORDER BY distance_m ASC;


-- 3. NoiseCalculator: İlçe bazlı gürültü ve şikayet stresi özeti
-- Ortalama ölçüm (Leq dB) ve açık şikayet sayısını birleştirerek basit bir stres skoru üretir.
SELECT
    d.district_id,
    d.name AS district_name,
    d.population,
    ROUND(AVG(nm.leq_db)::numeric, 2) AS avg_leq_db,
    COUNT(DISTINCT cc.complaint_id) FILTER (WHERE cc.status IN ('open', 'in_review')) AS active_complaints,
    ROUND((
        COALESCE(AVG(nm.leq_db), 0) * 0.7
        + COUNT(DISTINCT cc.complaint_id) FILTER (WHERE cc.status IN ('open', 'in_review')) * 3.0
    )::numeric, 2) AS stress_score
FROM districts d
LEFT JOIN noise_sources ns
  ON ns.district_id = d.district_id
LEFT JOIN noise_measurements nm
  ON nm.source_id = ns.source_id
LEFT JOIN citizen_complaints cc
  ON cc.district_id = d.district_id
GROUP BY d.district_id, d.name, d.population
ORDER BY stress_score DESC;


-- 4. InspectionDispatcher: Açık şikayet için denetim görevi açma ve durumu güncelleme
WITH new_task AS (
    INSERT INTO inspection_tasks (
        complaint_id,
        assigned_team,
        state,
        created_at
    )
    SELECT
        cc.complaint_id,
        'Team-Alpha',
        'dispatched',
        CURRENT_TIMESTAMP
    FROM citizen_complaints cc
    WHERE cc.complaint_id = 1
      AND cc.status = 'open'
    RETURNING task_id, complaint_id, assigned_team, state
)
UPDATE citizen_complaints cc
SET status = 'in_review'
FROM new_task nt
WHERE cc.complaint_id = nt.complaint_id
RETURNING nt.task_id, nt.complaint_id, nt.assigned_team, nt.state, cc.status AS complaint_status;