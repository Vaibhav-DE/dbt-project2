-- stg_raw_inventory_snapshots.sql
{{ 
    config(
        materialized = 'incremental',
        unique_key = 'snapshot_id',
        incremental_strategy = 'merge', 
    partition_by = {"field": "snapshot_ts", "data_type": "timestamp"},
        on_schema_change='append_new_columns'

    ) 
}}

with base as (
    select
        -- Identifiers
        trim(snapshot_id) as snapshot_id,
        trim(product_id) as product_id,
        trim(variant_id) as variant_id,
        trim(warehouse_id) as warehouse_id,

        -- Inventory quantities
        cast(quantity_on_hand as int64) as quantity_on_hand,
        cast(quantity_available as int64) as quantity_available,
        cast(quantity_allocated as int64) as quantity_allocated,
        cast(restock_quantity as int64) as restock_quantity,
        cast(restock_level as int64) as restock_level,

        -- Dates
        cast(snapshot_date as date) as snapshot_date,
        cast(last_sale_date as date) as last_sale_date,
        cast(last_restock_date as date) as last_restock_date,
        cast(next_delivery_date as date) as next_delivery_date,

        -- Metrics
        cast(sales_velocity as float64) as sales_velocity,
        cast(days_of_supply as float64) as days_of_supply
    from {{ source('raw', 'raw_inventory_snapshots') }}
    where snapshot_id is not null
)
select
    snapshot_id,
    product_id,
    variant_id,
    warehouse_id,
    quantity_on_hand,
    quantity_available,
    quantity_allocated,
    restock_quantity,
    restock_level,
    snapshot_date,
    TIMESTAMP(snapshot_date) as snapshot_ts,
    last_sale_date,
    last_restock_date,
    next_delivery_date,
    sales_velocity,
    days_of_supply
from base
qualify row_number() over (partition by snapshot_id order by snapshot_ts desc) = 1
{% if is_incremental() %}
where snapshot_ts > (select max(snapshot_ts) from {{ this }})
{% endif %}
