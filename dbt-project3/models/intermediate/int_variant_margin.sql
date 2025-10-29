{{ config(materialized='view') }}

with cleaned_orders as (
    select
        order_id,
        variant_id,
        product_id,
        customer_id,
        order_ts_utc,
        price,
        cost,
        qty
    from {{ ref('fct_orders') }}
    where status = 'completed'
      and qty > 0
      and price >= 0
)

select
    o.variant_id,
    d.product_id,
    d.name,
    d.category_hierarchy as category,
    d.color,
    d.size,
    d.brand,
    sum(o.price * o.qty) as total_revenue,
    sum(o.cost * o.qty) as total_cost,
    sum((o.price - o.cost) * o.qty) as total_margin_amount,
    safe_divide(sum((o.price - o.cost) * o.qty), sum(o.price * o.qty)) as margin_pct,
    count(distinct o.order_id) as orders_count,
    sum(o.qty) as units_sold
from cleaned_orders o
left join {{ ref('dim_product') }} d
    on o.variant_id = d.variant_id
group by
    o.variant_id,
    d.product_id,
    d.name,
    d.category_hierarchy,
    d.color,
    d.size,
    d.brand
