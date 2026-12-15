# Build log

## Dec 14 – Silver layer
- Loaded Jan 2025 BTS file (17 columns, 539,747 US flights) into Files/bronze/ontime.
- nb_silver: filtered to BOS, converted FL_DATE text to a real date, added Direction,
  OtherAirport, DelayMinutes, IsLate15 → flights_silver (21,246 Logan flights).
- Quality check: 0 missing dates, departures/arrivals balanced (10,624 / 10,622).
- Issue found: cancelled flights were counted as on-time (no delay value).
  Fixed on-time % to use operated flights only → Departures 84.7%, Arrivals 83.4%.

## Dec 14 – Gold layer
- nb_gold (Spark SQL): dim_date (365 days, 2025), dim_carrier (12 codes; names pending
  BTS lookup, site was down), fact_flights (21,246 rows).
- Star schema checks with LEFT ANTI JOIN: 0 orphan dates, 0 orphan carriers.


## Dec 14 – Semantic model
- sm_logan (Direct Lake on SQL) on fact_flights, dim_date, dim_carrier (flights_silver excluded).
- Relationships 1:* single direction; keys hidden; dim_date marked as date table.
- _Measures calculated table ({ BLANK() }) holding 7 measures.
- SQL analytics endpoint needed a refresh before new Gold tables appeared.