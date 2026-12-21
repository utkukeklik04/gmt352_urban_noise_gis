# GMT352 Urban Noise Management GIS (Ankara)

A PostGIS-based urban noise monitoring and field-inspection management database covering **Çankaya, Yenimahalle, and Etimesgut** districts in Ankara (`EPSG:4326`).

## Project Status (Completed)
- Relational PostGIS schema and spatial dataset implemented and verified in pgAdmin 4.
- Four analytical and operational query scenarios validated with screenshots.
- System architecture documented with UML and ER diagrams (`diagrams/`).
- Repository fully organized and synchronized on `main`.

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

## System Diagrams (`diagrams/`)
- `use_case.png` — System actors and core urban noise management use cases
- `class_diagram.png` — Object-level entities, attributes, and relationships
- `sequence_diagram.png` — Complaint submission to field inspection dispatch workflow
- `er_diagram.png` — Entity-Relationship diagram of the 6-table PostGIS schema

## Database Schema (`sql/01_schema.sql`)
The spatial database consists of 6 relational tables in `EPSG:4326`:
- `districts` — Study districts (Çankaya, Yenimahalle, Etimesgut)
- `sensitive_sites` — Hospitals, residential areas, and university campuses
- `noise_sources` — Arterial nodes and entertainment/venue noise corridors
- `noise_measurements` — Acoustic measurements (`leq_db`)
- `citizen_complaints` — Noise complaints with workflow status (`open`, `in_review`, etc.)
- `inspection_tasks` — Field inspection dispatches linked to complaints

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

Measures the distance from every monitored noise source to its nearest sensitive site:

| `source_id` | Noise Source | Type | Nearest Sensitive Site | Distance (m) |
| --- | --- | --- | --- | ---: |
| 9 | Eryaman Stadyumu | `venue` | Eryaman 1-2 Etap Konut Bölgesi | 89.52 |
| 14 | Etlik Şehir Hastanesi Kavşağı | `arterial_node` | Etlik Sehir Hastanesi | 135.56 |
| 1 | Ana Arter Kavsagi | `arterial_node` | Ankara Bilkent Sehir Hastanesi | 135.69 |
| 13 | Göksu Parkı Çevresi Kafe/Mekân Hattı | `venue` | Eryaman 1-2 Etap Konut Bölgesi | 2107.03 |
| 12 | Tunalı Hilmi Caddesi Eğlence Hattı | `venue` | Hacettepe Universitesi Sihhiye Kamp... | 2597.32 |
| 11 | Istanbul Yolu Eryaman Yonu | `arterial_node` | Eryaman 1-2 Etap Konut Bölgesi | 3164.29 |
| 10 | Eskisehir Yolu - Konya Yolu Baglanti Kavs... | `arterial_node` | Hacettepe Universitesi Sihhiye Kamp... | 4396.86 |

## How to Run
1. Enable PostGIS in a PostgreSQL database (`CREATE EXTENSION postgis;`).
2. Run `sql/01_schema.sql` in pgAdmin 4 to create the 6 tables and load sample data.
3. Run `sql/02_queries.sql` to execute the spatial proximity, stress score, dispatch workflow, and nearest-site queries.

## UN Sustainable Development Alignment

Although the United Nations does not enact binding domestic laws on urban noise, this project aligns with the **UN 2030 Agenda** and **New Urban Agenda (Habitat III)**—primarily **SDG 11** (Targets 11.3, 11.6, and 11.7 for sustainable cities and sensitive-site protection) and **SDG 3** (Targets 3.4 and 3.9 for health-oriented noise monitoring). It also supports **SDG 9.1** (transport infrastructure impacts), **SDG 10** (coverage-bias visibility), **SDG 16.6** (traceable inspection workflows), and **SDG 17.18** (reproducible, spatially disaggregated GIS data).


## Author
- **Utku Keklik** — Hacettepe University, Department of Geomatics Engineering (`2220674058`)
- Course: GMT352