-- models/marts/dim_country.sql
-- Purpose: Country dimension table

{{ config(
    materialized='table',
    tags=["dimension"],
    post_hook=[
        "ALTER TABLE {{ this }} ADD CONSTRAINT dim_country_pk PRIMARY KEY (country_key)"
    ]
) }}

SELECT
    ROW_NUMBER() OVER (ORDER BY country_code) AS country_key,
    country_code,
    country_name,
    who_region,
    income_group
FROM (
    SELECT DISTINCT
        country_code,
        country_name,
        who_region,
        income_group
    FROM {{ ref('stg_ghed_expenditure') }}
    WHERE country_code IS NOT NULL
) c