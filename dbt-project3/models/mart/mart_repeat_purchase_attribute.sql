{{ config(materialized='table') }}

with variant_orders as (
    select
        customer_id,
        variant_id,
        count(distinct order_id) as orders_per_variant
    from {{ ref('fct_orders') }}
    where status = 'completed'
    group by customer_id, variant_id
),

repeat_by_variant as (
    select
        variant_id,
        count(distinct customer_id) as repeat_customers
    from variant_orders
    where orders_per_variant > 1
    group by variant_id
),

total_by_variant as (
    select
        variant_id,
        count(distinct customer_id) as total_customers
    from variant_orders
    group by variant_id
)

select
    p.product_id,
    p.variant_id,
    p.name,
    p.main_category as category,
    p.sub_category,
    p.sub_sub_category,
    p.color,
    p.size,
    p.sku,
    p.material,
    p.brand,
    p.season,
    p.style_fit,
    p.style_pattern,
    p.eco_friendly,
    coalesce(r.repeat_customers, 0) as repeat_customers,
    coalesce(t.total_customers, 0) as total_customers,
    case 
        when coalesce(t.total_customers, 0) = 0 then 0
        else safe_divide(coalesce(r.repeat_customers, 0), t.total_customers)
    end as repeat_purchase_rate
from {{ ref('dim_product') }} p
left join repeat_by_variant r
    on p.variant_id = r.variant_id
left join total_by_variant t
    on p.variant_id = t.variant_id
where total_customers > 0
order by repeat_purchase_rate desc
    