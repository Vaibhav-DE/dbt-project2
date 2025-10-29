-- stg_raw_orders.sql
-- Staging orders table with flattened items, cleaned, and incremental load
{{ config(
    materialized='incremental',
    unique_key='order_id',
    on_schema_change='append_new_columns'
) }}


WITH source AS (
    SELECT *
    FROM {{ source('raw', 'raw_orders') }}
    WHERE order_id IS NOT NULL
),

flattened AS (
    SELECT
        -- String fields
        TRIM(CAST(o.order_id AS STRING)) AS order_id,
       COALESCE(
    NULLIF(TRIM(CAST(o.customer_id AS STRING)), ''),
    'guest_' || TRIM(CAST(o.order_id AS STRING))
) AS customer_id,
        TRIM(CAST(item.product_id AS STRING)) AS product_id,
        TRIM(CAST(item.variant_id AS STRING)) AS variant_id,
        TRIM(CAST(item.attributes.color AS STRING)) AS color,
        TRIM(CAST(item.attributes.size AS STRING)) AS size,
        TRIM(CAST(item.attributes.personalization AS STRING)) AS personalization,
        COALESCE(LOWER(TRIM(CAST(o.payment.method AS STRING))), 'unknown') AS payment_method,
        TRIM(CAST(o.payment.status AS STRING)) AS payment_status,
        TRIM(CAST(o.payment.txn_id AS STRING)) AS payment_txn_id,
        TRIM(CAST(o.shipping_address.street AS STRING)) AS shipping_street,
        TRIM(CAST(o.shipping_address.city AS STRING)) AS shipping_city,
        TRIM(CAST(o.shipping_address.state AS STRING)) AS shipping_state,
        TRIM(CAST(o.shipping_address.country AS STRING)) AS shipping_country,
        TRIM(CAST(o.source_channel AS STRING)) AS source_channel,
        TRIM(CAST(o.utm_source AS STRING)) AS utm_source,
        TRIM(CAST(o.utm_campaign AS STRING)) AS utm_campaign,
        TRIM(CAST(o.utm_medium AS STRING)) AS utm_medium,

        -- Numeric fields
        CAST(item.qty AS INT64) AS qty,
        CAST(item.price AS FLOAT64) AS price,
        CAST(item.discount AS FLOAT64) AS discount,
        CAST(item.metrics.margin AS FLOAT64) AS margin,
        CAST(item.metrics.cost AS FLOAT64) AS cost,
        CAST(item.metrics.tax AS FLOAT64) AS tax,
        CAST(o.shipping_cost AS FLOAT64) AS shipping_cost,
        CAST(o.shipping_address.zip AS INT64) AS shipping_zip,

        -- Timestamp
        TIMESTAMP(DATETIME(o.order_ts, "America/New_York")) AS order_ts_utc,

        -- Status
        TRIM(COALESCE(o.status, 'completed')) AS status

    FROM source o,
         UNNEST(items) AS item
)

SELECT
    order_id,
    customer_id,
    order_ts_utc,
    product_id,
    variant_id,
    qty,
    price,
    discount,
    color,
    size,
    personalization,
    margin,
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
    status,
    current_timestamp() AS ingestion_ts
FROM flattened
QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_ts_utc DESC) = 1
{% if is_incremental() %}
  AND order_ts_utc > (SELECT MAX(order_ts_utc) FROM {{ this }})
{% endif %}