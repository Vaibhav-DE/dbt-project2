{{ config(materialized='view') }}

with product_views as (
    select variant_id, customer_id
    from {{ ref('fct_sessions') }}
    where event_type = 'product_view'
    group by variant_id, customer_id
),
completed_orders as (
    select variant_id, customer_id
    from {{ ref('fct_orders') }}
    where status = 'completed'
    group by variant_id, customer_id
),
views_by_variant as (
    select
        v.variant_id,
        count(distinct v.customer_id) as viewers
    from product_views v
    group by v.variant_id
),
purchasers_by_variant as (
    select
        o.variant_id,
        count(distinct o.customer_id) as purchasers
    from completed_orders o
    group by o.variant_id
)

select
    d.variant_id,
    d.product_id,
    d.name,
    d.main_category,
    d.color,
    d.size,
    d.brand,
    coalesce(v.viewers, 0) as viewers,
    coalesce(p.purchasers, 0) as purchasers,
    safe_divide(coalesce(p.purchasers, 0), nullif(coalesce(v.viewers, 0), 0)) as conversion_rate
from {{ ref('dim_product') }} d
left join views_by_variant v
    on d.variant_id = v.variant_id
left join purchasers_by_variant p
    on d.variant_id = p.variant_id
