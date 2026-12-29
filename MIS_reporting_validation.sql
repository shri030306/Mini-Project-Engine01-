-- Theme 4: Reporting and MIS validation pack
-- Run after database_queries.sql in MySQL 8.0.
-- This file is read-only against production tables. The only writes are to a
-- session-local TEMPORARY TABLE used for edge-case demonstrations.

USE tourist_db1;

-- REPORT 1: Category summary. One row means one category, including categories
-- with no active places (their count is 0 and averages/distances are NULL).
SELECT * FROM vw_category_summary ORDER BY category_name;

-- REPORT 2: System headline. One row means a system-wide catalog snapshot.
SELECT * FROM vw_mis_headline_summary;

-- REPORT 3: Itinerary totals. One row means one itinerary with at least one
-- active destination stop; totals cover those joined stops.
SELECT
    i.itinerary_id,
    i.itinerary_name,
    COUNT(ip.place_id) AS total_stops,
    ROUND(SUM(p.entry_fee), 2) AS total_entry_fees,
    ROUND(AVG(p.rating), 2) AS average_destination_rating,
    ROUND(SUM(ip.planned_stay_hours), 1) AS total_sightseeing_hours
FROM itineraries AS i
JOIN itinerary_places AS ip ON ip.itinerary_id = i.itinerary_id
JOIN tourist_places AS p ON p.place_id = ip.place_id AND p.status = 'ACTIVE'
WHERE i.status = 'ACTIVE'
GROUP BY i.itinerary_id, i.itinerary_name
ORDER BY i.itinerary_id;

-- INDEPENDENT RECOMPUTATION: category view versus a direct aggregate.
-- Each category row should have all five match flags equal to 1.
WITH report AS (
    SELECT category_name, total_places, avg_rating, avg_entry_fee, nearest_km, farthest_km
    FROM vw_category_summary
), direct AS (
    SELECT
        c.category_name,
        COUNT(p.place_id) AS total_places,
        ROUND(AVG(p.rating), 2) AS avg_rating,
        ROUND(AVG(p.entry_fee), 2) AS avg_entry_fee,
        MIN(p.distance_km) AS nearest_km,
        MAX(p.distance_km) AS farthest_km
    FROM categories1 AS c
    LEFT JOIN tourist_places AS p
      ON p.category_id = c.category_id AND p.status = 'ACTIVE'
    GROUP BY c.category_id, c.category_name
)
SELECT report.category_name,
       report.total_places <=> direct.total_places AS count_match,
       report.avg_rating <=> direct.avg_rating AS rating_match,
       report.avg_entry_fee <=> direct.avg_entry_fee AS fee_match,
       report.nearest_km <=> direct.nearest_km AS nearest_match,
       report.farthest_km <=> direct.farthest_km AS farthest_match
FROM report JOIN direct ON direct.category_name = report.category_name
ORDER BY report.category_name;

