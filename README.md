# Global Health Expenditure Data Warehouse and Data Mining Project

## Project Overview

This project builds a complete data warehouse and analysis pipeline using the **Global Health Expenditure Database (GHED)** dataset. The goal is to transform raw health expenditure data into a clean dimensional warehouse that can support reporting, dashboarding, and data mining.

The project demonstrates a full data analytics workflow:

```text
CSV Dataset → Python ETL → PostgreSQL Raw Table → dbt Models → Data Warehouse → Power BI / Weka Analysis
```

## Business Problem

Healthcare spending varies across countries, regions, income groups, and years. This project analyzes health expenditure patterns to answer questions such as:

- Which countries spend the most on health as a percentage of GDP?
- How does health spending differ by income group and WHO region?
- What is the relationship between GDP per capita and health expenditure per capita?
- Which countries rely more on government, private, out-of-pocket, or external health financing?
- Can data mining models classify or group countries based on health expenditure patterns?

## Dataset

**Dataset Name:** GHED Cleaned Selected Dataset  
**File Used:** `GHED_cleaned_selected.csv`  
**Rows Loaded:** 4,612  
**Columns Loaded:** 25  

The selected dataset includes country, region, income group, year, and health expenditure metrics such as:

- Current health expenditure as % of GDP
- Current health expenditure per capita
- Government health expenditure
- Private health expenditure
- Out-of-pocket spending
- External health expenditure
- GDP per capita

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Load CSV data into PostgreSQL |
| pandas | Read and clean CSV data |
| psycopg2 | Connect Python to PostgreSQL |
| PostgreSQL | Store raw data and warehouse tables |
| dbt | Build staging, dimension, and fact models |
| Power BI | Create dashboards and visual reports |
| Weka | Perform data mining and machine learning analysis |
| GitHub | Version control and project showcase |

## Project Folder Structure

```text
my_ghed_warehouse/
├── dbt/
│   ├── models/
│   │   ├── staging/
│   │   │   ├── sources.yml
│   │   │   └── stg_ghed_expenditure.sql
│   │   └── marts/
│   │       ├── dim_country.sql
│   │       ├── dim_year.sql
│   │       ├── dim_region.sql
│   │       └── fct_health_expenditure.sql
│   ├── tests/
│   ├── dbt_project.yml
│   └── profiles.yml
│
├── python_scripts/
│   └── load_data.py
│
└── GHED_cleaned_selected.csv
```

## Data Pipeline Architecture

```text
1. Extract
   GHED_cleaned_selected.csv is loaded using Python.

2. Load
   Python loads the CSV into PostgreSQL:
   rawdata.raw_ghed_expenditure

3. Transform
   dbt transforms raw data into:
   - staging model
   - dimension tables
   - fact table

4. Analyze
   Power BI is used for dashboards.
   Weka is used for data mining models.

5. Report
   Final findings are documented with screenshots, visuals, and analysis.
```

## PostgreSQL Raw Table

The Python script loads the CSV into the following raw table:

```text
rawdata.raw_ghed_expenditure
```

This raw table stores the original cleaned GHED dataset before dbt transformations.

## Python ETL Script

The file `python_scripts/load_data.py` performs the following steps:

1. Connects to PostgreSQL
2. Creates the `rawdata` schema
3. Creates the `raw_ghed_expenditure` table
4. Reads `GHED_cleaned_selected.csv`
5. Cleans missing values
6. Inserts 4,612 rows into PostgreSQL

Run the script:

```powershell
python python_scripts/load_data.py
```

Expected output:

```text
Connected to ghed_warehouse at localhost:5432
Table created successfully.
Loaded CSV rows: 4612
Loaded CSV columns: 25
Inserted 4612 rows into rawdata.raw_ghed_expenditure
Done.
```

## dbt Project

dbt is used to transform raw data into a dimensional warehouse.

### dbt Models

