# Engine 2 ↔ Engine 3 API Contract Addendum — Gate 4

**Project:** Tourist Place Search and Ranking System
**Database source of truth:** Engine 1 `tourist_db1`
**Current Engine 1 catalog:** 100 active places across 6 categories

This addendum updates the older 34-place examples in the supplied API notes to match the current Engine 1 master script and catalog files. API responses must report the current database count dynamically; the number 100 is the current seed size, not a permanent API constant.

## Data-backed response fields

| API field | Engine 1 source |
| :--- | :--- |
| `/api/health.dataset_size` | `COUNT(*)` of active records exposed by the Engine 1 catalog query/view |
| `/api/categories.categories` | `categories1` |
| `/api/places.count` | Number of returned active catalog records |
| `/api/places.places[]` | `vw_tourist_catalog` / active `tourist_places` joined to `categories1` |
| `/api/rank` candidate places | Active Engine 1 catalog records supplied to Engine 2 ranking |
| `/api/rank.metadata.weights_applied` | Active `ranking_config` row from Engine 1 |
| `/api/audit-logs` | `tourist_places_audit_log` |

Engine 2 and Engine 3 must not hard-code 34 as the live catalog count. Engine 3 may keep a 34-record offline preview, but it must distinguish that fallback from a live database response. The updated Postman collections assert 100 for the current seed.

## Gate 4 execution still required

Start the API with the local database credentials configured, confirm `/api/health` reports `CONNECTED` and `dataset_size: 100`, run the updated Postman collection, open the live portal, and capture the result. The API and portal were not running during the evidence check, so this addendum records the contract but does not claim a current integration pass.
