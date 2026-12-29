# Gate 4 Integration Map — Engine 1 Data & Integrity

**Project:** Tourist Place Search and Ranking System
**Owner:** Shrilakshmi G.S (01FE24BCA314)
**Database:** MySQL 8 / InnoDB, `tourist_db1`

## Engine 1 boundary and data flow

```text
MySQL tables and integrity rules
  categories1, tourist_places, ranking_config, itineraries, itinerary_places
  tourist_places_audit_log + audit triggers
           |
           +--> reporting views and MIS aggregate queries
           |
           +--> backend_db_connection.js
                    getAllActivePlaces()
                    getActiveRankingWeights()
                    searchPlaces(filters)
           |
           +--> Engine 2 API / ranking layer --> Engine 3 interface
```

`database_queries.sql` creates and seeds the database, defines constraints and audit triggers, and creates reporting views. `backend_db_connection.js` is the Engine 1 adapter to the service layer. The current SQL validation and query traceability are in `MIS_reporting_validation.sql`.

## Report value traceability

| Display/report value | Query source |
| :--- | :--- |
| Dashboard totals and averages | `vw_mis_headline_summary` |
| Category count, averages, nearest and farthest distances | `vw_category_summary` |
| Active place card values | `vw_tourist_catalog` |
| Budget-friendly place list | `vw_budget_friendly_places` |
| Itinerary stop details | `vw_itinerary_details` |
| Itinerary aggregate totals | Itinerary aggregate query in `MIS_reporting_validation.sql` |
| Cleaning warnings and affected-row counts | Data cleaning preview query in `MIS_reporting_validation.sql` |

## Current integration boundary

Engine 1's database validation passed on 29 December 2026. Available Postman collections have been aligned to the 100-place Engine 1 seed. A current three-engine end-to-end pass is not claimed because the local API and portal were not running when checked. Run the updated collections and portal against this database before final sign-off. The Gate 1 latency/concurrency targets also need current measured results; use `gate4_api_kpi_benchmark.py` once the API is running. Engine 2's syntax check and mock-based API/unit test passed from the supplied source archive; its database-backed ranking-v2 test could not connect from this execution environment.
