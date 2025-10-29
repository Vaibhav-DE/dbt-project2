-- stg_raw_products_flat.sql
{{
    config(
        materialized='incremental',
        unique_key='product_id',
        on_schema_change='append_new_columns'

    )
}}

with base as (
    select
        -- Product identifiers
        trim(p.product_id) as product_id,
        trim(p.name) as name,
        trim(p.description) as description,
        p.is_active,
        p.retail_price as product_retail_price,
        p.cost_price as product_cost_price,
        p.updated_at,
        p.created_at,

        -- Category hierarchy
        p.category_hierarchy,

        -- Attributes
        p.attributes.brand as brand,
        p.attributes.material as material,
        p.attributes.season as season,
        p.attributes.sustainability.eco_friendly as eco_friendly,
        p.attributes.sustainability.certifications as certifications,
        p.attributes.style.pattern as style_pattern,
        p.attributes.style.fit as style_fit,
        p.attributes.style.occasion as style_occasions,

        -- Variants: unnest each variant
        v.variant_id as variant_id,
        v.sku as sku,
        v.color as color,
        v.size as size,
        v.retail_price as variant_retail_price,
        v.cost_price as variant_cost_price,
        v.images as images,
        v.attributes.weight as weight,
        v.attributes.dimensions.width as width,
        v.attributes.dimensions.height as height,
        v.attributes.dimensions.length as length,
        v.inventory.initial_stock as initial_stock,
        v.inventory.restock_threshold as restock_threshold

    from {{ source('raw', 'raw_products') }} as p
    cross join unnest(p.variants) as v
    where p.product_id is not null
)


select
    product_id,
    name,
    description,
    is_active,
    product_retail_price,
    product_cost_price,
    updated_at,
    created_at,
    category_hierarchy,
    brand,
    material,
    season,
    eco_friendly,
    certifications,
    style_pattern,
    style_fit,
    style_occasions,
    variant_id,
    sku,
    color,
    size,
    variant_retail_price,
    variant_cost_price,
    images,
    weight,
    width,
    height,
    length,
    initial_stock,
    restock_threshold

from base

{% if is_incremental() %}
  -- Only load new or updated products
  where updated_at > (select max(updated_at) from {{ this }})
{% endif %}
