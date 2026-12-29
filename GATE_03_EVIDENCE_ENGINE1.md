# Gate 3 Evidence — Engine 1 Data and Integrity

**Project:** Tourist Place Search and Ranking System  
**Theme:** Search and Ranking System  
**Engine:** Engine 1 — Data and Integrity  
**Owner:** Shrilakshmi G.S

This sheet lists Gate 3 evidence for the database engine only. Shared API, portal, and cross-engine tests are not presented as completed Engine 1 tests.

| Gate 3 item | Engine 1 evidence | Result / status |
|---|---|---|
| Engine 1 implemented | `database_queries.sql` creates the database schema, integrity constraints, audit log and triggers, ranking configuration, seed data, and report views. | Database engine implementation is present. |
| Database regression tests | `documentation/DATABASE_TESTING_REPORT.md` and `MIS_reporting_validation.sql` record the dashboard, category, itinerary, cleaning, and edge-fixture checks. | Dashboard: 7/7 values matched; category: 30/30 comparisons matched; itinerary: 16/16 comparisons matched; cleaning preview: 9/9 rules returned zero affected rows. |
| Independent report recomputation | `MIS_reporting_validation.sql` recomputes report values from the source tables and compares them with the report views. | Recorded match flags equal 1. |
| Edge-case validation | The validation script checks an empty set, a single row, an all-NULL measure, and duplicate keys. | All four fixtures returned the expected result in the recorded run. |
| Live integration with other engines | API and portal need to be running against the current database for an end-to-end test. | Pending; no current end-to-end result is claimed here. |

## Files to show

- `database_queries.sql`
- `MIS_reporting_validation.sql`
- `documentation/DATABASE_TESTING_REPORT.md`
- `documentation/DATABASE_DOCUMENTATION.md`
- `GATE_04_EVIDENCE_ENGINE1.md` for the later Gate 4 regression and RCA record

## Demonstration

Run the validation SQL in MySQL Workbench and show the result grids for the dashboard comparison, category comparison, itinerary comparison, cleaning preview, and edge fixtures. The screenshots should show the query/result together and be saved with the project submission if the examiner requires image evidence.