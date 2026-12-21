# Data sources

All files in `data/raw/` are kept exactly as downloaded and are never edited.
The SHA256 hash lets anyone check that a file is unchanged.

- Provider: Land Transport Authority (LTA), published on data.gov.sg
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

## Attribution

Contains information from LTA MRT Station Exit (GEOJSON) and LTA Bus Stop accessed on 21 December 2026 from data.gov.sg which is made available under the terms of the Singapore Open Data Licence version 1.0 https://data.gov.sg/open-data-licence

This project is independent and is not endorsed by any Singapore Government agency.

## Notes

- The dataset pages give no description for any attribute.
- The bus stop layer has no stop name attribute, so duplicates are checked by stop number.
- Checked in QGIS on 2026-12-21: both files are points in EPSG:4326 (WGS 84, degrees).
- Feature counts: 624 station exits and 5,205 bus stops.
- LRT exits are included: 72 exits have a station name containing "LRT".
- The bus stop layer reaches further north (latitude 1.496) than the exit layer (1.449). Points outside Singapore will be checked in the quality checks.
- The dataset pages list BUS_STOP_NUM and FMEL_UPD_D as numeric, but the files store them as text. BUS_STOP_NUM stays text so leading zeros are kept.