| Model | Type | Description |
|---|---|---|
| `stg_ghed_expenditure` | Staging View | Cleans and standardizes raw GHED data |
| `dim_country` | Dimension Table | Stores country, country code, region, and income group |
| `dim_year` | Dimension Table | Stores year and decade |
| `dim_region` | Dimension Table | Stores WHO region and income group combinations |
| `fct_health_expenditure` | Fact Table | Stores health expenditure metrics by country and year |

## dbt Commands

Run dbt from the `dbt` folder:

```powershell
cd "C:\Users\jemon\OneDrive\Desktop\Project python_data\health\dbt"
```

Check connection:

```powershell
dbt debug
```

Run staging model:

```powershell
dbt run --select stg_ghed_expenditure
```

Run all dbt models:

```powershell
dbt run
```

Run tests:

```powershell
dbt test
```

Generate dbt documentation:

```powershell
dbt docs generate
dbt docs serve
```

## Data Warehouse Design

The warehouse uses a star schema design.

```text
                dim_country
                    |
                    |
dim_region ---- fct_health_expenditure ---- dim_year
```

### Dimension Tables

#### `dim_country`

Stores country-level descriptive information.

| Column | Description |
|---|---|
| `country_key` | Surrogate key |
| `country_code` | Country code |
| `country_name` | Country name |
| `who_region` | WHO region |
| `income_group` | Country income group |

#### `dim_year`

Stores year information.

| Column | Description |
|---|---|
| `year_key` | Surrogate key |
| `year` | Calendar year |
| `decade` | Decade group |

#### `dim_region`

Stores WHO region and income group combinations.

| Column | Description |
|---|---|
| `region_key` | Surrogate key |
| `who_region` | WHO region |
| `income_group` | Income group |

### Fact Table

#### `fct_health_expenditure`

Stores numeric health expenditure measurements.

| Column | Description |
|---|---|
| `health_expenditure_key` | Fact table surrogate key |
| `country_key` | Foreign key to `dim_country` |
| `year_key` | Foreign key to `dim_year` |
| `region_key` | Foreign key to `dim_region` |
| `current_che_pct_gdp` | Current health expenditure as % of GDP |
| `current_che_per_capita_usd` | Current health expenditure per capita |
| `govt_che_pct_gdp` | Government health expenditure as % of GDP |
| `private_che_pct_che` | Private health expenditure as % of CHE |
| `oop_spending_pct_che` | Out-of-pocket spending as % of CHE |
| `external_che_pct_che` | External health expenditure as % of CHE |
| `gdp_per_capita_usd` | GDP per capita in USD |

## dbt Run Results

The dbt pipeline successfully created:

```text
stg_ghed_expenditure: 4,612 records
dim_country: 195 records
dim_region: 19 records
dim_year: 25 records
fct_health_expenditure: 4,612 records
```

## Data Quality Checks

Recommended checks:

```sql
SELECT COUNT(*) FROM rawdata.raw_ghed_expenditure;

SELECT COUNT(*) FROM public_marts.stg_ghed_expenditure;

SELECT COUNT(*) FROM public_staging.dim_country;

SELECT COUNT(*) FROM public_staging.dim_year;

SELECT COUNT(*) FROM public_staging.dim_region;

SELECT COUNT(*) FROM public_staging.fct_health_expenditure;
```

Check for null keys:

```sql
SELECT COUNT(*)
FROM public_staging.fct_health_expenditure
WHERE country_key IS NULL
   OR year_key IS NULL
   OR region_key IS NULL;
```

Check duplicate country records:

```sql
SELECT country_code, COUNT(*)
FROM public_staging.dim_country
GROUP BY country_code
HAVING COUNT(*) > 1;
```

## Power BI Reporting

Power BI is used to create visual reports from the warehouse tables.

Recommended dashboard pages:

### Page 1: Global Health Spending Overview

Visuals:

- Total countries
- Total years
- Average health expenditure as % of GDP
- Health expenditure trend by year
- Health expenditure by WHO region

