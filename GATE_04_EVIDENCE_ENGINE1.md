# Gate 4 Evidence — Engine 1 (Data & Integrity)

**Project:** Tourist Place Search and Ranking System
**Theme:** Theme 4 — Reporting and MIS
**Student:** Shrilakshmi G.S (USN: 01FE24BCA314)
**Evidence date:** 29 December 2026

This evidence covers Engine 1 database ownership and marks shared integration/KPI evidence as pending where the current project files do not establish a result.

## Evidence status

| Gate item | Engine 1 status | Evidence / result |
| :--- | :---: | :--- |
| A1 — RCA for major defects | Y | RCA-01 and RCA-02 below document the validation query failure and safe rerun path. |
| A2 — Regression test results after fixes | Y for Engine 1 | `documentation/DATABASE_TESTING_REPORT.md` records 7/7 dashboard comparisons, 30/30 category comparisons, 16/16 itinerary comparisons, 9/9 clean-data checks, and four edge fixtures passing after the query fix. The supplied Engine 2 source passed its syntax check and mock-based API/unit test; its separate database-backed ranking-v2 test could not connect from this execution environment. |
| A3 — Integrated end-to-end workflow across all engines | P | Available API test collections are aligned to 100 places, but the API and portal are not currently running, so there is no current end-to-end result against this database. |
| A4 — Final KPI results versus Gate 1 targets | P | Gate 1 targets are documented and `gate4_api_kpi_benchmark.py` is prepared; no final latency/concurrency measurements are available. |
| A5 — Technical report, final Integration Map, and individual ownership | Y for Engine 1 | This file, `diagrams/INTEGRATION_MAP_GATE4_ENGINE1.md`, the database documentation, and the validation report identify Engine 1 objects and ownership. Shared-engine sign-off remains a team item. |
| B1 — Every displayed number points to a documented query | Y for Engine 1 reports | Query-to-report mapping is listed in the Integration Map and database documentation. |

## A1 — Root cause analysis

| RCA | Symptom | Root cause | Fix | Retest evidence |
| :--- | :--- | :--- | :--- | :--- |
| RCA-01 | MySQL Error 1137: “Can't reopen table: mis_edge_fixture” in the edge-case `UNION` query. | The same MySQL temporary table was referenced in two `UNION` branches in one statement. MySQL does not allow reopening that temporary table within that query. | Reworked the edge fixture to use one grouped scan and an `empty` control marker that is excluded from logical counts. | The corrected validation run completed without SQL errors; the edge query returned four scenario rows. |
| RCA-02 | MySQL Error 1146 when rerunning only the edge summary query. | The full validation script had already dropped the session-local temporary fixture at its end. The isolated summary query therefore had no table to read. | Re-run the edge section from `DROP TEMPORARY TABLE` through the final drop, or run the full validation script. | The subsequent full validation run created, queried, and dropped the fixture successfully. |

## A2 — Regression results

The post-fix validation run is recorded in `documentation/DATABASE_TESTING_REPORT.md`:

- Dashboard report: seven values matched independent calculations; all flags were 1.
- Category report: six categories; all five comparison flags were 1 for every category.
- Itinerary report: four itineraries; all four comparison flags were 1 for every itinerary.
- Cleaning preview: all nine rules returned zero affected rows.
- Edge fixtures: empty, single-row, all-NULL, and duplicate-key cases returned the expected results.

The dashboard result was 100 places, 100 active, 0 inactive, 44 cities, 4.59 average rating, 43.80 average entry fee, and 4380.00 total entry fees.

## A3 — Integration evidence and open item

Engine 1 exposes the catalog and ranking configuration through `backend_db_connection.js`; the planned flow is documented in `diagrams/TO_BE_Workflow.md`. Existing local core/portal logs in the project workspace show successful health, category, place, rank, portal, and static-asset requests on 24 December 2026. Those logs predate the 29 December database validation and do not prove current end-to-end behavior.

The current Engine 1 database contains 100 active places. The available Postman collections were updated to expect 100, matching the master SQL seed and the actual row count in the shipped dataset files. Engine 2 health and catalog routes compute the active count from the database. The Engine 2 API and Engine 3 portal must still be started and run against this database to verify the current response count and connection status.

## A4 — KPI comparison

Gate 1 evidence cites the SRS targets of under 100 ms for 34 destinations, under 250 ms with 50 concurrent searches, and 99.9% uptime. The current dataset contains 100 destinations, so record the measured count alongside any comparison to the historical 34-place target. `gate4_api_kpi_benchmark.py` measures sequential and 50-concurrent catalog API responses once the API is running. No final measurements or uptime window are available yet. Workbench timings for individual SQL statements are not a substitute for API measurements.

## A5 / B1 — Engine 1 ownership and report traceability

| Engine 1 report output | Source of displayed values |
| :--- | :--- |
| Total, active, inactive, and distinct-city counts; average rating/fee; total fees | `vw_mis_headline_summary` in `database_queries.sql` |
| Per-category count, average rating/fee, nearest/farthest distance | `vw_category_summary` in `database_queries.sql` |
| Per-itinerary stop count, fee total, rating average, sightseeing hours | Aggregate query in `MIS_reporting_validation.sql`; independently recomputed in the same file |
| Active destination cards and catalog attributes | `vw_tourist_catalog` in `database_queries.sql` |
| Budget-friendly destinations | `vw_budget_friendly_places` in `database_queries.sql` |
| Itinerary stop details | `vw_itinerary_details` in `database_queries.sql` |
| Cleaning-rule affected-row counts | Data cleaning preview in `MIS_reporting_validation.sql` |

## Remaining team evidence

To close the whole-project Gate 4, run the updated API collection and portal against the 100-place database, capture the KPI benchmark output and compare it to the Gate 1 targets, then add team ownership and faculty review evidence.
