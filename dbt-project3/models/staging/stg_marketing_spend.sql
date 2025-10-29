-- stg_raw_marketing_spend.sql
-- Staging model to clean, flatten, and deduplicate marketing spend data

{{ config(
    materialized='incremental',
    unique_key='spend_id',
    on_schema_change='append_new_columns'
) }}

WITH source AS (
    SELECT *
    FROM {{ source('raw', 'raw_marketing_spend') }}
    WHERE spend_id IS NOT NULL
),

unnested AS (
    SELECT
        spend_id,
        LOWER(TRIM(channel)) AS channel,
        LOWER(TRIM(campaign_name)) AS campaign_name,
        LOWER(TRIM(campaign_source)) AS campaign_source,
        LOWER(TRIM(campaign_medium)) AS campaign_medium,

        SAFE_CAST(spend_amount AS NUMERIC) AS spend_amount,
        SAFE_CAST(clicks AS INT64) AS clicks,
        SAFE_CAST(impressions AS INT64) AS impressions,
        spend_date,

        -- Campaign creative
        LOWER(TRIM(campaign_details.creative.ad_copy))   AS ad_copy,
        LOWER(TRIM(campaign_details.creative.ad_size))   AS ad_size,
        LOWER(TRIM(campaign_details.creative.ad_format)) AS ad_format,
        LOWER(TRIM(campaign_details.creative.ad_type))   AS ad_type,

        -- Campaign audience
        loc AS target_location,
        gen AS target_gender,
        age AS target_age_range,
        kw AS targeting_keyword
    FROM source,
    UNNEST(campaign_details.audience.demographics.locations) AS loc,
    UNNEST(campaign_details.audience.demographics.genders) AS gen,
    UNNEST(campaign_details.audience.demographics.age_ranges) AS age,
    UNNEST(campaign_details.audience.targeting) AS kw
)

SELECT
    spend_id,
    channel,
    campaign_name,
    campaign_source,
    campaign_medium,
    spend_amount,
    clicks,
    impressions,
    spend_date,
    ad_copy,
    ad_size,
    ad_format,
    ad_type,
    target_location,
    target_gender,
    target_age_range,
    targeting_keyword
FROM unnested
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY spend_id, target_location, target_gender, target_age_range, targeting_keyword
    ORDER BY spend_date DESC
) = 1
