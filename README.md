# Logan Airport Flight Performance — Microsoft Fabric End-to-End Project

🚧 **In progress**

An end-to-end analytics build in Microsoft Fabric using Boston Logan (BOS) flight data:
ingestion, lakehouse medallion layers, Spark notebooks, pipelines, a Direct Lake
semantic model and Power BI reporting.

## Progress
| Stage | Status | Details |
|---|---|---|
| Bronze | ✅ Done | Jan 2025 BTS file (17 columns, 539,747 US flights) in `Files/bronze/ontime` |
| Silver | ✅ Done | `nb_silver` (PySpark) → `flights_silver`: 21,246 Logan flights, quality-checked |
| Gold | ✅ Done | `nb_gold` (Spark SQL) → star schema: `fact_flights`, `dim_date`, `dim_carrier` |
| Semantic model | ✅ Done | `sm_logan` (Direct Lake), relationships + 7 DAX measures |
| Power BI report | ⏳ Next | On-time performance by carrier, date and route |
| Pipeline | ⏳ Planned | Copy activity + notebook orchestration |
| Snowflake / Dataverse | ⏳ Planned | Mirroring and Link to Microsoft Fabric |
| Governance | ⏳ Planned | Git integration, deployment pipeline, RLS |

## Data sources
| Source system | Data | Type | Ingestion method |
|---|---|---|---|
| Flat files | [BTS Airline On-Time Performance](https://www.transtats.bts.gov/Tables.asp?QO_VQ=EFD) | Real, public | Pipeline + notebooks |
| Snowflake | Facility work orders | Synthetic | Fabric mirroring |
| Dataverse | Terminal assets | Synthetic | Link to Microsoft Fabric |

> Facilities data is synthetic and created for this project. It is not real Massport or airport data.

## Tech stack
Microsoft Fabric · OneLake · Lakehouse · Data Pipelines · PySpark · Spark SQL ·
Snowflake · Dataverse · Direct Lake · Power BI · DAX · Git integration · Deployment pipelines

## Architecture
_Lineage diagram coming soon_

## Medallion layers
- **Bronze:** raw BTS CSV files in OneLake
- **Silver:** Logan flights cleaned and typed (`flights_silver`). Filtered to BOS, FL_DATE text
  converted to a real date, plus Direction, OtherAirport, DelayMinutes and IsLate15
- **Gold:** star schema
  - `fact_flights`: one row per Logan flight
  - `dim_date`: full 2025 calendar (DateKey yyyymmdd)
  - `dim_carrier`: airline codes (names to be added from the BTS lookup)

## Data quality (Jan 2025)
- 21,246 Logan flights from 539,747 US flights
- 0 missing dates; departures and arrivals balanced (10,624 / 10,622)
- Star schema anti-join checks: 0 orphan dates, 0 orphan carriers
- **Issue found and fixed:** cancelled flights have no delay value, so they were counted as on-time.
  On-time % now uses operated flights only (excluding cancelled and diverted), in both SQL and DAX:
  Departures 84.7%, Arrivals 83.4%

## Semantic model
- Direct Lake on SQL, built on the Gold tables only (Silver excluded)
- One-to-many, single-direction relationships; keys hidden from report users
- `_Measures` table holding the DAX measures: see [`sql/measures.dax`](sql/measures.dax)

## Repository structure
- `sql/`: Gold star schema SQL and DAX measures
- `notebooks/`: Fabric notebooks
- `fabric/`: Fabric Git integration folder
- `screenshots/`: pipeline runs, lineage and report pages
- `docs/build-log.md`: issues hit and how I solved them
- `data/synthetic/`: synthetic source files

Raw BTS files are not stored in this repo because of their size. Download them from the BTS link above.

## Author
Genet Tesfamichael: SQL & Power BI Developer, DP-600 certified
