-- dim_product.sql
-- Dimension table for products
{{ config(
    materialized='incremental',
    unique_key='product_id',
    on_schema_change='append_new_columns'
) }}
SELECT
    product_id,
    name,
    description,
    is_active,
    product_retail_price,
    product_cost_price,
    updated_at,
    created_at,
    category_hierarchy,
    category_hierarchy[SAFE_OFFSET(0)] as main_category,
    category_hierarchy[SAFE_OFFSET(1)] as sub_category,
    category_hierarchy[SAFE_OFFSET(2)] as sub_sub_category,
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
FROM {{ ref('stg_products') }}