-- INDEPENDENT RECOMPUTATION: itinerary report joins versus correlated totals.
-- Each itinerary row should have all four match flags equal to 1.
WITH report AS (
    SELECT
        i.itinerary_id,
        COUNT(ip.place_id) AS total_stops,
        ROUND(SUM(p.entry_fee), 2) AS total_entry_fees,
        ROUND(AVG(p.rating), 2) AS average_destination_rating,
        ROUND(SUM(ip.planned_stay_hours), 1) AS total_sightseeing_hours
    FROM itineraries AS i
    JOIN itinerary_places AS ip ON ip.itinerary_id = i.itinerary_id
    JOIN tourist_places AS p ON p.place_id = ip.place_id AND p.status = 'ACTIVE'
    WHERE i.status = 'ACTIVE'
    GROUP BY i.itinerary_id
), direct AS (
    SELECT i.itinerary_id,
        (SELECT COUNT(*)
         FROM itinerary_places AS ip JOIN tourist_places AS p ON p.place_id = ip.place_id
         WHERE ip.itinerary_id = i.itinerary_id AND p.status = 'ACTIVE') AS total_stops,
        (SELECT ROUND(SUM(p.entry_fee), 2)
         FROM itinerary_places AS ip JOIN tourist_places AS p ON p.place_id = ip.place_id
         WHERE ip.itinerary_id = i.itinerary_id AND p.status = 'ACTIVE') AS total_entry_fees,
        (SELECT ROUND(AVG(p.rating), 2)
         FROM itinerary_places AS ip JOIN tourist_places AS p ON p.place_id = ip.place_id
         WHERE ip.itinerary_id = i.itinerary_id AND p.status = 'ACTIVE') AS average_destination_rating,
        (SELECT ROUND(SUM(ip.planned_stay_hours), 1)
         FROM itinerary_places AS ip JOIN tourist_places AS p ON p.place_id = ip.place_id
         WHERE ip.itinerary_id = i.itinerary_id AND p.status = 'ACTIVE') AS total_sightseeing_hours
    FROM itineraries AS i
    WHERE i.status = 'ACTIVE'
      AND EXISTS (SELECT 1 FROM itinerary_places AS ip
                  JOIN tourist_places AS p ON p.place_id = ip.place_id
                  WHERE ip.itinerary_id = i.itinerary_id AND p.status = 'ACTIVE')
)
SELECT report.itinerary_id,
       report.total_stops <=> direct.total_stops AS stops_match,
       report.total_entry_fees <=> direct.total_entry_fees AS fees_match,
       report.average_destination_rating <=> direct.average_destination_rating AS rating_match,
       report.total_sightseeing_hours <=> direct.total_sightseeing_hours AS hours_match
FROM report JOIN direct ON direct.itinerary_id = report.itinerary_id
ORDER BY report.itinerary_id;

-- INDEPENDENT RECOMPUTATION: view headline values versus direct table aggregates.
-- Each row reports one headline measure; match_flag must be 1 for every measure.
WITH direct AS (
    SELECT
        COUNT(*) AS total_places,
        SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END) AS active_places,
        SUM(CASE WHEN status = 'INACTIVE' THEN 1 ELSE 0 END) AS inactive_places,
        COUNT(DISTINCT city) AS distinct_cities,
        ROUND(AVG(rating), 2) AS average_rating,
        ROUND(AVG(entry_fee), 2) AS average_entry_fee,
        ROUND(SUM(entry_fee), 2) AS total_entry_fees
    FROM tourist_places
), report AS (
    SELECT * FROM vw_mis_headline_summary
)
SELECT 'total_places' AS metric, report.total_places AS report_value,
       direct.total_places AS recomputed_value,
       report.total_places <=> direct.total_places AS match_flag
FROM report CROSS JOIN direct
UNION ALL
SELECT 'active_places', report.active_places, direct.active_places,
       report.active_places <=> direct.active_places FROM report CROSS JOIN direct
UNION ALL
SELECT 'inactive_places', report.inactive_places, direct.inactive_places,
       report.inactive_places <=> direct.inactive_places FROM report CROSS JOIN direct
UNION ALL
SELECT 'distinct_cities', report.distinct_cities, direct.distinct_cities,
       report.distinct_cities <=> direct.distinct_cities FROM report CROSS JOIN direct
UNION ALL
SELECT 'average_rating', report.average_rating, direct.average_rating,
       report.average_rating <=> direct.average_rating FROM report CROSS JOIN direct
UNION ALL
SELECT 'average_entry_fee', report.average_entry_fee, direct.average_entry_fee,
       report.average_entry_fee <=> direct.average_entry_fee FROM report CROSS JOIN direct
UNION ALL
SELECT 'total_entry_fees', report.total_entry_fees, direct.total_entry_fees,
       report.total_entry_fees <=> direct.total_entry_fees FROM report CROSS JOIN direct;

