-- 01_load.sql
-- Builds the staging tables from the raw tables.
-- The raw tables (raw.station_exit, raw.bus_stop) hold the GeoJSON files from data/raw
-- exactly as loaded, in EPSG:4326.
-- Staging keeps the original geometry and adds a projected geometry in EPSG:3414 (metres).

-- Station exits
DROP TABLE IF EXISTS staging.station_exit;

CREATE TABLE staging.station_exit AS
SELECT
    id AS raw_id,
    objectid,
    station_na AS station_name,
    exit_code,
    inc_crc,
    fmel_upd_d,
    geom AS geom_4326,
    ST_Transform(geom, 3414)::geometry(Point, 3414) AS geom
FROM raw.station_exit;

ALTER TABLE staging.station_exit ADD PRIMARY KEY (raw_id);
CREATE INDEX station_exit_geom_gix ON staging.station_exit USING GIST (geom);
ANALYZE staging.station_exit;

-- Bus stops
DROP TABLE IF EXISTS staging.bus_stop;

CREATE TABLE staging.bus_stop AS
SELECT
    id AS raw_id,
    objectid_1,
    bus_stop_num,
    bus_roof_num,
    unique_id,
    inc_crc,
    fmel_upd_d,
    geom AS geom_4326,
    ST_Transform(geom, 3414)::geometry(Point, 3414) AS geom
FROM raw.bus_stop;

ALTER TABLE staging.bus_stop ADD PRIMARY KEY (raw_id);
CREATE INDEX bus_stop_geom_gix ON staging.bus_stop USING GIST (geom);
ANALYZE staging.bus_stop;

-- Planning areas (land only, used to check points outside Singapore)
DROP TABLE IF EXISTS staging.planning_area;

CREATE TABLE staging.planning_area AS
SELECT
    id AS raw_id,
    objectid,
    pln_area_n AS planning_area_name,
    pln_area_c AS planning_area_code,
    ca_ind,
    region_n AS region_name,
    region_c AS region_code,
    inc_crc,
    fmel_upd_d,
    "shape.area" AS shape_area,
    "shape.len" AS shape_len,
    geom AS geom_4326,
    ST_Transform(geom, 3414)::geometry(MultiPolygon, 3414) AS geom
FROM raw.planning_area;

ALTER TABLE staging.planning_area ADD PRIMARY KEY (raw_id);
CREATE INDEX planning_area_geom_gix ON staging.planning_area USING GIST (geom);
ANALYZE staging.planning_area;