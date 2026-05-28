-- models/marts/fct_health_expenditure.sql
-- Purpose: Fact table for GHED health expenditure metrics

{{ config(
    materialized='table',
    tags=["fact"],
    post_hook=[
        "ALTER TABLE {{ this }} ADD CONSTRAINT pk_fct_health_expenditure PRIMARY KEY (health_expenditure_key)",
        "ALTER TABLE {{ this }} ADD CONSTRAINT fk_fact_country FOREIGN KEY (country_key) REFERENCES {{ ref('dim_country') }}(country_key)",
        "ALTER TABLE {{ this }} ADD CONSTRAINT fk_fact_year FOREIGN KEY (year_key) REFERENCES {{ ref('dim_year') }}(year_key)",
        "ALTER TABLE {{ this }} ADD CONSTRAINT fk_fact_region FOREIGN KEY (region_key) REFERENCES {{ ref('dim_region') }}(region_key)"
    ]
) }}
SELECT
    ROW_NUMBER() OVER (
        ORDER BY c.country_key, y.year_key
    ) AS health_expenditure_key,

    c.country_key,
    y.year_key,
    r.region_key,

    s.current_che_pct_gdp,
    s.current_che_per_capita_usd,
    s.current_che_million_ncu,

    s.govt_che_million_ncu,
    s.govt_che_pct_gdp,
    s.govt_che_pct_che,
    s.govt_che_per_capita_usd,
    s.govt_exp_pct_gdp,

    s.private_che_million_ncu,
    s.private_che_pct_che,
    s.private_che_per_capita_usd,

    s.oop_spending_pct_che,
    s.oop_spending_per_capita_usd,

    s.voluntary_prepay_pct_che,

    s.external_che_million_ncu,
    s.external_che_pct_che,
    s.external_che_per_capita_usd,

    s.domestic_che_pct_che,

    s.gdp_per_capita_usd,

    s.dbt_loaded_at

FROM {{ ref('stg_ghed_expenditure') }} s

JOIN {{ ref('dim_country') }} c
    ON s.country_code = c.country_code

JOIN {{ ref('dim_year') }} y
    ON s.year = y.year

JOIN {{ ref('dim_region') }} r
    ON s.who_region = r.who_region
   AND s.income_group = r.income_group



ALTER TABLE public_staging.fct_health_expenditure
ADD CONSTRAINT dim_country_pk
FOREIGN KEY (country_key)
REFERENCES public_staging.dim_country(country_key);

ALTER TABLE public_staging.fct_health_expenditure
ADD CONSTRAINT dim_year_pk
FOREIGN KEY (year_key)
REFERENCES public_staging.dim_year(year_key);

ALTER TABLE public_staging.fct_health_expenditure
ADD CONSTRAINT dim_region_pk
FOREIGN KEY (region_key)
REFERENCES public_staging.dim_region(region_key);