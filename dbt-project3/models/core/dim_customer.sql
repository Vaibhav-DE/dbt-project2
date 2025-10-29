-- dim_customer.sql
-- Dimension table for customers
{{ config(
    materialized='incremental',
    unique_key='customer_id',
    on_schema_change='append_new_columns'
) }}

SELECT
    customer_id,
    first_name,
    last_name,
    valid_phones,
    cleaned_number,
    emails,
    gender,
    age_range,
    timezone,
    region,
    city_tier,
    zip,
    country,
    state,
    city,
    street,
    signup_ts,
    marketing_channels,
    unsubscribed_channels,
    marketing_frequency,
    marketing_interests,
    preferred_channel,
    first_seen_date
FROM {{ ref('stg_customers') }}
