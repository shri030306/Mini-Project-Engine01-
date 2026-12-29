# Tourist Place Search and Ranking System – Database Documentation

**Project:** Tourist Place Search and Ranking System  
**Engine 1:** Data and Integrity  
**Student:** Shrilakshmi G.S (USN: `01FE24BCA314`)  
**Database Name:** `tourist_db1`  
**Database Engine:** MySQL InnoDB (utf8mb4)  

---

## 1. Tables Overview

### 1. `categories1`
Stores destination categories and classification metadata.
- `category_id` (INT, Primary Key, Auto Increment)
- `category_name` (VARCHAR(100), NOT NULL, UNIQUE)

### 2. `tourist_places`
Stores core destination records, entrance fees, ratings, distance, and operational status.
- `place_id` (INT, Primary Key, Auto Increment)
- `place_name` (VARCHAR(150), NOT NULL)
- `city` (VARCHAR(100), NOT NULL)
- `state` (VARCHAR(50), NOT NULL DEFAULT 'Karnataka')
- `category_id` (INT, Foreign Key referencing `categories1.category_id`)
- `description` (TEXT)
- `entry_fee` (DECIMAL(10,2), NOT NULL DEFAULT 0.00)
- `distance_km` (DOUBLE, NOT NULL DEFAULT 0.0)
- `rating` (DECIMAL(3,2), NOT NULL DEFAULT 1.00)
- `popularity` (INT, NOT NULL DEFAULT 0)
- `status` (VARCHAR(10), NOT NULL DEFAULT 'ACTIVE')
- `best_time_to_visit` (VARCHAR(50), DEFAULT 'October to March')
- `created_at` (TIMESTAMP DEFAULT CURRENT_TIMESTAMP)
- `updated_at` (TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP)

### 3. `tourist_places_audit_log`
Immutable audit register tracking every insertion and update for Theme 2 compliance.
- `audit_id` (INT, Primary Key, Auto Increment)
- `place_id` (INT, NOT NULL)
- `action_type` (VARCHAR(20), NOT NULL) – `INSERT_RECORD`, `UPDATE_ENTRY_FEE`, `UPDATE_RATING`, `STATUS_CHANGE`
- `old_entry_fee` (DECIMAL(10,2))
- `new_entry_fee` (DECIMAL(10,2))
- `old_rating` (DECIMAL(3,2))
- `new_rating` (DECIMAL(3,2))
- `old_status` (VARCHAR(10))
- `new_status` (VARCHAR(10))
- `performed_by` (VARCHAR(50), NOT NULL DEFAULT 'SYSTEM_ADMIN')
- `performed_at` (TIMESTAMP DEFAULT CURRENT_TIMESTAMP)

---

## 2. Integrity Constraints & Rules

1. **Foreign Key Rule:** `tourist_places.category_id` references `categories1(category_id)` (prevents orphan records).
2. **Duplicate Prevention:** `UNIQUE(place_name, city)` ensures no duplicate place is registered in the same city.
3. **Domain Constraints:**
   - `CHECK (entry_fee >= 0)`: Entry fees can never be negative.
   - `CHECK (distance_km >= 0)`: Distances can never be negative.
   - `CHECK (rating BETWEEN 1.00 AND 5.00)`: Ratings stay within the supported 1.00–5.00 range.
   - `CHECK (popularity BETWEEN 0 AND 100)`: Popularity stays within its normalized range.
   - `CHECK (status IN ('ACTIVE', 'INACTIVE'))`: Only valid operational statuses accepted.
   - `CHECK (CHAR_LENGTH(TRIM(place_name)) > 0)` and the same rule for `city`: required labels cannot be blank.

---

## 3. Database Triggers

1. **`trg_audit_insert`**: Automatically captures new destination postings into `tourist_places_audit_log` with `CURRENT_USER()` and timestamp.
2. **`trg_audit_update`**: Automatically captures updates to entry fees, ratings, and status, recording both `OLD` and `NEW` values.

## 4. Theme 4 Reporting and MIS Validation

- Run `MIS_reporting_validation.sql` after the master schema script.
- `vw_mis_headline_summary`: one system-wide row with total, active, inactive,
  and distinct-city counts plus rating and entry-fee measures. An empty catalog
  returns zero counts and `NULL` for averages/sum.
- Other report views: `vw_tourist_catalog` (one row per active destination),
  `vw_category_summary` (one row per category), `vw_budget_friendly_places`
  (one row per qualifying active place), and `vw_itinerary_details` (one row
  per active itinerary stop).
- Every report query states its row meaning in SQL comments.
- The seven values in `vw_mis_headline_summary`, all five category-summary
  values, and all four itinerary-summary values are independently recomputed.
  Every corresponding `match` flag should equal 1.
- Cleaning preview rules report rows that would need correction/removal. The
  expected count for each rule on the constrained seed is **0**. Review nonzero
  counts before making any data changes; the script does not auto-delete rows.
- Edge fixtures are session-local and cover an empty set, one row, an all-NULL
  measure column, and duplicate keys. They do not modify production tables.
- Engine 1 reporting workflow: read valid rows from the catalog, aggregate into
  a system/category/itinerary report, then expose the report output to the API.
  The dashboard and category aggregates require a pass over `N` place rows
  (`O(N)` reads); itinerary totals scale with the number of itinerary stops.
  This is a design complexity note, not a measured latency claim.

