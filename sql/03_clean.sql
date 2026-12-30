-- 03_clean.sql
-- Builds the clean tables from the staging tables.
-- Every row that is removed or repaired is written to clean.cleaning_log with the reason.
--- The reasons behind the rules are in docs/decisions.md.

CREATE SCHEMA IF NOT EXISTS clean;

-- Cleaning log
DROP TABLE IF EXISTS clean.cleaning_log;

CREATE TABLE clean.cleaning_log (
    table_name text,
    raw_id integer,
    action text,
    reason text
);

-- Planning areas: repair invalid geometries, keep all rows
INSERT INTO clean.cleaning_log (table_name, raw_id, action, reason)
SELECT 'planning_area', raw_id, 'repaired', ST_IsValidReason(geom)
FROM staging.planning_area
WHERE NOT ST_IsValid(geom);

DROP TABLE IF EXISTS clean.planning_area;

CREATE TABLE clean.planning_area AS
SELECT
    raw_id,
    planning_area_name,
    planning_area_code,
    region_name,
    region_code,
    CASE 
        WHEN ST_IsValid(geom) THEN geom
        ELSE ST_MakeValid(geom)
    END::geometry(MultiPolygon,3414) AS geom
FROM staging.planning_area;

ALTER TABLE clean.planning_area ADD PRIMARY KEY (raw_id);
CREATE INDEX planning_area_geom_gix ON clean.planning_area USING GIST (geom);
ANALYZE clean.planning_area;

-- Bus stops: remove stops outside Singapore land
INSERT INTO clean.cleaning_log (table_name, raw_id, action, reason)
SELECT 'bus_stop',
       b.raw_id,
       'removed',
       'outside Singapore land, '
       || ROUND((SELECT MIN(ST_Distance(p.geom, b.geom))
                 FROM clean.planning_area AS p))::text
       || ' m from the nearest planning area'
FROM staging.bus_stop AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM clean.planning_area AS p
    WHERE ST_Intersects(p.geom, b.geom)
);

DROP TABLE IF EXISTS clean.bus_stop;

CREATE TABLE clean.bus_stop AS
SELECT
    b.raw_id,
    b.bus_stop_num,
    b.geom_4326,
    b.geom
FROM staging.bus_stop AS b
WHERE EXISTS (
    SELECT 1
    FROM clean.planning_area AS p
    WHERE ST_Intersects(p.geom, b.geom)
);

ALTER TABLE clean.bus_stop ADD PRIMARY KEY (raw_id);
CREATE INDEX bus_stop_geom_gix ON clean.bus_stop USING GIST (geom);
ANALYZE clean.bus_stop;