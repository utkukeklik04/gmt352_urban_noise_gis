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
```

## Database Schema
The spatial database consists of 6 relational tables in `EPSG:4326`:
- `districts` — Study districts (Çankaya, Yenimahalle, Etimesgut)
- `sensitive_sites` — Hospitals, residential areas, and university campuses
- `noise_sources` — Arterial nodes and entertainment/venue noise corridors
- `noise_measurements` — Acoustic measurements (`leq_db`)
- `citizen_complaints` — Noise complaints with workflow status (`open`, `in_review`, etc.)
- `inspection_tasks` — Field inspection dispatches linked to complaints

### Data Integrity Notes
- Replaced overlapping `site_id = 1` with `site_id = 15` (*Etlik Şehir Hastanesi*).
- Added `Etlik Şehir Hastanesi Kavşağı` (`source_id = 14`) along with its corresponding measurement record.

## Verified Queries & Results (`sql/02_queries.sql`)

### 1. Spatial Proximity Analysis — 250 m Buffer (`ST_DWithin`)
Screenshot: `docs/screenshots/ss1_proximity_250m.png`

Identifies noise sources within 250 m (geodetic distance) of a sensitive site:

| `source_id` | Noise Source | Type | Nearest Sensitive Site | Distance (m) |
| --- | --- | --- | --- | ---: |
| 9 | Eryaman Stadyumu | `venue` | Eryaman 1-2 Etap Konut Bölgesi | 89.52 |
| 14 | Etlik Şehir Hastanesi Kavşağı | `arterial_node` | Etlik Sehir Hastanesi | 135.56 |
| 1 | Ana Arter Kavsagi | `arterial_node` | Ankara Bilkent Sehir Hastanesi | 135.69 |

### 2. District Stress Score Ranking
Screenshot: `docs/screenshots/ss2_stress_score.png`

Calculated as:
`stress_score = (avg_leq_db * 0.7) + (active_complaints * 3.0)`

| District | Stress Score |
| --- | ---: |
| Etimesgut | 55.64 |
| Çankaya | 55.06 |
| Yenimahalle | 54.19 |

### 3. Inspection Dispatch & Complaint Update (`WITH new_task ... UPDATE`)
Screenshot: `docs/screenshots/ss3_dispatch_update.png`

Transactional workflow for `complaint_id = 1`:
- Created an inspection task assigned to `Team-Alpha` with state `dispatched`.
- Updated the linked complaint status from `open` to `in_review`.

### 4. All-Source Nearest Sensitive Site Check (`ST_Distance`)
Screenshot: `docs/screenshots/ss4_nearest_sensitive_site.png`

Confirms that sources outside the 250 m buffer remain stored in the database and explains why they are excluded from the SS 1 proximity filter:

| `source_id` | Noise Source | Type | Nearest Sensitive Site | Distance (m) |
| --- | --- | --- | --- | ---: |
| 9 | Eryaman Stadyumu | `venue` | Eryaman 1-2 Etap Konut Bölgesi | 89.52 |
| 14 | Etlik Şehir Hastanesi Kavşağı | `arterial_node` | Etlik Sehir Hastanesi | 135.56 |
| 1 | Ana Arter Kavsagi | `arterial_node` | Ankara Bilkent Sehir Hastanesi | 135.69 |
| 13 | Göksu Parkı Çevresi Kafe/Mekân Hattı | `venue` | Eryaman 1-2 Etap Konut Bölgesi | 2107.03 |
| 12 | Tunalı Hilmi Caddesi Eğlence Hattı | `venue` | Hacettepe Universitesi Sihhiye Kamp... | 2597.32 |
| 11 | Istanbul Yolu Eryaman Yonu | `arterial_node` | Eryaman 1-2 Etap Konut Bölgesi | 3164.29 |
| 10 | Eskisehir Yolu - Konya Yolu Baglanti Kavs... | `arterial_node` | Hacettepe Universitesi Sihhiye Kamp... | 4396.86 |

## Limitations & Next Steps
- Downstream `active_complaints` filtering should be checked consistently after transitioning a complaint from `open` to `in_review`.
- Final project submission will build on this verified interim milestone with the complete written report.