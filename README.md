# Velo Data Warehouse

A data warehouse for bike-share rides, built with PySpark and Delta Lake. Notebooks extract data from the operational `velodb` PostgreSQL database, add historical weather from [Open-Meteo](https://open-meteo.com/), and build a star schema saved as Delta and Parquet files for reporting in Power BI.

## Star schema

The fact table holds one row per ride.

| Table | Contents | Built by |
| --- | --- | --- |
| Date dimension | Calendar days from 2019 through 2023 | `S1_01_DIM_DATE.ipynb` |
| Vehicle dimension | Bike types | `S1_01_DIM_VEHICLE.ipynb` |
| Weather dimension | Weather categories from `weather.csv`; also fetches the hourly weather data | `S1_01_DIM_WEATHER.ipynb` |
| Station dimension | Station number, address, district and GPS coordinates | `S2_01_DIM_STATION.ipynb` |
| User dimension | User address history (slowly changing dimension, type 2) | `S2_01_DIM_USER.ipynb`, `S2_02_DIM_USER1.ipynb` |
| Rides fact | Keys to the dimensions, ride distance and duration | `ridesFactTable.ipynb` |

### Ride measures and weather labels

- **Distance** is the straight-line (haversine) distance in km between the start and end points.
- **Duration** is the time between start and end, in minutes.
- **Weather** is matched on the start station's postcode and the hour the ride started:

| Label | Condition |
| --- | --- |
| Unpleasant | Any precipitation |
| Pleasant | Dry and above 15 °C |
| Neutral | Dry and below 15 °C |

Rides that match no label in the weather dimension get the key `3`.

## Repository layout

All code is in `main/`.

| Path | Purpose |
| --- | --- |
| `ConnectionConfig.py` | Local Spark, Hadoop and Java paths, and Spark session setup |
| `config.ini` | Database connection profiles |
| `S1_*.ipynb`, `S2_*.ipynb` | Dimension notebooks |
| `ridesFactTable.ipynb` | Fact table notebook |
| `mongoDb.ipynb` | Exports rides as nested JSON documents for MongoDB |
| `neo4j.ipynb` | Exports a sample of rides as JSON for Neo4j (`neo4j_rides_output.json`) |
| `factRides.ipynb`, `OLD_DIM_USER.ipynb` | Earlier versions, kept for reference |
| `dbScript/databaseScript.sql` | Draft PostgreSQL DDL for the star schema (column names differ from the notebook output) |
| `veloscripts/conversions_SQL_SERVER.sql` | Scripts used to move the Velo data from SQL Server to PostgreSQL |
| `weather.csv` | Weather categories |
| `weather_data.csv` | Hourly temperature and precipitation per postcode |
| `spark-warehouse/` | Generated Delta and Parquet tables |

## Setup

### Requirements

- Python 3
- Java 17
- Apache Spark 3.5.2 and Hadoop
- PostgreSQL with the `velodb` database loaded (the configuration expects `localhost:5433`). The database itself is not included in this repository.

### Install

```bash
pip install -r main/requirements.txt
pip install jupyter openmeteo-requests requests-cache retry-requests
```

### Configure

1. In `main/ConnectionConfig.py`, set `spark_home`, `hadoop_home` and `java_home` to your own installation paths.
2. In `main/config.ini`, set the database URL, username and password in the `default` profile.

## Run

Start Jupyter from `main/`, because the notebooks use relative paths:

```bash
cd main
jupyter notebook
```

Run the notebooks in this order:

1. `S1_01_DIM_DATE.ipynb`
2. `S1_01_DIM_VEHICLE.ipynb`
3. `S1_01_DIM_WEATHER.ipynb`
4. `S2_01_DIM_STATION.ipynb`
5. `S2_01_DIM_USER.ipynb` (first load of the user dimension)
6. `S2_02_DIM_USER1.ipynb` (applies user changes; rerun this one for later updates)
7. `ridesFactTable.ipynb`

Rerunning `S2_01_DIM_USER.ipynb` overwrites the user history.
