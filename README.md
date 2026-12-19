# GMT352 Urban Noise Management GIS (Ankara)

A PostGIS-based urban noise monitoring and field-inspection management database covering **Çankaya, Yenimahalle, and Etimesgut** districts in Ankara (`EPSG:4326`).

## Project Status (Interim Milestone — Through December 22, 2026)
- Relational PostGIS schema and sample dataset implemented and verified in pgAdmin 4.
- Four analytical/operational query scenarios validated with screenshots.
- Repository synced with updated `sql/02_queries.sql` and verification captures.

## Repository Structure
```text
gmt352_urban_noise_gis/
├── diagrams/
│   ├── class_diagram.png
│   ├── er_diagram.png
│   ├── sequence_diagram.png
│   └── use_case.png
├── docs/
│   ├── problem_sdg_ethics.md
│   ├── scopus_note.md
│   └── screenshots/
│       ├── ss1_proximity_250m.png
│       ├── ss2_stress_score.png
│       ├── ss3_dispatch_update.png
│       └── ss4_nearest_sensitive_site.png
├── sql/
│   ├── 01_schema.sql
│   └── 02_queries.sql
└── README.md