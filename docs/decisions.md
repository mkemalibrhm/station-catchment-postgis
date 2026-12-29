# Cleaning decisions

## Duplicate station exits

The quality check found 17 exit rows in 8 groups that share the same station name and exit code. Each group was checked in QGIS with a 50 m buffer, and the distances were measured in PostGIS with ST_Distance.

- Seven pairs are 3 to 44 m apart. Each pair is treated as one exit recorded twice. The row with the lower raw_id is kept, and the other row is removed when the clean table is built: 243, 364, 380, 442, 448, 535, 536.
- Three rows are 249 m or more from their twin and are kept as separate exits: Bukit Panjang 113 (near Junction 10, across the flyover from 253), and both HarbourFront Exit A rows (284 inside VivoCity, 324 at the station building).
- Every close pair is under 44 m and every far pair is over 249 m, so any threshold in that gap gives the same result. A 50 m threshold is used.

HarbourFront row 284 is 19 m from Exit C (419) and may be the same exit with a wrong code. It is kept because the codes differ. It does not change the station total, because each bus stop is counted once per station.