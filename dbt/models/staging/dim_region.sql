-- models/marts/dim_region.sql
-- Purpose: Region and income group dimension table

{{ config(
    materialized='table',
    tags=["dimension"],
    post_hook=[
        "ALTER TABLE {{ this }} ADD CONSTRAINT dim_region_pk PRIMARY KEY (region_key)"
    ]
) }}

SELECT
    ROW_NUMBER() OVER (ORDER BY who_region, income_group) AS region_key,
    who_region,
    income_group
FROM (
    SELECT DISTINCT
        who_region,
        income_group
    FROM {{ ref('stg_ghed_expenditure') }}
    WHERE who_region IS NOT NULL
) r