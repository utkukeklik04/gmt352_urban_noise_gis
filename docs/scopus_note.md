# Scopus Reference Note

- **Citation:** Can, A., Dekoninck, L., & Botteldooren, D. (2014). Measurement network for urban noise assessment: Comparison of mobile measurements and spatial interpolation approaches. *Applied Acoustics*, 83, 75+.
- **Key Finding:** Spatial interpolation alone struggles with street-level noise variations, whereas combining fixed stations (temporal dynamics) with mobile/distributed observations (spatial coverage) and spatial aggregation yields more accurate noise mapping.
- **Adopted Metric:** Dual temporal/spatial sampling logic and network-level spatial aggregation (supporting our coverage-flag ethics rule and leq_db day/night tracking).
- **Schema/Query Mapping:** Guides 
oise_sources, 
oise_measurements (period_type day/night), and citizen_complaints spatial aggregation/proximity queries (ST_DWithin, ST_Distance).