### Page 2: Country Comparison

Visuals:

- Country slicer
- Year slicer
- Current health expenditure per capita
- GDP per capita vs health expenditure
- Government vs private spending

### Page 3: Regional and Income Group Analysis

Visuals:

- Average spending by WHO region
- Average spending by income group
- Out-of-pocket spending by region
- External health expenditure by income group

### Page 4: Data Mining Results

Visuals:

- Weka classification accuracy
- Confusion matrix screenshot
- Cluster group summary
- Feature importance or model comparison

## Data Mining with Weka

Weka is used for the data mining part of the project.

### Recommended Data Mining Tasks

| Task | Purpose |
|---|---|
| Classification | Predict country income group |
| Clustering | Group countries with similar spending patterns |
| Regression | Predict health expenditure per capita |
| Correlation | Analyze relationships between GDP and health expenditure |

### Recommended Weka Target Variable

```text
income_group
```

### Recommended Features

```text
current_che_pct_gdp
current_che_per_capita_usd
govt_che_pct_gdp
private_che_pct_che
oop_spending_pct_che
external_che_pct_che
gdp_per_capita_usd
year
```

### Suggested Weka Algorithms

- J48 Decision Tree
- Random Forest
- Naive Bayes
- Logistic Regression
- k-Means Clustering
- Linear Regression

## Key Insights to Explore

Possible findings to include in the final report:

- Higher income countries often have higher health expenditure per capita.
- Out-of-pocket spending may be higher in some lower-income countries.
- Government spending share differs strongly across regions.
- GDP per capita may have a positive relationship with health expenditure per capita.
- Countries can be clustered into groups based on spending patterns.

## Course Project Requirements Alignment

This project supports the major course project requirements:

| Requirement | Project Component |
|---|---|
| Title and Introduction | README and final report |
| Database Design | PostgreSQL warehouse and dbt star schema |
| ETL Process | Python CSV loading and dbt transformations |
| Analysis / Reporting | Power BI and Weka |
| Data Mining Models | Classification, clustering, regression, or correlation |
| Screenshots | Include PostgreSQL, dbt, Power BI, and Weka screenshots |
| Conclusion | Summarize findings and future work |
| References | Include GHED, PostgreSQL, dbt, Power BI, Weka, and course references |

## How to Run the Project

### 1. Create PostgreSQL Database

```sql
CREATE DATABASE ghed_warehouse;
```

### 2. Activate Python Virtual Environment

```powershell
cd "C:\Users\jemon\OneDrive\Desktop\Project python_data\health"
.\venv\Scripts\Activate.ps1
```

### 3. Install Required Python Packages

```powershell
pip install pandas psycopg2-binary python-dotenv dbt-core dbt-postgres
```

### 4. Load CSV into PostgreSQL

```powershell
python python_scripts/load_data.py
```

### 5. Run dbt

```powershell
cd dbt
dbt debug
dbt run
dbt test
```

### 6. Connect Power BI

Connect Power BI to the PostgreSQL database:

```text
Database: ghed_warehouse
Tables:
- public_staging.dim_country
- public_staging.dim_year
- public_staging.dim_region
- public_staging.fct_health_expenditure
```

### 7. Run Weka Analysis

Export a CSV from the warehouse or use the cleaned selected CSV. Open it in Weka and run classification, clustering, regression, or correlation analysis.

## Future Improvements

Possible future improvements:

- Add more years of health expenditure data
- Add population and life expectancy indicators
- Add forecasting models for future health spending
- Add dbt tests for relationships between fact and dimension tables
- Add a full Power BI dashboard with published screenshots
- Add Weka model result files and comparison tables
- Add automated orchestration using Airflow

## References

- World Health Organization Global Health Expenditure Database
- PostgreSQL Documentation
- dbt Documentation
- Microsoft Power BI Documentation
- Weka Documentation
- Course project instructions and template
#   h e a l t h - d a t a - w a r e h o u s e  
 