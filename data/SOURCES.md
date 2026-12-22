# Data sources

All files in `data/raw/` are kept exactly as downloaded and are never edited.
The SHA256 hash lets anyone check that a file is unchanged.

- Providers: Land Transport Authority (LTA) and Urban Redevelopment Authority (URA), published on data.gov.sg
- Licence: Singapore Open Data Licence version 1.0 (https://data.gov.sg/open-data-licence)
- Downloaded on: 2026-12-21

## MRT station exits

- Dataset: LTA MRT Station Exit (GEOJSON)
- Page: https://data.gov.sg/datasets/d_b39d3a0871985372d7e1637193335da5/view
- Last updated on data.gov.sg: 2026-10-18 (updated every 6 months)
- File: `data/raw/LTAMRTStationExit.geojson`
- Size: 216,658 bytes
- SHA256: `D40CE16FC6998669B5E94F1BE11F6ACABF4109DF9246CA2BE051BB4AAE8C62FA`
- Attributes (type as read by QGIS): OBJECTID (integer), STATION_NA, EXIT_CODE, INC_CRC, FMEL_UPD_D (all text)

## Bus stops

- Dataset: LTA Bus Stop
- Page: https://data.gov.sg/datasets/d_3f172c6feb3f4f92a2f47d93eed2908a/view
- Last updated on data.gov.sg: 2026-10-04 (updated quarterly)
- File: `data/raw/LTABusStop.geojson`
- Size: 1,886,647 bytes
- SHA256: `EA16DB2E53038B2B3352B57CB008E484C253091367B45BC3564B6CC3FE8D491B`
- Attributes (type as read by QGIS): OBJECTID_1, UNIQUE_ID (integer), BUS_STOP_NUM, BUS_ROOF_NUM, INC_CRC, FMEL_UPD_D (all text)

## Planning area boundaries

- Dataset: Master Plan 2019 Planning Area Boundary (No Sea), by URA
- Page: https://data.gov.sg/datasets/d_4765db0e87b9c86336792efe8a1f7a66/view
- Data from: December 2019. Last updated: 2019-12-23. Last loaded on data.gov.sg: 2025-12-05
- Downloaded on: 2026-12-22
- File: `data/raw/MasterPlan2019PlanningAreaBoundaryNoSea.geojson`
- Size: 2,092,229 bytes
- SHA256: `F23856251B467089F788D0FFF72EF5A38E753F21AA69B4352401D7ED50D380CC`
- Attributes listed on the page: OBJECTID, PLN_AREA_N, PLN_AREA_C, CA_IND, REGION_N, REGION_C, INC_CRC, FMEL_UPD_D, SHAPE.AREA, SHAPE.LEN
- Used to check which points fall on Singapore's land area. The polygons are indicative boundaries from the 2019 Master Plan.

## Attribution

Contains information from LTA MRT Station Exit (GEOJSON) and LTA Bus Stop accessed on 21 December 2026, and Master Plan 2019 Planning Area Boundary (No Sea) accessed on 22 December 2026, from data.gov.sg which is made available under the terms of the Singapore Open Data Licence version 1.0 https://data.gov.sg/open-data-licence

This project is independent and is not endorsed by any Singapore Government agency.

## Notes

- The dataset pages give no description for any attribute.
- The bus stop layer has no stop name attribute, so duplicates are checked by stop number.
- Checked in QGIS on 2026-12-21: both files are points in EPSG:4326 (WGS 84, degrees).
- Feature counts: 624 station exits and 5,205 bus stops.
- LRT exits are included: 72 exits have a station name containing "LRT".
- The bus stop layer reaches further north (latitude 1.496) than the exit layer (1.449). Points outside Singapore will be checked in the quality checks.
- The dataset pages list BUS_STOP_NUM and FMEL_UPD_D as numeric, but the files store them as text. BUS_STOP_NUM stays text so leading zeros are kept.
- The preview map on the bus stop dataset page (checked on 2026-12-22) shows some stops north of the Johor Strait, in Johor Bahru. They will be counted in the quality checks.
- The planning area layer reaches latitude 1.4708 at its northern edge, while the bus stop layer reaches 1.4967, so at least one bus stop lies north of Singapore's land area.
- The planning area file mixes Polygon and MultiPolygon features. It was promoted to MultiPolygon in QGIS (Promote to multipart) before loading. Feature count (55), extent and fields were checked and stayed the same.