-- models/marts/dim_year.sql
-- Purpose: Year dimension table

{{ config(
    materialized='table',
    tags=["dimension"],
    post_hook=[
        "ALTER TABLE {{ this }} ADD CONSTRAINT dim_year_pk PRIMARY KEY (year_key)"
    ]
) }}

SELECT
    ROW_NUMBER() OVER (ORDER BY year) AS year_key,
    year,
    CONCAT((year / 10) * 10, 's') AS decade
FROM (
    SELECT DISTINCT
        year
    FROM {{ ref('stg_ghed_expenditure') }}
    WHERE year IS NOT NULL
) y