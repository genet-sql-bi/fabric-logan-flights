# Logan Airport Flight Performance — Microsoft Fabric End-to-End Project

🚧 **In progress**

An end-to-end analytics build in Microsoft Fabric using Boston Logan (BOS) flight data:
ingestion, lakehouse medallion layers, Spark notebooks, pipelines, a Direct Lake
semantic model and Power BI reporting.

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
- **Silver:** Logan flights cleaned and typed (`flights_silver`)
- **Gold:** star schema (`fact_flights`, `fact_work_orders`, `dim_date`, `dim_carrier`, `dim_asset`)

## Repository structure
- `sql/`: Spark SQL, Snowflake SQL and DAX measures
- `notebooks/`: Fabric notebooks
- `fabric/`: Fabric Git integration folder
- `screenshots/`: pipeline runs, lineage and report pages
- `docs/build-log.md`: issues hit and how I solved them
- `data/synthetic/`: synthetic source files

Raw BTS files are not stored in this repo because of their size. Download them from the BTS link above.

## Author
Genet Tesfamichael: SQL & Power BI Developer, DP-600 certified