-- DATA CLEANING PREVIEW: one row per rule; affected_rows is the number of
-- records a cleanup would need to change/remove. Expected value for each rule
-- on the constrained seed is 0. Review any nonzero result before changing data.
SELECT 'blank_place_name' AS rule_name,
       (SELECT COUNT(*) FROM tourist_places WHERE CHAR_LENGTH(TRIM(place_name)) = 0) AS affected_rows
UNION ALL
SELECT 'blank_city',
       (SELECT COUNT(*) FROM tourist_places WHERE CHAR_LENGTH(TRIM(city)) = 0)
UNION ALL
SELECT 'negative_fee',
       (SELECT COUNT(*) FROM tourist_places WHERE entry_fee < 0)
UNION ALL
SELECT 'invalid_rating',
       (SELECT COUNT(*) FROM tourist_places WHERE rating < 1 OR rating > 5)
UNION ALL
SELECT 'negative_distance',
       (SELECT COUNT(*) FROM tourist_places WHERE distance_km < 0)
UNION ALL
SELECT 'invalid_popularity',
       (SELECT COUNT(*) FROM tourist_places WHERE popularity < 0 OR popularity > 100)
UNION ALL
SELECT 'invalid_status',
       (SELECT COUNT(*) FROM tourist_places WHERE status NOT IN ('ACTIVE', 'INACTIVE'))
UNION ALL
SELECT 'duplicate_place_city_excess_rows',
       (SELECT COALESCE(SUM(dupe_rows - 1), 0)
        FROM (SELECT COUNT(*) AS dupe_rows FROM tourist_places
              GROUP BY place_name, city HAVING COUNT(*) > 1) AS duplicate_groups)
UNION ALL
SELECT 'orphan_category_rows',
       (SELECT COUNT(*) FROM tourist_places AS p
        LEFT JOIN categories1 AS c ON c.category_id = p.category_id
        WHERE c.category_id IS NULL);

-- EDGE DATASETS: all rows are session-local and removed when this connection ends.
DROP TEMPORARY TABLE IF EXISTS mis_edge_fixture;
CREATE TEMPORARY TABLE mis_edge_fixture (
    scenario_name VARCHAR(20) NOT NULL,
    place_key VARCHAR(30) NOT NULL,
    rating DECIMAL(3,2) NULL,
    entry_fee DECIMAL(10,2) NULL
);

-- The empty scenario uses one control marker. The summary query below excludes
-- that marker from its logical row count, allowing one scan of the temp table.
INSERT INTO mis_edge_fixture (scenario_name, place_key, rating, entry_fee) VALUES
('empty', '', NULL, NULL),
('single_row', 'single-1', 4.50, 10.00),
('all_null', 'null-1', NULL, NULL),
('all_null', 'null-2', NULL, NULL),
('duplicates', 'dupe-1', 3.00, 5.00),
('duplicates', 'dupe-1', 3.00, 5.00);

-- Expected checks:
-- empty: row_count=0, avg_rating=NULL (the control marker is excluded)
-- single_row: row_count=1, avg_rating=4.50
-- all_null: row_count=2, populated_ratings=0, avg_rating=NULL
-- duplicates: row_count=2, distinct_keys=1, excess_duplicate_rows=1
SELECT scenario_name,
       COUNT(*) - CASE WHEN scenario_name = 'empty' THEN 1 ELSE 0 END AS row_count,
       COUNT(rating) AS populated_ratings,
       ROUND(AVG(rating), 2) AS avg_rating,
       COUNT(DISTINCT NULLIF(place_key, '')) AS distinct_keys,
       GREATEST(
           COUNT(*) - CASE WHEN scenario_name = 'empty' THEN 1 ELSE 0 END
           - COUNT(DISTINCT NULLIF(place_key, '')),
           0
       ) AS excess_duplicate_rows
FROM mis_edge_fixture
GROUP BY scenario_name
ORDER BY scenario_name;

DROP TEMPORARY TABLE mis_edge_fixture;
