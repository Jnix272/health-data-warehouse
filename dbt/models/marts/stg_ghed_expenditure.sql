-- models/staging/stg_ghed_expenditure.sql
-- Purpose: Standardize raw GHED data

{{ config(
    materialized='view',
    tags=["staging"]
) }}

SELECT
    TRIM(country_name) AS country_name,
    TRIM(country_code) AS country_code,
    TRIM(who_region) AS who_region,
    TRIM(income_group) AS income_group,
    CAST(year AS INT) AS year,

    -- Main health expenditure metrics
    CAST(current_health_expenditure_pct_gdp AS DECIMAL(10,4)) AS current_che_pct_gdp,
    CAST(current_health_expenditure_per_capita_usd AS DECIMAL(10,2)) AS current_che_per_capita_usd,
    CAST(current_health_expenditure_million_ncu AS DECIMAL(15,2)) AS current_che_million_ncu,

    -- Government health expenditure
    CAST(government_health_expenditure_million_ncu AS DECIMAL(15,2)) AS govt_che_million_ncu,
    CAST(government_health_expenditure_pct_gdp AS DECIMAL(10,4)) AS govt_che_pct_gdp,
    CAST(government_health_expenditure_pct_che AS DECIMAL(10,4)) AS govt_che_pct_che,
    CAST(government_health_expenditure_per_capita_usd AS DECIMAL(10,2)) AS govt_che_per_capita_usd,
    CAST(government_expenditure_pct_gdp AS DECIMAL(10,4)) AS govt_exp_pct_gdp,

    -- Private health expenditure
    CAST(private_health_expenditure_million_ncu AS DECIMAL(15,2)) AS private_che_million_ncu,
    CAST(private_health_expenditure_pct_che AS DECIMAL(10,4)) AS private_che_pct_che,
    CAST(private_health_expenditure_per_capita_usd AS DECIMAL(10,2)) AS private_che_per_capita_usd,

    -- Out-of-pocket spending
    CAST(out_of_pocket_spending_pct_che AS DECIMAL(10,4)) AS oop_spending_pct_che,
    CAST(out_of_pocket_spending_per_capita_usd AS DECIMAL(10,2)) AS oop_spending_per_capita_usd,

    -- Voluntary prepayment and external financing
    CAST(voluntary_prepayment_pct_che AS DECIMAL(10,4)) AS voluntary_prepay_pct_che,
    CAST(external_health_expenditure_million_ncu AS DECIMAL(15,2)) AS external_che_million_ncu,
    CAST(external_health_expenditure_pct_che AS DECIMAL(10,4)) AS external_che_pct_che,
    CAST(external_health_expenditure_per_capita_usd AS DECIMAL(10,2)) AS external_che_per_capita_usd,

    -- Domestic health expenditure
    CAST(domestic_health_expenditure_pct_che AS DECIMAL(10,4)) AS domestic_che_pct_che,

    -- Economic context
    CAST(gdp_per_capita_usd AS DECIMAL(12,2)) AS gdp_per_capita_usd,

    -- Metadata
    loaded_at,
    CURRENT_TIMESTAMP AS dbt_loaded_at

FROM {{ source('ghed', 'raw_ghed_expenditure') }}

WHERE country_code IS NOT NULL
  AND year IS NOT NULL
  AND current_health_expenditure_pct_gdp IS NOT NULL
  AND current_health_expenditure_pct_gdp > 0