-- fact_orders.sql
-- Fact table for orders
{{
    config(
        materialized='incremental',
        unique_key='order_id',
        on_schema_change='append_new_columns'
    )
}}
    

SELECT
    order_id,
    customer_id,
    order_ts_utc,
    product_id,
    variant_id,
    qty,
    price,
    discount,
    (price - cost) * qty as margin,
    color,
    size,
    personalization,
    cost,
    tax,
    payment_method,
    payment_status,
    payment_txn_id,
    shipping_street,
    shipping_city,
    shipping_state,
    shipping_zip,
    shipping_country,
    source_channel,
    utm_source,
    utm_campaign,
    utm_medium,
    shipping_cost,
    status
FROM {{ ref('stg_orders') }}
