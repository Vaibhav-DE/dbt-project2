-- mart_inventory_turnover.sql
-- Fact table with inventory turnover, variant attributes, pricing, and category info
{{ config(materialized='table') }}

with units_sold_by_variant as (
    select
        variant_id,
        sum(qty) as total_units_sold
    from {{ ref('fct_orders') }}
    group by variant_id
),
cogs_by_variant as (
    select
        variant_id,
        sum(cast(qty as float64) * cast(cost as float64)) as cogs_value
    from {{ ref('fct_orders') }}
    group by variant_id
),
avg_inventory_units_by_variant as (
    select
        variant_id,
        avg(cast(quantity_on_hand as float64)) as avg_inventory_units
    from {{ ref('stg_inventory_snapshots') }}
    group by variant_id
)

select
    -- Identifiers
    c.product_id,
    c.variant_id,
    c.sku,
    
    -- Category info
    c.main_category,
    c.sub_category,
    c.sub_sub_category,
    
    -- Variant attributes
    c.color,
    c.size,
    c.brand,
    c.material,
    c.season,
    c.style_pattern,
    c.style_fit,
    
    -- Pricing info
    cast(c.variant_retail_price as numeric) as variant_retail_price,
    cast(c.variant_cost_price as numeric) as variant_cost_price,
    cast(c.product_retail_price as numeric) as product_retail_price,
    cast(c.product_cost_price as numeric) as product_cost_price,
    
    -- Inventory info
    c.initial_stock,
    c.restock_threshold,
    cast(iu.avg_inventory_units as numeric) as avg_inventory_units,
    cast(iu.avg_inventory_units as numeric) as avg_inventory,
    -- Average inventory value uses variant/product cost as unit cost proxy
    (cast(iu.avg_inventory_units as numeric) * cast(coalesce(c.variant_cost_price, c.product_cost_price) as numeric)) as avg_inventory_value,
    
    -- Sales info
    u.total_units_sold,
    
    -- Cost of goods sold
    cast(co.cogs_value as numeric) as cogs_value,

    -- Inventory turnover = COGS / Average inventory value
    safe_divide(cast(co.cogs_value as numeric), nullif((cast(iu.avg_inventory_units as numeric) * cast(coalesce(c.variant_cost_price, c.product_cost_price) as numeric)), 0)) as inventory_turnover

from {{ ref('dim_product') }} c
left join units_sold_by_variant u
    on c.variant_id = u.variant_id
left join avg_inventory_units_by_variant iu
    on c.variant_id = iu.variant_id
left join cogs_by_variant co
    on c.variant_id = co.variant_id

