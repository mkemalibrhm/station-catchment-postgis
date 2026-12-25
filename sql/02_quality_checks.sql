-- 02_quality_checks.sql
-- Runs data quality checks on the staging tables.
-- Nothing is removed here. Each problem found becomes one row in staging.qa_issue,
-- and staging.qa_report counts the problems for every check, including checks with 0.
-- Decisions on what to remove are made later, when the clean tables are built.

DROP TABLE IF EXISTS staging.qa_issue;

CREATE TABLE staging.qa_issue (
    table_name text NOT NULL,
    raw_id integer NOT NULL,
    check_name text NOT NULL,
    detail text
);

-- 1. Station exits

-- Missing or empty geometry
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'station_exit', raw_id, 'missing_geometry', NULL
FROM staging.station_exit
WHERE geom IS NULL OR ST_IsEmpty(geom);

-- Invalid geometry (the reason is kept in detail)
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'station_exit', raw_id, 'invalid_geometry', ST_IsValidReason(geom)
FROM staging.station_exit
WHERE geom IS NOT NULL AND NOT ST_IsValid(geom);

-- Missing station name
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'station_exit', raw_id, 'missing_station_name', NULL
FROM staging.station_exit
WHERE station_name IS NULL OR TRIM(station_name) = '';

-- Missing exit code
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'station_exit', raw_id, 'missing_exit_code', NULL
FROM staging.station_exit
WHERE exit_code IS NULL OR TRIM(exit_code) = '';

-- The same station name and exit code appear more than once
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'station_exit', e.raw_id, 'duplicate_name_and_code', e.station_name || ' / ' || e.exit_code
FROM staging.station_exit AS e
JOIN (
    SELECT station_name, exit_code
    FROM staging.station_exit
    GROUP BY station_name, exit_code
    HAVING COUNT(*) > 1
) AS d
    ON e.station_name = d.station_name AND e.exit_code = d.exit_code;

-- The same location as another exit
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'station_exit', e.raw_id, 'duplicate_location', NULL
FROM staging.station_exit AS e
WHERE EXISTS (
    SELECT 1
    FROM staging.station_exit AS o
    WHERE o.raw_id <> e.raw_id AND ST_Equals(o.geom, e.geom)
);

-- Outside Singapore's land area (detail = distance to the nearest planning area)
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT
    'station_exit',
    e.raw_id,
    'outside_singapore_land',
    ROUND((SELECT MIN(ST_Distance(p.geom, e.geom)) FROM staging.planning_area AS p))::text
        || ' m from the nearest planning area'
FROM staging.station_exit AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM staging.planning_area AS p
    WHERE ST_Intersects(p.geom, e.geom)
);

-- 2. Bus stops

-- Missing or empty geometry
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'bus_stop', raw_id, 'missing_geometry', NULL
FROM staging.bus_stop
WHERE geom IS NULL OR ST_IsEmpty(geom);

-- Invalid geometry
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'bus_stop', raw_id, 'invalid_geometry', ST_IsValidReason(geom)
FROM staging.bus_stop
WHERE geom IS NOT NULL AND NOT ST_IsValid(geom);

-- Missing bus stop number
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'bus_stop', raw_id, 'missing_stop_number', NULL
FROM staging.bus_stop
WHERE bus_stop_num IS NULL OR TRIM(bus_stop_num) = '';

-- The same bus stop number appears more than once
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'bus_stop', b.raw_id, 'duplicate_stop_number', b.bus_stop_num
FROM staging.bus_stop AS b
JOIN (
    SELECT bus_stop_num
    FROM staging.bus_stop
    GROUP BY bus_stop_num
    HAVING COUNT(*) > 1
) AS d
    ON b.bus_stop_num = d.bus_stop_num;

-- The same location as another bus stop
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'bus_stop', b.raw_id, 'duplicate_location', b.bus_stop_num
FROM staging.bus_stop AS b
WHERE EXISTS (
    SELECT 1
    FROM staging.bus_stop AS o
    WHERE o.raw_id <> b.raw_id AND ST_Equals(o.geom, b.geom)
);

-- Outside Singapore's land area (detail = distance to the nearest planning area)
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT
    'bus_stop',
    b.raw_id,
    'outside_singapore_land',
    ROUND((SELECT MIN(ST_Distance(p.geom, b.geom)) FROM staging.planning_area AS p))::text
        || ' m from the nearest planning area'
FROM staging.bus_stop AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM staging.planning_area AS p
    WHERE ST_Intersects(p.geom, b.geom)
);

-- 3. Planning areas

-- Missing or empty geometry
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'planning_area', raw_id, 'missing_geometry', NULL
FROM staging.planning_area
WHERE geom IS NULL OR ST_IsEmpty(geom);

-- Invalid geometry
INSERT INTO staging.qa_issue (table_name, raw_id, check_name, detail)
SELECT 'planning_area', raw_id, 'invalid_geometry', ST_IsValidReason(geom)
FROM staging.planning_area
WHERE geom IS NOT NULL AND NOT ST_IsValid(geom);

-- 4. Report: one row per check, including checks that found nothing

DROP TABLE IF EXISTS staging.qa_report;

CREATE TABLE staging.qa_report AS
SELECT
    c.table_name,
    c.check_name,
    COUNT(i.raw_id) AS issue_count
FROM (VALUES
    ('station_exit', 'missing_geometry'),
    ('station_exit', 'invalid_geometry'),
    ('station_exit', 'missing_station_name'),
    ('station_exit', 'missing_exit_code'),
    ('station_exit', 'duplicate_name_and_code'),
    ('station_exit', 'duplicate_location'),
    ('station_exit', 'outside_singapore_land'),
    ('bus_stop', 'missing_geometry'),
    ('bus_stop', 'invalid_geometry'),
    ('bus_stop', 'missing_stop_number'),
    ('bus_stop', 'duplicate_stop_number'),
    ('bus_stop', 'duplicate_location'),
    ('bus_stop', 'outside_singapore_land'),
    ('planning_area', 'missing_geometry'),
    ('planning_area', 'invalid_geometry')
) AS c (table_name, check_name)
LEFT JOIN staging.qa_issue AS i
    ON i.table_name = c.table_name AND i.check_name = c.check_name
GROUP BY c.table_name, c.check_name;
