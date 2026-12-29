# Database Testing Report – Tourist Place Search and Ranking System

**Date:** 17 November 2026  
**Database:** `tourist_db1`  
**Engine 1:** Data and Integrity  
**Student:** Shrilakshmi G.S (USN: `01FE24BCA314`)  
**DBMS:** MySQL InnoDB (utf8mb4)  
**Environment:** MySQL Workbench 8.0 / MySQL Server  

---

## 1. Testing Scope

The database was tested for table creation, primary keys, foreign key cascading, unique constraints, check constraints, audit trail triggers, schema evolution (`ALTER TABLE`), and data integrity rejection under invalid input.

---

## 2. Integrity Constraint & Negative Rejection Testing

| Test Case | Description | Query / Action | Expected Result | Actual Result | Status |
| :---: | :--- | :--- | :--- | :--- | :---: |
| **TC-01** | Primary Key Uniqueness | Duplicate insert with existing `place_id` | Error: Duplicate entry | Error 1062 (Duplicate entry) | **PASS** |
| **TC-02** | City Duplicate Check | Insert same `(place_name, city)` twice | Error: Duplicate entry for key `uq_place_city` | Error 1062 | **PASS** |
| **TC-03** | Negative Entry Fee Check | `entry_fee = -50.00` | Error: Check constraint `chk_entry_fee` violated | Error 3819 (Check constraint violated) | **PASS** |
| **TC-04** | Invalid Rating Upper Bound | `rating = 6.00` | Error: Check constraint `chk_rating` violated | Error 3819 | **PASS** |
| **TC-05** | Invalid Rating Lower Bound | `rating = -1.00` | Error: Check constraint `chk_rating` violated | Error 3819 | **PASS** |
| **TC-06** | Negative Distance Check | `distance_km = -25.0` | Error: Check constraint `chk_distance` violated | Error 3819 | **PASS** |
| **TC-07** | Orphan Record Rejection | Insert with `category_id = 999` | Error: Cannot add or update a child row (FK fails) | Error 1452 (Foreign key constraint fails) | **PASS** |
| **TC-08** | Orphan Deletion Rejection | Delete referenced category with active places | Error: Cannot delete or update a parent row | Error 1451 (Cannot delete or update a parent row) | **PASS** |
| **TC-09** | Empty Name Rejection | `place_name = ''` | Error: Check constraint violated | Error 3819 | **PASS** |
| **TC-10** | Invalid Status Check | `status = 'DELETED'` | Error: Check constraint `chk_status` violated | Error 3819 | **PASS** |

---

## 3. Trigger & Audit Trail Testing

| Test Case | Description | Expected Result | Actual Result | Status |
| :---: | :--- | :--- | :--- | :---: |
| **TRG-01** | `trg_audit_insert` | New row created in `tourist_places_audit_log` with `action_type = 'INSERT_RECORD'` and timestamp | Audit row created with `CURRENT_USER()` | **PASS** |
| **TRG-02** | `trg_audit_update` (Fee) | Update entry fee: logs `old_entry_fee` and `new_entry_fee` with `action_type = 'UPDATE_ENTRY_FEE'` | Old and new fee captured with exact delta | **PASS** |
| **TRG-03** | `trg_audit_update` (Rating) | Update rating: logs `old_rating` and `new_rating` | Old and new rating captured | **PASS** |
| **TRG-04** | `trg_audit_update` (Status) | Deactivate place: logs `old_status = 'ACTIVE'`, `new_status = 'INACTIVE'` | Status change audit row recorded | **PASS** |

---

## 4. Conclusion

All 10 integrity constraints and 4 trigger audit operations successfully passed verification, confirming full compliance with Theme 2 database requirements.

## 5. Theme 4 Reporting and MIS Validation

The validation queries and edge fixtures are provided in `MIS_reporting_validation.sql`.
They were run in MySQL Workbench on **29 December 2026**. The result grids shown by
the user confirm the dashboard, category, itinerary, and cleaning checks below.

| Check | Actual result | Status |
| :--- | :--- | :--- |
| Headline report versus direct aggregation | 7 metrics matched. Total places 100; active 100; inactive 0; cities 44; average rating 4.59; average fee 43.80; total fees 4380.00. Every `match_flag` = 1. | **PASS** |
| Category report versus direct aggregation | Six categories returned; all five match flags = 1 for every category. | **PASS** |
| Itinerary totals versus independent correlated totals | Four itineraries returned; all four match flags = 1 for every itinerary. | **PASS** |
| Cleaning preview: blank labels, invalid domains, duplicates, orphan categories | All nine rules returned `affected_rows = 0`. | **PASS** |
| Empty dataset edge case | 0 logical rows; 0 populated ratings; average `NULL`; 0 distinct keys; 0 excess duplicates. | **PASS** |
| Single-row edge case | 1 row; 1 populated rating; average 4.50; 1 distinct key; 0 excess duplicates. | **PASS** |
| All-NULL measure column | 2 rows; 0 populated ratings; average `NULL`; 2 distinct keys; 0 excess duplicates. | **PASS** |
| Duplicate-key edge case | 2 rows; 2 populated ratings; average 3.00; 1 distinct key; 1 excess duplicate. | **PASS** |

The edge fixtures used a session-local temporary table and did not change the production catalog.

## 6. Gate 4 Root Cause and Regression Evidence

| RCA | Symptom | Root cause | Corrective action | Retest |
| :--- | :--- | :--- | :--- | :--- |
| RCA-01 | MySQL Error 1137: `Can't reopen table: mis_edge_fixture`. | The original edge-case `UNION` referenced the same MySQL temporary table in two branches. | Replaced the two scans with one grouped scan and an empty control marker excluded from logical counts. | Corrected validation run completed without SQL errors and returned four edge-case rows. |
| RCA-02 | MySQL Error 1146 when an edge summary query was rerun by itself. | The full validation script had already dropped its session-local fixture table. | Re-run the edge section from temporary-table creation through cleanup, or run the complete validation file. | The later full validation run recreated, queried, and dropped the fixture successfully. |

## 7. Gate 4 Evidence Limits

The Engine 1 report/query traceability is documented in `INTEGRATION_MAP_GATE4_ENGINE1.md`.
The available project evidence does not include a current three-engine end-to-end run or
final measurements against the Gate 1 latency/concurrency targets. The Engine 1 database
contains 100 active places and the Postman test collections are aligned to 100, but the API
and portal were not running during the final evidence check. `gate4_api_kpi_benchmark.py` is
prepared to measure sequential and 50-concurrent API responses once the service is running.
Gate 1’s historical 34-place target should be reported with the actual 100-place dataset count.

The supplied Engine 2 source archive also passed its JavaScript syntax check and
mock-based unit/API test. Its separate database-backed ranking-v2 test could not
connect to local MySQL from this execution environment (`ETIMEDOUT` on port 3306),
so that live regression remains unverified here.

